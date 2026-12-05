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
# playing and no scheduled show is due; otherwise the groups are saved without
# the EQ and the log says the one setting to change after the show. All
# through FPP's own API; FPP's files are never written directly.
EQFILE="${DATADIR}/eq.json"
if [ -f "${EQFILE}" ]; then
    python3 - "${EQFILE}" <<'PY' >>"$PLUGIN_LOG" 2>&1 || true
import json, sys, time, urllib.request
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    sys.exit(0)
if not d.get("on"):
    sys.exit(0)
stamp = time.strftime("%Y-%m-%d %H:%M:%S")
def api(method, path, body=None, want=False):
    data = None if body is None else (body if isinstance(body, bytes) else json.dumps(body).encode())
    req = urllib.request.Request("http://127.0.0.1/api/" + path, data=data, method=method,
                                 headers={"Content-Type": "text/plain" if isinstance(body, bytes) else "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            return json.loads(raw) if want else (r.status == 200)
    except Exception as e:
        print("%s Audio EQ: %s %s failed: %s" % (stamp, method, path, e))
        return None if want else False

def shape(groups):
    def norm(x):
        if isinstance(x, dict):
            return {k: norm(v) for k, v in sorted(x.items()) if k != "eq"}
        if isinstance(x, list):
            return [norm(v) for v in x]
        return x
    return norm(groups)

back = d.get("prevBackend") if d.get("prevBackend") in ("pipewire-simple", "pipewire") else "pipewire-simple"
manual = ("set FPP Settings > Audio/Video > Media Backend to %s" % ("Simple" if back == "pipewire-simple" else "Advanced")) \
    if d.get("switchedBackend") else "press Save & Apply on FPP's Audio Output page"

cur = api("GET", "pipewire/audio/groups", want=True)
if not isinstance(cur, dict) or not isinstance(cur.get("groups"), list):
    print("%s Audio EQ was live and FPP couldn't be asked to take it out: remove the EQ from the Audio Output Group and %s" % (stamp, manual))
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
    unchanged = json.loads(d.get("wroteShape") or "null") == shape(cur["groups"])
except Exception:
    unchanged = False
if d.get("switchedBackend") and unchanged:
    target = prev
else:
    target = cur
    for g in target["groups"]:
        if int(g.get("id", 1)) != int(d.get("groupId", 1)):
            continue
        for m in g.get("members") or []:
            if isinstance(m, dict) and m.get("cardId") == d.get("cardId"):
                if isinstance(d.get("prevMemberEq"), dict):
                    m["eq"] = d["prevMemberEq"]
                else:
                    m.pop("eq", None)
# Saving the groups doesn't restart anything.
if not api("POST", "pipewire/audio/groups", target):
    print("%s Audio EQ was live and FPP couldn't be asked to take it out: remove the EQ from the Audio Output Group and %s" % (stamp, manual))
    sys.exit(0)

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
if why:
    print("%s Audio EQ was live: taken out of FPP's audio groups, but %s, so FPP's audio wasn't restarted. "
          "After the show, %s to finish (that restarts FPP's audio)." % (stamp, why, manual))
    sys.exit(0)
if d.get("switchedBackend"):
    ok = api("PUT", "settings/MediaBackend", back.encode())
    api("PUT", "settings/rebootFlag", b"1")
else:
    ok = api("POST", "pipewire/audio/groups/apply", {})
if ok:
    print("%s Audio EQ was live: taken out of FPP's audio%s" % (stamp, " (other Audio Output changes kept)" if not unchanged else ""))
else:
    print("%s Audio EQ was live: taken out of FPP's audio groups; to finish, %s" % (stamp, manual))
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
          "${DATADIR}/auto.last" "${DATADIR}/videoprobe.json" "${DATADIR}/job.json" "${DATADIR}/eq.json" "${DATADIR}/eq.lock"
    rmdir "${DATADIR}/backups/videos" 2>/dev/null || true
    rmdir "${DATADIR}/backups" 2>/dev/null || true
    if ! rmdir "${DATADIR}" 2>/dev/null; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') Uninstalled; original songs and videos kept in ${DATADIR}/backups" >> "$PLUGIN_LOG"
        chown "${FPPUSER:-fpp}:${FPPGROUP:-fpp}" "$PLUGIN_LOG" 2>/dev/null || true
    fi
fi

exit 0
