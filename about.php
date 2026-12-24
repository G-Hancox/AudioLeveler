<!-- Audio Leveler - Copyright (C) 2026 G Hancox. Created by G Hancox, built with Claude. Licensed under the GNU GPL v2. -->
<div class="mt-2">
    <div class="card mb-3">
        <div class="card-header fw-semibold">Audio Leveler help</div>
        <div class="card-body">
            <p>Audio Leveler makes every song in your show play at the same loudness, so nothing whispers and nothing blasts.
               Open it from <b>Content Setup &rarr; Audio Leveler</b>.</p>

            <h6 class="fw-semibold">Quick start</h6>
            <ol>
                <li>Press <b>Measure songs</b>. Each song's loudness and loudest peak are listed. Songs far from your target are shown in red. Songs whose peaks go over full scale, so they clip when played, are marked <span class="badge text-bg-danger">clips</span>. Leveling brings those peaks under the ceiling; distortion recorded into the song itself can't be removed by any leveling tool.</li>
                <li>Check the <b>Fix</b> column: it shows what leveling will do to each song, for example <i>−10.5 dB · lossless</i> or
                    <i>+1.3 dB · limiter trims 2.6 dB</i>. Change any song's fix from its dropdown, or tick several songs and use <b>Set fix</b>.</li>
                <li>Press <b>Level all</b>, or tick some songs and press <b>Level selected</b>.</li>
                <li>Most songs are mastered louder than -14 LUFS, so after leveling the show may sound quieter overall. Turn FPP's volume up to suit.</li>
            </ol>

            <h6 class="fw-semibold">Basic and Advanced</h6>
            <p>The settings open in <b>Basic</b>: just the loudness, automatic leveling and waiting for the show. The defaults suit most
               shows, including FM. <b>Advanced</b> adds the peak ceiling, matching, Background level, the limiter, backups, and a table of what
               each target would mean for your songs. Your choice is remembered in this browser.</p>

            <h6 class="fw-semibold">Recommended fixes</h6>
            <p>After measuring, each song gets a recommended fix that puts sound quality first:</p>
            <ul>
                <li><b>Fine as is</b> when it's within half a dB of the target.</li>
                <li><b>Volume only</b> (lossless for MP3s) whenever turning it up or down reaches the target, or gets within 1 dB of it, without peaks going over the ceiling.</li>
                <li><b>Limiter</b> only when it takes 3 dB or less of peak trimming to reach the target, which stays inaudible.</li>
                <li>Otherwise <b>volume only</b>, landing a little under the target rather than squashing the song. The Fix column says where it will end up, so you can pick Limiter for that song if you'd rather have it louder.</li>
            </ul>
            <p>Compression is never chosen automatically. Songs with very wide dynamics get a note that it's available.
               Songs longer than 15 minutes get a hint that they might be background tracks.</p>

            <h6 class="fw-semibold">Choosing a fix per song</h6>
            <ul>
                <li>Every song starts on <b>Recommended</b>, the gentlest fix described above.</li>
                <li><b>Volume only</b>, <b>Limiter</b> or <b>Compression</b> pick that treatment for this song (described below).</li>
                <li><b>Background</b> levels the song deliberately quieter than the show (10 dB under the target by default, set under <i>Background level</i>),
                    for ambiance and off-hours music that should be heard but sit under everything else.</li>
                <li><b>Skip</b> leaves the song alone, even when you press <b>Level all</b>.</li>
            </ul>
            <p>Choices are saved per song and kept until you change them. To change many songs at once, tick them and use <b>Set fix</b>;
               it leaves Background and Skip songs as they are unless only those are selected. The <b>Custom fix</b> filter lists every song
               that isn't on Recommended.</p>

            <h6 class="fw-semibold">The fixes</h6>
            <ul>
                <li><b>Volume only</b> (shown as <b>Normalize</b> on FPP 10.4 and later, where FPP's Normalize does it): turns the song up or down and nothing else. If a quiet song has big peaks, it stops short of the target rather than clip.</li>
                <li><b>Limiter</b>: turns the song up or down, then catches any peaks that would go over the ceiling, so it reaches the target.</li>
                <li><b>Compression</b>: also narrows the gap between quiet and loud parts of a song (2:1 above -20 dB). Useful outdoors or over an FM transmitter, where soft intros get lost.</li>
            </ul>

            <h6 class="fw-semibold">Matching for show speakers / FM</h6>
            <p>Most shows play over FM radio or outdoor speakers, and those barely reproduce deep bass, so a bass-heavy song can measure on target yet sound quieter
               outside, and a thin one louder. With <b>Match songs by: How they sound on show speakers / FM</b> (the default), each song is
               also measured with everything under 120 Hz removed, and its target is nudged by up to 4 dB to make up for it. It's the same
               method and the same numbers as FPP's own Normalize. The Fix column notes the nudge, for example <i>Speaker match: aims 1.8 dB quieter</i>.
               Songs measured before this was on need measuring again; <b>Measure songs</b> does that for them.</p>

            <h6 class="fw-semibold">Choosing a target</h6>
            <p>LUFS measures how loud a song sounds, not just its peaks. -14 LUFS is what streaming services use and leaves room for punchy peaks.
               Go to -12 or -10 for a louder signal into an FM transmitter, or -16 for a quieter, more natural sound.
               All songs end up the same loudness either way; FPP's volume decides how loud the show is.
               -18 suits a quiet, very natural sound with the most headroom.</p>
            <p>Once songs are measured, a table under the target shows what each choice would mean for <i>your</i> songs:
               how many get a plain volume change, how many need the gentle limiter, and how many would land a little quieter
               rather than be squashed. It also gives the loudest target every song reaches with a plain volume change.
               Tap a level in the table to switch to it.</p>

            <h6 class="fw-semibold">Your sequences stay in sync</h6>
            <p>Songs keep their file names, so sequences and playlists still find them. Each leveled song is checked against the original,
               and when both lengths can be read and they differ by more than 0.15 seconds, it isn't used and the original is kept.</p>

            <h6 class="fw-semibold">Safe during a show</h6>
            <p>All work runs in the background at the lowest priority, started by FPPD, so FPPD needs to be running. (That's what the <b>Audio Leveler: Start Job</b> command in FPP's command lists is for; you don't need to use it yourself.) By default it waits until no show is playing. Even with that turned off,
               a song is never replaced while it is playing. A new file is written next to the old one and swapped in only once it has been checked,
               so a song is never left half-written.</p>

            <h6 class="fw-semibold">Backups and restoring</h6>
            <p>With backups on, the first time a song is leveled, its original is kept in
               <code>plugindata/AudioLeveler/backups/</code>. <b>Restore</b> puts it back exactly as it was.
               Leveling a song again always starts from that original, so you can try different settings without the sound getting worse each time.
               If you upload a new version of a song, it becomes the new original. Use <b>Delete all backups</b> to free up space.
               Backups are kept if you uninstall the plugin so you never lose an original; delete that folder yourself if you no longer want them.</p>

            <h6 class="fw-semibold">How long it takes</h6>
            <p>Leveling is slow on a Pi: each song is measured, re-encoded and then checked again, which often takes a minute or more per song,
               so a whole library can take a few hours. Measuring alone is quicker. It's safe to start a big job and leave it running overnight;
               it waits for shows and you can close the browser. Speed doesn't affect quality.</p>

            <h6 class="fw-semibold">Videos</h6>
            <p>Videos have their own <b>Videos</b> tab next to <b>Songs</b>. Each tab is its own list with its own numbers; switching tabs clears the selection and filter, and
               <b>Measure</b> and <b>Level all</b> only work on the tab that's open. A video's sound is leveled to match your songs,
               so a video in a playlist isn't louder or quieter than the songs around it.
               Only the sound is ever touched: on FPP versions that can turn a video's sound up or down as it plays, a volume change goes there and the file isn't changed;
               otherwise the picture is copied exactly as it is and just the sound is re-encoded at high quality. Videos without a sound track aren't listed. The first time, each video is checked for sound in the background; with a lot of videos that takes a minute or two on a Pi, and they appear on the tab as they're checked. After that it's instant.
               Video backups can be large, so keep an eye on free space.</p>

            <h6 class="fw-semibold">Automatic leveling</h6>
            <p>Switch on <b>Level new uploads automatically</b> and songs you add or change afterwards, such as uploads from xLights,
               are measured and given their fix without you opening this page. It checks when FPP starts, whenever a playlist stops,
               and when you open this page, and does the work only once no show is playing. Songs set to Skip are left alone, a file
               that changed in the last minute (probably still uploading) waits for the next check, and songs that were already there
               when you switched it on are left for you to level here. It's off until you switch it on.</p>

            <h6 class="fw-semibold">Uploading a song again</h6>
            <p>If you upload a song again with the same name (for example after fixing a sequence, or when xLights' FPP Connect sends the audio
               along with a sequence), the new upload <b>replaces the leveled copy</b>. Audio Leveler notices: the song shows
               <span class="badge text-bg-warning">Replaced since leveling</span> and appears under the <b>Replaced</b> filter.
               Level it again and it's back on target, or switch on automatic leveling to have it done for you. The new upload becomes the new original for backups.</p>

            <h6 class="fw-semibold">Working with FPP's Normalize (FPP 10.4 and later)</h6>
            <p>FPP 10.4 has a <b>Normalize</b> button in File Manager that turns each song up or down as it plays, without changing the file.
               On those versions Audio Leveler uses it for every plain volume change, so those files are never changed and timing can't drift.
               A file is rewritten (original kept) only for the limiter, compression, or a target Normalize can't take: it accepts
               -30 to -5 LUFS, and a very low Background level can go below that.
               What Audio Leveler adds is everything Normalize doesn't show or do: each song's loudness, peaks and clipping before and after,
               notes on what might sound better, <b>Background</b> levels for ambiance, automatic leveling of new uploads, and the limiter.</p>
            <p>Normalize never turns a song up past where its peaks would distort, so a quiet song with sharp peaks lands a little short; its note says by how much.
               To bring it all the way up, pick <b>Limiter</b> in its Fix column, or switch on <b>Use the limiter for songs Normalize leaves short</b>.
               Those songs have their file rewritten (the original is kept). <b>Restore</b> removes the Normalize setting. Songs you normalized yourself in
               File Manager show as <span class="badge text-bg-info">FPP Normalize</span>. Uninstalling Audio Leveler leaves the Normalize settings in place;
               remove them in File Manager if you want songs played as recorded. On FPP 10.0 to 10.3, which have no Normalize, Audio Leveler changes the files itself.</p>

            <h6 class="fw-semibold">MP3s that play 25 ms late</h6>
            <p>FPP's player only reads an MP3's timing information when it's labelled the way LAME labels it. MP3s made with ffmpeg (including ones leveled by
               other tools) label it differently, so FPP plays the encoder's short lead-in and the song starts about 25 ms late against its sequence.
               When the page finds any, a <b>Fix MP3 timing</b> button appears on the Songs tab: it relabels just that tag. The audio, file size and date stay the same.
               Songs Audio Leveler rewrites are always labelled correctly.</p>

            <h6 class="fw-semibold">Listening</h6>
            <p>Every row has a <b>&#9654;</b> button. A player bar appears at the bottom of the list while it plays, with <b>Stop</b>, <b>Next</b> (to hear
               how two songs sit side by side) and the time. It plays in your browser by default, safe during a show. <b>Leveled</b> / <b>Original</b>
               lets you hear a song with and without its Normalize setting. <b>Play through the show</b> plays it out FPP's own speakers and FM exactly as
               the show will, as a temporary one-song playlist (so K-FMT unmutes for it; with MultiSync on it uses Play Media so remotes don't play it), but only while no show is playing and not just before a scheduled one; if a show starts, the preview stops.</p>

            <h6 class="fw-semibold">Audio EQ</h6>
            <p>The <b>Audio EQ</b> tab drives FPP's own 5-band Parametric EQ with a three-way switch. <b>Off</b> leaves FPP untouched.
               <b>Preview</b> lets you pick a preset (FM Clear, Bass Boost, Loudness, Vocal, Rock, Pop, Old Radio, Flat) or move the sliders and hear a test
               song through it in your browser only, with a VU meter. <b>Live</b> switches FPP's audio to
               Advanced with the EQ on your sound card; FPP's audio and FPPD restart, and FPP asks for a reboot. In Live a pick goes out at once with no
               restart, and the plugin remembers it; <b>Save &amp; Apply</b> keeps it in FPP through a reboot, which restarts FPP's audio and FPPD (only when you
               press it; during a show you choose <b>now</b>, which interrupts the music for a few seconds, or <b>after the show</b>, which restarts FPP's audio and FPPD later by itself, only once FPP is idle and no scheduled playlist's time window is open, so it never interrupts a show or makes one play again; a request still waiting after 12 hours lapses). The <b>ON AIR</b> lamp is green when saved in FPP and amber when not yet. Moving a slider makes your own <b>Custom</b> setting; the
               presets never change. Going back to Preview or Off takes out only the plugin's EQ (your other Audio Output changes stay), restarts FPPD and asks
               for a reboot. <b>+ Save as preset</b> keeps up to 8 of your own. Leaving the tab stops
               the test song and turns Preview off. With K-FMT a TX lamp shows the transmitter's peak. FPP's audio and FPPD restart only for Live, Off, Save &amp; Apply (now, or after the show by itself once FPP is idle outside every scheduled
               time window), and uninstalling the plugin with the EQ Live while FPP is idle outside every scheduled time window (the uninstall window says so first);
               Live and Off need FPP idle, and nothing restarts just before a scheduled show. A show you stopped by hand, or that finished before the end of its
               scheduled time, starts again after a restart while that time is still open, because FPPD forgets which shows already ran. Uninstalling during a show leaves the EQ on air until you do the one step the
               uninstall window names. Turning sliders up can overdrive a transmitter.</p>

            <h6 class="fw-semibold">Song info (Title and Artist)</h6>
            <p>The <b>Song info</b> tab shows each song's Title and Artist: what FPP shows while it plays, and what an FM transmitter plugin sends to car
               radios as RDS. <b>Scan for songs</b> (also on the Songs and Videos tabs, as Scan for songs / Scan for videos) picks up files uploaded since the page opened, <b>Fill blanks from file names</b> fills in missing info from names like <i>Artist - Title.mp3</i>, the <b>&#8644;</b> button
               swaps Title and Artist for files named the other way round, and <b>Clean up junk</b> removes things like (Official Video), [Lyrics] and
               websites. Nothing is written until you press <b>Save</b>. Only the info inside the MP3 changes: never the file name, so sequences and playlists
               still find it, and the sound, timing and FPP's Normalize setting stay as they were. MP3s only. Uploading the song again brings back your
               computer's copy's info; the tab remembers what you saved and flags songs an upload changed, and <b>Put back your info</b> restores
               them (or pick <b>Keep upload's</b> when the new info is right). To make a fix stick for good, make it on your computer too.</p>

            <h6 class="fw-semibold">Sound quality</h6>
            <p>Each song gets the gentlest treatment that does the job:</p>
            <ul>
                <li><b>Already close:</b> a song within about half a decibel of the target is left untouched.</li>
                <li><b>Lossless (MP3s):</b> when an MP3 only needs turning up or down, its volume is changed the way MP3Gain does it,
                    by adjusting the gain stored in each frame, in steps of about 1.5 dB (1.505 dB). Nothing is re-encoded, so there's no quality loss at all,
                    and the song ends up within about ¾ dB of the target. Turn this off under <b>Lossless volume change for MP3s</b>
                    if you'd rather every song hit the target exactly.</li>
                <li><b>Re-encoded at top quality:</b> songs that need the limiter or compression, and formats other than MP3, are re-encoded:
                    MP3 at 320 kbps with LAME's highest-quality setting, M4A/AAC at 256 kbps or more, FLAC and WAV losslessly
                    (16-bit WAV with dither). The limiter oversamples 4x with a high-quality resampler.</li>
            </ul>
            <p>The status column shows which one each song got: <i>lossless</i>, <i>re-encoded</i> or <i>original kept</i>.</p>

            <h6 class="fw-semibold">Supported files</h6>
            <p>MP3, M4A/AAC, OGG, WAV and FLAC in FPP's music folder. Songs are written back in their own format and sample rate.</p>

            <h6 class="fw-semibold">Log</h6>
            <p>Everything the plugin does is written to <code>logs/plugin-AudioLeveler.log</code>, which you can view under <b>Help &rarr; FPP Logs</b>.</p>
        </div>
    </div>

    <div class="card">
        <div class="card-header fw-semibold">About</div>
        <div class="card-body">
            <a href="https://github.com/G-Hancox/AudioLeveler">Git repository</a> &middot;
            <a href="https://github.com/G-Hancox/AudioLeveler/issues">Report a problem</a>
            <div class="small text-body-secondary mt-2">Created by G Hancox, built with Claude. Licensed under the GNU GPL v2.</div>
        </div>
    </div>
</div>
