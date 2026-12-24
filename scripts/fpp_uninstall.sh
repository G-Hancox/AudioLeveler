#!/bin/bash
# Audio Leveler - Copyright (C) 2026 G Hancox. Created by G Hancox, built with Claude. Licensed under the GNU GPL v2.
set -e
# AudioLeveler uninstall script. Safe to run more than once.

: "${FPPDIR:=/opt/fpp}"
. "${FPPDIR}/scripts/common"
# Treat an unset variable as an error from here on (FPP's common script,
# above, isn't written for it).
set -u

PLUGIN_LOG="${LOGDIR}/plugin-AudioLeveler.log"
DATADIR="${MEDIADIR}/plugindata/AudioLeveler"

# Stop a job or video check that is still running.
pkill -f "AudioLeveler/bin/leveler.py" 2>/dev/null || true
pkill -f "AudioLeveler/bin/probe_videos.py" 2>/dev/null || true

if [ -d "${DATADIR}" ]; then
    rm -rf "${DATADIR}/tmp"
    rm -f "${DATADIR}/cancel" "${DATADIR}/worker.lock" "${DATADIR}/probe.lock" "${DATADIR}/start.lock" "${DATADIR}/autocheck.lock" \
          "${DATADIR}/launch.json" "${DATADIR}"/launch.*.json "${DATADIR}/request.json" "${DATADIR}"/*.tmp \
          "${DATADIR}"/*.tmp.*
fi

# A Reinstall (FPP sets FPP_PLUGIN_REINSTALL=1 from 10.4) keeps everything:
# settings, measurements, per-song fixes and the record of what was leveled.
if [ "${FPP_PLUGIN_REINSTALL:-0}" = "1" ]; then
    exit 0
fi

# A real uninstall takes the Audio EQ back out of FPP if it is live, the way
# switching it to Off does: only the plugin's EQ comes out of FPP's audio
# groups (other Audio Output changes stay), then Media Backend goes back or
# FPP applies the groups. That last step restarts FPP's audio and fppd (it is
# the only way FPP applies audio groups), so it is done only when nothing is
# playing, no scheduled show is due and no scheduled playlist's time window
# is open (fppd would start that show again after a restart). Otherwise the groups are saved without
# the EQ (so FPP's Audio Output Groups page shows the working group) and the
# uninstall window says plainly that the EQ stays on air, even after a reboot,
# until the one step it names. All through FPP's own API; FPP's files are
# never written directly. Messages go to the uninstall window and the log.
EQFILE="${DATADIR}/eq.json"
if [ -f "${EQFILE}" ]; then
    python3 - "${EQFILE}" <<'PY' 2>&1 | tee -a "$PLUGIN_LOG" || true
import json, sys, time, urllib.request
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)
if not d.get("on"):
    sys.exit(0)
stamp = time.strftime("%Y-%m-%d %H:%M:%S")
def say(msg):
    print("%s Audio Leveler: %s" % (stamp, msg))
    sys.stdout.flush()
def api(method, path, body=None, want=False):
    data = None if body is None else (body if isinstance(body, bytes) else json.dumps(body).encode())
    req = urllib.request.Request("http://127.0.0.1/api/" + path, data=data, method=method,
                                 headers={"Content-Type": "text/plain" if isinstance(body, bytes) else "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            return json.loads(raw) if want else (r.status == 200)
    except Exception as e:
        say("Audio EQ: %s %s failed: %s" % (method, path, e))
        return None if want else False

def shape(groups):
    # As api.php's AudioLevelerEqShape: the EQ and FPP's own nodeTarget aside.
    def norm(x):
        if isinstance(x, dict):
            return {k: norm(v) for k, v in sorted(x.items()) if k not in ("eq", "nodeTarget")}
        if isinstance(x, list):
            return [norm(v) for v in x]
        return x
    return norm(groups)

back = d.get("prevBackend") if d.get("prevBackend") in ("pipewire-simple", "pipewire") else "pipewire-simple"
switched = bool(d.get("switchedBackend"))
manual = ("in FPP Settings > Audio/Video, set Media Backend back to %s" % ("Simple" if back == "pipewire-simple" else "Advanced")) \
    if switched else "in FPP Settings > Audio/Video, open Configure Output Audio Groups and press Save & Apply"
onair = ("THE AUDIO EQ IS STILL ON AIR. FPP keeps playing through it, even after a reboot, until you %s "
         "(that restarts FPP's audio and FPPD for a few seconds)." % manual.replace("in FPP Settings > Audio/Video, ", "go to FPP Settings > Audio/Video and ", 1))

cur = api("GET", "pipewire/audio/groups", want=True)
if not isinstance(cur, dict) or not isinstance(cur.get("groups"), list):
    say("FPP couldn't be asked to take the Audio EQ out. Remove the EQ from the card in Configure Output Audio Groups, then " +
        ("set Media Backend back." if switched else "press Save & Apply.") + " " + onair)
    sys.exit(0)
prev = d.get("prevGroups")
if isinstance(prev, str):
    try:
        prev = json.loads(prev)
    except Exception:
        prev = None
if not isinstance(prev, dict) or not isinstance(prev.get("groups"), list):
    prev = {"groups": []}
try:
    unchanged = shape(json.loads(d.get("wroteShape") or "null")) == shape(cur["groups"])
except Exception:
    unchanged = False

# Can FPP's audio be restarted now?
st = api("GET", "fppd/status", want=True)
why = ""
if not isinstance(st, dict):
    why = "FPPD isn't answering"
elif st.get("status_name") != "idle":
    why = "something is playing"
else:
    nxt = ((st.get("scheduler") or {}).get("nextPlaylist") or {}).get("scheduledStartTime") or 0
    try:
        nxt = int(nxt)
    except Exception:
        nxt = 0
    if nxt > 0 and nxt - time.time() < 180:
        why = "a scheduled show is about to start"
if not why:
    # fppd keeps the shows it already ran only in memory: after a restart it
    # starts any scheduled playlist still inside its time window again (one
    # that finished early or was stopped by hand). nextPlaylist leaves those
    # out, so ask FPP's schedule itself (/api/fppd/schedule/range).
    now = int(time.time())
    rng = api("GET", "fppd/schedule/range?start=%d&end=%d" % (now, now + 180), want=True)
    items = ((rng or {}).get("schedule") or {}).get("items") if isinstance(rng, dict) else None
    if not isinstance(items, list):
        why = "FPP's schedule couldn't be read"
    else:
        for it in items:
            if not it.get("enabled") or it.get("type") not in ("playlist", "sequence"):
                continue
            try:
                start, end = int(it.get("startTime") or 0), int(it.get("endTime") or 0)
            except Exception:
                continue
            if end > now and start < now + 180:
                name = (it.get("args") or ["a scheduled playlist"])[0]
                why = "the schedule still has %s in its time window (until %s), and restarting FPPD now would start it again" % (
                    name, time.strftime("%I:%M %p", time.localtime(end)).lstrip("0"))
                break

# The current groups without this EQ (an EQ the card had before is put back).
stripped = json.loads(json.dumps(cur))
for g in stripped["groups"]:
    if int(g.get("id", 1)) != int(d.get("groupId", 1)):
        continue
    for m in g.get("members") or []:
        if isinstance(m, dict) and m.get("cardId") == d.get("cardId"):
            if isinstance(d.get("prevMemberEq"), dict):
                m["eq"] = d["prevMemberEq"]
            else:
                m.pop("eq", None)

if switched and unchanged and not why:
    target = prev   # nothing else changed: the Advanced groups exactly as before going Live
else:
    # Changed while Live (kept), or no restart now: FPP's Audio Output Groups
    # page should show the group that is actually set up, minus the EQ.
    target = stripped
    if switched and prev["groups"]:
        say("The Advanced Audio Output Groups you had before the EQ went Live weren't put back%s. They were: %s" %
            ("" if why else " (you changed the groups while Live, so those are kept)", json.dumps(prev, separators=(",", ":"))))
# Saving the groups doesn't restart anything.
if not api("POST", "pipewire/audio/groups", target):
    say("FPP couldn't be asked to take the Audio EQ out. Remove the EQ from the card in Configure Output Audio Groups, then " +
        ("set Media Backend back." if switched else "press Save & Apply.") + " " + onair)
    sys.exit(0)

if why:
    say("The Audio EQ is out of FPP's Audio Output Groups, but %s, so FPP's audio wasn't restarted. %s "
        "Do it once nothing is playing and the show's scheduled time is over: the restart starts any show still inside its time again." % (why, onair))
    sys.exit(0)
say("Restarting FPP's audio and FPPD now to take the Audio EQ out (a few seconds).")
if switched:
    ok = api("PUT", "settings/MediaBackend", back.encode())
    api("PUT", "settings/rebootFlag", b"1")
else:
    ok = api("POST", "pipewire/audio/groups/apply", {})
if ok:
    say("The Audio EQ is off: FPP's audio and FPPD restarted without it%s%s." %
        ("" if unchanged else " (other Audio Output changes kept)", "; FPP asks for a restart of the box to finish (Reboot button)" if switched else ""))
else:
    say("The Audio EQ is out of FPP's Audio Output Groups, but FPP didn't apply it. " + onair)
PY
    chown "${FPPUSER:-fpp}:${FPPGROUP:-fpp}" "$PLUGIN_LOG" 2>/dev/null || true
fi
# The temporary preview playlist: stopped first if it's the one playing.
if curl -sf -m 10 "http://127.0.0.1/api/fppd/status" 2>/dev/null | grep -Eq '"playlist"[[:space:]]*:[[:space:]]*"AudioLeveler-Preview"'; then
    curl -s -m 10 -X POST "http://127.0.0.1/api/playlists/stop" >/dev/null 2>&1 || true
fi
curl -s -m 10 -X DELETE "http://127.0.0.1/api/playlist/AudioLeveler-Preview" >/dev/null 2>&1 || true

# A real uninstall removes the settings and working files, but keeps the
# backed-up originals: they are the only copy of the user's songs as they were
# before leveling. The help page says where they are, to delete when wanted.
rm -f "${MEDIADIR}/config/plugin.AudioLeveler"
if [ -d "${DATADIR}" ]; then
    rm -f "${DATADIR}/analysis.json" "${DATADIR}/leveled.json" "${DATADIR}/choices.json" "${DATADIR}/songinfo.json" "${DATADIR}/songinfo.lock" "${DATADIR}/auto.json" \
          "${DATADIR}/auto.last" "${DATADIR}/videoprobe.json" "${DATADIR}/job.json" "${DATADIR}/eq.json" "${DATADIR}/eq.lock" "${DATADIR}/eq-after.lock"
    rmdir "${DATADIR}/backups/videos" 2>/dev/null || true
    rmdir "${DATADIR}/backups" 2>/dev/null || true
    if ! rmdir "${DATADIR}" 2>/dev/null; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') Uninstalled; original songs and videos kept in ${DATADIR}/backups" >> "$PLUGIN_LOG"
        chown "${FPPUSER:-fpp}:${FPPGROUP:-fpp}" "$PLUGIN_LOG" 2>/dev/null || true
    fi
fi

exit 0
