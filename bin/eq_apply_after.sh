#!/bin/bash
# Audio Leveler - Copyright (C) 2026 G Hancox. Created by G Hancox, built with Claude. Licensed under the GNU GPL v2.
# "Save & Apply after the show": the operator pressed it while the show was
# playing. Started when a playlist stops and when fppd starts, this asks the
# plugin's own eq/apply once a minute until it's done. It runs only when FPP
# is idle and no scheduled playlist's time window is open (a restart then
# would make fppd start that show again), so it never interrupts or replays a
# show; a window closing with nothing else stopping is still caught by the
# next ask. After 12 hours the plugin drops the request (lapsed) and this
# stops. Only one copy waits at a time. Called from the plugin's fppd
# callbacks, so it must return at once: the work runs detached.

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA="${MEDIADIR:-/home/fpp/media}/plugindata/AudioLeveler"
[ -f "${DATA}/eq.json" ] || exit 0
grep -Eq '"applyAfterShow"[[:space:]]*:[[:space:]]*[0-9]' "${DATA}/eq.json" 2>/dev/null || exit 0
CURL="$(command -v curl)" || exit 0   # FPP's own API on this player only (127.0.0.1)
command -v flock >/dev/null 2>&1 || exit 0

setsid nohup bash -c '
    exec 9>"$1/eq-after.lock"
    flock -n 9 || exit 0
    # Let the scheduler start whatever is next first, so it is seen as playing.
    sleep 20
    while grep -Eq "\"applyAfterShow\"[[:space:]]*:[[:space:]]*[0-9]" "$1/eq.json" 2>/dev/null; do
        code=$(curl -s -o /dev/null -w "%{http_code}" -m 120 -X POST http://127.0.0.1/api/plugin/AudioLeveler/eq/apply -H "Content-Type: application/json" -d "{\"afterRun\":true}")
        # 409: still waiting. 000: Apache or fppd briefly away. Anything else: done.
        [ "$code" = "409" ] || [ "$code" = "000" ] || break
        sleep 60
    done
' _ "${DATA}" >/dev/null 2>&1 < /dev/null &
exit 0
