#!/bin/bash
# Audio Leveler - Copyright (C) 2026 G Hancox. Created by G Hancox, built with Claude. Licensed under the GNU GPL v2.
# Remove the temporary "AudioLeveler-Preview" playlist that "Play through the
# show" makes, once it isn't playing. Normally the page removes it when the
# preview stops; this catches a page that never got to (browser closed, phone
# asleep, network dropped). Called from the plugin's fppd callbacks when a
# playlist stops and when fppd starts, so it must return at once: the work
# runs detached in the background, through FPP's own API.

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
CURL="$(command -v curl)" || exit 0   # FPP's own API on this player only (127.0.0.1)

setsid nohup bash -c '
    API=http://127.0.0.1/api
    NAME=AudioLeveler-Preview
    sleep 3
    # Nothing to do unless FPP has the playlist.
    curl -sf -m 10 "$API/playlist/$NAME" >/dev/null 2>&1 || exit 0
    # Still the one playing (a preview in progress): leave it.
    if curl -sf -m 10 "$API/fppd/status" 2>/dev/null | grep -Eq "\"playlist\"[[:space:]]*:[[:space:]]*\"$NAME\""; then
        exit 0
    fi
    curl -sf -m 10 -X DELETE "$API/playlist/$NAME" >/dev/null 2>&1
' >/dev/null 2>&1 < /dev/null &
exit 0
