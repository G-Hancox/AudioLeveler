#!/bin/bash
# Audio Leveler - Copyright (C) 2026 G Hancox. Created by G Hancox, built with Claude. Licensed under the GNU GPL v2.
# "Save & Apply after the show": the operator pressed it while the show was
# playing. When a playlist stops, this asks the plugin's own eq/apply to do
# it. That runs only once the playlist it waited for isn't the one playing
# any more (the next scheduled playlist, off-hours music say, may already
# have started; it's interrupted for a few seconds near its start), and
# never when a scheduled show is about to start. Called from the plugin's fppd callbacks, so it must return at once:
# the work runs detached in the background.

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA="${MEDIADIR:-/home/fpp/media}/plugindata/AudioLeveler"
[ -f "${DATA}/eq.json" ] || exit 0
grep -Eq '"applyAfterShow"[[:space:]]*:[[:space:]]*[0-9]' "${DATA}/eq.json" 2>/dev/null || exit 0
CURL="$(command -v curl)" || exit 0   # FPP's own API on this player only (127.0.0.1)

setsid nohup bash -c '
    # Let the scheduler start whatever is next first, so it is seen as playing.
    sleep 20
    curl -sf -m 120 -X POST http://127.0.0.1/api/plugin/AudioLeveler/eq/apply -H "Content-Type: application/json" -d "{\"afterRun\":true}" >/dev/null 2>&1
' >/dev/null 2>&1 < /dev/null &
exit 0
