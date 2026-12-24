# Audio Leveler for FPP

A companion plugin to FPP's built-in Normalize that makes every song in your show play at the same loudness, so nothing whispers and nothing blasts, while ambiance tracks stay under the show.

**On FPP 10.4 and later, Normalize does the leveling,** so songs that only need a volume change are left exactly as uploaded, and Audio Leveler adds what Normalize leaves out: it shows each song's loudness, peaks and clipping, says what it did and what might sound better, keeps ambiance and off-hours tracks at a Background level under the show, levels new and re-uploaded songs automatically, offers the limiter for the few songs Normalize leaves short, fixes MP3s that play 25 ms late on FPP, and tidies each song's Title and Artist (what FPP shows while it plays, and what an FM transmitter sends as RDS). On FPP 10.0 to 10.3, which have no Normalize, it levels the files itself (losslessly for MP3s whenever it can).

It measures each song in FPP's music folder (EBU R128 integrated loudness in LUFS, plus true peak), then levels it to a target you choose. Each song gets one of these fixes. Every song starts on **Recommended**, and you can change any song's fix.

| Fix | What it does |
|---|---|
| **Recommended** (every song starts here) | The gentlest fix for each song, chosen after measuring: nothing if it's within 0.5 dB; a plain volume change (lossless for MP3s) whenever that reaches the target, or gets within 1 dB of it, without peaks going over the ceiling; the limiter only when it takes 3 dB or less of peak trimming; otherwise volume only, landing a little under the target rather than squashing the song. Never compresses on its own. |
| **Volume only** | Turns each song up or down. Never changes the sound, but a quiet song with big peaks may stop short of the target instead of clipping. |
| **Limiter** | Turns songs up or down, then a true-peak limiter (4x oversampled) catches anything over the ceiling. Every song reaches the target. |
| **Compression** | Also narrows the gap between a song's quiet and loud parts (2:1 above -20 dBFS). Good outdoors or over FM. |

The target is one of -18, -16, -14 (default), -12 and -10 LUFS. The peak ceiling defaults to -1.5 dBTP, as FPP's Normalize, which leaves room for FM transmitters' treble boost.

**Target advisor:** once at least two songs are measured, a table under the target shows, for each preset, how many of your show songs get a plain volume change, how many need the gentle limiter and how many would land a little quieter instead of being squashed (Background and Skip songs aren't counted). It also names the loudest target every song reaches with a plain volume change. Tap a level in the table to use it.

### Per-song fixes

After measuring, a **Fix** column shows what leveling will do to each song (for example `−10.5 dB · lossless`, `+1.3 dB · limiter trims 2.6 dB`, `Fine as is`), with notes for very dynamic songs (compression available) and long tracks (background?). Each song has a dropdown: **Recommended** (where every song starts), **Volume only** (shown as **Normalize** on FPP 10.4+, where FPP's Normalize does it), **Limiter**, **Compression**, **Background** or **Skip**. Several songs can be set at once with **Set fix** in the selection bar. It leaves Background and Skip songs alone unless only those are selected. Choices are saved in `plugindata/AudioLeveler/choices.json`.

**Background** levels a song deliberately quieter than the show, 10 dB under the target by default and adjustable. It's meant for ambiance and off-hours tracks that should be heard but sit under everything else. **Skip** leaves a song alone even on *Level all*.

## Settings

The settings are FPP's own setting rows (hover the **?** beside each for help), saved the moment they change. **Basic** (the default view) shows just Loudness, Level new uploads automatically and Wait until no show is playing; **Advanced** shows everything below plus the target advisor. The defaults suit most shows, including FM. The choice of view is remembered per browser.

| Setting | Default | What it does |
|---|---|---|
| **Loudness** | -14 LUFS | The loudness every song is brought to. FPP's volume sets how loud the show plays overall. |
| **Peak ceiling** | -1.5 dBTP | The loudest peak allowed, so nothing clips or distorts over FM. |
| **Match songs by** | Show speakers / FM | Speaker matching (below), or plain LUFS. |
| **Background level** | 10 dB under | How far under the show Background songs sit. |
| **Use the limiter for songs Normalize leaves short** | Off | FPP 10.4+ only. Normalize never turns a song up past where its peaks would distort; with this on, those songs get the limiter instead (rewrites the file, original backed up). You can also pick Limiter for one song in its Fix column. |
| **Lossless volume change for MP3s** | On | FPP 10.0–10.3 only (no Normalize): MP3Gain-style change when a song only needs turning up or down. |
| **Level new uploads automatically** | Off | See *Automatic leveling*. |
| **Keep originals so they can be restored** | On | Backups for one-click restore. |
| **Wait until no show is playing** | On | When off, work runs at low priority during the show, but a song is never replaced while it's playing. |

## Matching for show speakers / FM

Most shows play over FM, to car and porch radios, or through outdoor speakers, and those barely reproduce deep bass, so a bass-heavy song can read on target in LUFS yet sound quieter to your audience. With **Match songs by: How they sound on show speakers / FM** (the default), the Measure step also takes each song's *speaker level*: the median short-term loudness with everything under 120 Hz removed (two 120 Hz high-pass stages), skipping the first 3 s and near-silence. That's measured in the same decode pass. Each song's target then moves by `clamp(LUFS − speaker level − 3, −4, +4)` dB, and everything else uses that target: the recommendation, the limiter, Background, and "Fine as is". This is the same method as FPP's Normalize; in the author's tests on a set of show songs, the two gave gains within about 0.1 dB of each other (not a test shipped in this repo). Choose **Standard loudness (LUFS)** to turn it off.

## How it works with FPP's Normalize (FPP 10.4+)

The plugin uses Normalize whenever FPP's Normalize files are there (`www/run_normalize.php` and `www/common/audioNormalize.inc.php`), not by checking the version number, so a build that has them gets it and one that doesn't levels files itself.

FPP 10.4 added **Normalize** to File Manager: it measures each song and stores a volume change for it that fppd applies as the song plays, so files are never rewritten (FPP ignores the setting once a file's size changes). Audio Leveler is built around it:

- **Normalize does the leveling.** Every fix that's a volume change, including Background, is set through FPP's Normalize, as long as the song's target is within the −30 to −5 LUFS range Normalize accepts (a very low Background level can go below it; that song's file is leveled instead). It uses the same request File Manager makes (`run_normalize.php`, one file at a time, with the song's target, the peak ceiling and the matching mode), so those files stay exactly as uploaded and timing can't drift. Files are rewritten only for the limiter, compression, a target outside Normalize's range, or a song Normalize can't do, each with the original backed up. The plugin never reads or writes the file the settings are kept in: it reads them with FPP's own helper (`AN_LoadGains()`). If someone is already running a Normalize, it waits its turn (up to 5 minutes); if Normalize can't do a song, that song's file is leveled instead.
- **What Normalize doesn't show, the page does:** each song's loudness and true peak before and after, clipping, the spread across your show, the target advisor, and a note per song: *its peaks hold it 2.1 dB short*, *sounds like ambiance: Background keeps it under the show*, *plays 25 ms late on FPP*.
- **The limiter is opt-in.** Normalize never turns a song up past where its peaks would distort, so a quiet, peaky song lands a little short. Switch on **Use the limiter for songs Normalize leaves short**, or pick **Limiter** for one song, and that song's file is rewritten with the 4x-oversampled limiter instead (original backed up). Compression works the same way.
- **Restore** removes the Normalize setting (or puts a rewritten file's original back). Songs you normalized yourself in File Manager are labelled *FPP Normalize*, and their numbers include that change.

Uninstalling the plugin leaves the Normalize settings in place, just as rewritten songs stay leveled. Remove them in File Manager > Normalize > Remove Normalization if you want songs played as recorded.

## Sound quality

Each song gets the gentlest treatment that does the job:

- **Already close:** a song within about 0.5 dB of the target is left untouched.
- **Lossless (MP3):** when an MP3 only needs a volume change, the plugin adjusts the `global_gain` stored in every frame, the same technique MP3Gain uses, in 1.505 dB steps. Nothing is decoded or re-encoded, so the result is bit-for-bit the original audio scaled by an exact factor. Tags and the LAME/Xing header, which holds the gapless timing, are copied untouched, apart from relabelling an ffmpeg-made MP3's timing tag so FPP reads it (see MP3 timing). Files that can't be edited safely (CRC-protected, free-format or damaged streams) fall back to re-encoding. This is on by default. The song lands within about ¾ dB of the target.
- **Re-encoded at top quality:** anything that needs the limiter or compression, and other formats. MP3 at 320 kbps with `compression_level 0` (LAME -q 0), AAC at 256 kbps or more, FLAC/WAV losslessly with triangular dither for 16-bit. The limiter oversamples 4x through the SoX resampler when ffmpeg has it.

The status column shows which path each song took.

## Safe for a running show

- **Timing is kept.** File names, format and sample rate stay the same. Every leveled file is checked against the original: when both lengths can be read and they differ by more than 0.15 s, the new file is thrown away and the original is kept.
- **It never interrupts the show.** Work runs in the background at the lowest CPU and disk priority, started by fppd (not the web server), so it stops cleanly with fppd. By default it waits until no show is playing, and it never swaps a song while that song is playing.
- **Files are swapped in one step.** The new file is written separately and renamed over the old one only after it has been checked.
- **Originals are backed up** to `plugindata/AudioLeveler/backups/` with one-click restore. Leveling again always starts from the original, so trying different settings doesn't build up encoding loss. Backups are kept on uninstall, and a Reinstall keeps everything: settings, measurements, per-song fixes and what was leveled.

## Using it

**Content Setup → Audio Leveler**

1. Pick the **Songs** or **Videos** tab. The buttons only work on the tab that's open.
2. **Measure songs** lists each song's loudness and peak. Songs far from the target show in red. Songs whose peaks go over full scale, so they clip when played, are flagged.
3. Check the **Fix** column and change any song's fix if you want something different. The table under the target shows what each target would mean for your songs; tap a level to switch to it.
4. Press **Level all**, or tick songs and press **Level selected**.
5. Most commercial music is mastered louder than -14 LUFS, so you may need to turn up FPP's volume afterwards.

## Listening

Every row (Songs, Videos and Song info) has a **▶** button. A player bar appears at the bottom of the list while something plays, with **Stop**, **Next** (the next song in the list, to hear how two songs sit side by side), a position bar and the time.

- **In your browser** (the default): the song streams from FPP's own file API, the same way File Manager's Listen does, so it's safe during a show and nothing goes out over FM. Seeking works on FPP 10.4+; on older versions a song plays from the start until it has loaded.
- **Leveled / Original**: for a song FPP's Normalize turns up or down, **Leveled** applies that same volume in the browser, so it sounds as the show will play it, and **Original** is the file as uploaded. Songs whose file was rewritten (limiter, compression) just play as they are now.
- **Play through the show**: plays the song out FPP's own audio (your speakers and FM), applying its Normalize setting the same way the show does, so it's exactly what the show will sound like. A song plays as a one-song temporary playlist, `AudioLeveler-Preview` (so an FM transmitter plugin set to mute when idle, like K-FMT, unmutes for it), which is removed when it stops, and by the plugin's own callback when FPP's playlist ends or fppd starts, if the page wasn't there to do it (browser closed, phone asleep). A video, or any song on a player with MultiSync on, uses fppd's Play Media instead, which plays only on this player: a playlist's media would also be sent to your remotes. (A transmitter set to mute when idle stays muted for Play Media.) It's only allowed while no show is playing, and not when a scheduled show is due to start before the song would finish (it plays in your browser instead). If a show starts, the preview stops. Through the show it always plays leveled.
- It plays at your device's volume: it's for comparing songs, not for setting how loud the show is.

## Audio EQ

The **Audio EQ** tab is a front end for FPP's own 5-band Parametric EQ (the one under Audio/Video Output in Advanced mode), so you can shape the show's sound, for an FM transmitter say, without learning FPP's audio groups. It uses FPP's own bands (60 Hz low shelf, 250 Hz, 1 kHz, 4 kHz, 12 kHz high shelf, ±12 dB) and FPP's own live update, so nothing new runs on the Pi.

- A three-way switch, **Off / Preview / Live**, and the ? beside it has the warnings:
  - **Off**: FPP is untouched and the tab is greyed out.
  - **Preview**: the presets, sliders, test song and meter work, in your browser only. Nothing changes on FPP or the transmitter. Your pick is kept for when you go Live.
  - **Live**: switches FPP's audio to Advanced (Full PipeWire) with the EQ on your sound card. FPP's audio and **fppd restart** for a few seconds, and FPP asks for a reboot. If you were already in Advanced mode, it uses your first group's card and leaves the mode alone (FPP applies the group, which also restarts fppd).
  - In Live, a pick or slider move goes out at once through FPP's own live EQ update, with no restart, and the plugin remembers it (in its own data only). To keep it in FPP through a reboot, press **Save & Apply** (at the right of the Off / Preview / Live switch, yellow when there is something to save): like FPP's own Save & Apply, it writes the EQ into FPP's Audio Output group and **restarts FPP's audio and fppd** for a few seconds. FPP keeps its built audio setup across reboots unless it's applied, so saving the group alone wouldn't last. Save & Apply starts only when you press it and confirm. If something is playing, it asks which you want: **Save & Apply now** (the music stops for a few seconds, then FPP starts the scheduled playlist again from the top; fppd forgets a Stop when it restarts) or **Save & Apply after the show**, which **restarts FPP's audio and fppd later, by itself**, when nobody may be watching. It runs only once FPP is idle and no scheduled playlist's time window is open (nor opens within three minutes): fppd keeps the shows it already ran only in memory, so after a restart it starts any playlist still inside its scheduled time again, even one that finished early or was stopped by hand. So it never interrupts a show or makes one play again. The plugin checks once a minute (started when a playlist stops and when fppd starts), reading FPP's schedule itself (`/api/fppd/schedule/range`), and a request still waiting after 12 hours lapses, so no restart comes days later; the page then says so. You don't need to keep the page open, and the EQ saved is whatever is on air by then. While FPP restarts (after Save & Apply, going Live or Off), a banner counts the seconds with a spinner and the ON AIR lamp blinks, until fppd answers again; then it says FPP is back.
  - An **ON AIR** lamp shows where things stand: **green**, live and saved in FPP; **amber**, on air but not saved in FPP yet (after a reboot FPP plays its last saved EQ); **dark**, not on air, or restarting. Tap or hover it for the details.
  - **Going back to Preview or Off takes out only the plugin's EQ** (and puts back any EQ that card had before); anything else you changed in FPP's Audio Output settings meanwhile stays. Media Backend goes back to what it was (Simple), which restarts FPP's audio and fppd; FPP then asks for a reboot.
- Presets never change: moving a slider makes your own **Custom** setting (the Custom button brings it back), which **+ Save as preset** can keep under a name.
- Leaving the tab stops the test song and turns Preview off. Live stays as it is.
- **My presets**: **+ Save as preset** saves the sliders under your own name (up to 8; the same name updates it, × deletes it). They're kept by the plugin, so they survive closing the page and rebooting.
- **Presets** (fixed): FM Clear, Bass Boost, Loudness, Vocal, Rock, Pop, Old Radio and Flat. The plugin remembers your settings while the EQ is off, like any plugin setting; FPP itself is left untouched.
- **Test song**: plays a song in your browser through the same EQ (Before / After to compare), with an analog-style VU meter (green, yellow, red, and a peak lamp at about −1 dBFS). While the EQ is **Live** and the tab is on screen, the meter shows FPP's own level for the card after the EQ (the meter FPP's Audio Mixer uses, read from fppd's status WebSocket), so you can watch the show itself; FPP stops metering a few seconds after you leave the tab or hide the page. With K-FMT installed, a **TX** lamp shows the transmitter's own peak reading (read-only).
- Going Live, going back and Save & Apply restart FPP's audio and fppd, so each asks first and is refused when a scheduled show is due to start within three minutes. Each warns that a show stopped by hand, or one that finished before the end of its scheduled time, starts again after the restart while that time is still open. Going Live and going back are also refused while anything plays (a preview included); Save & Apply lets you choose to interrupt it. Turning sliders up makes the signal hotter and can overdrive a transmitter; several presets cut more than they boost, so the show may sound a little quieter.
- Live needs FPP's PipeWire audio groups (FPP 10's Simple or Advanced audio); without them the tab says so and Preview still works. FPP's settings and audio groups are only ever changed through FPP's own API, never by writing its files. Uninstalling the plugin while the EQ is live takes it out the same way: only the plugin's EQ comes out of FPP's audio groups. The last step (Media Backend back, or FPP applying the groups) restarts fppd, so it's done only when nothing is playing, no scheduled show is due and no scheduled playlist's time window is open (the uninstall window says first that FPP's audio and fppd are restarting); otherwise the groups are saved without the EQ, and the uninstall window (and the plugin's log) says plainly that **the EQ is still on air, even after a reboot**, until you do the one step it names after the show (Media Backend back to Simple, or Save & Apply in Configure Output Audio Groups). If you changed FPP's Audio Output Groups while the EQ was Live, going Off asks whether to keep those changes or put back the groups you had before; uninstall keeps the changes and writes the earlier groups into the log.

## Videos

The videos in FPP's videos folder get their own **Videos** tab beside **Songs** (it appears once the folder has videos). The two lists are kept separate: each tab has its own numbers and target advisor, switching tabs starts the selection and filter fresh, and **Measure** / **Level all** only work on the tab that's open, so leveling your songs never touches a video and the other way round. A video's sound is measured and leveled the same way as a song, so a video in a playlist plays as loud as the songs around it. Every fix, recommendation, Background, Skip and speaker matching work the same, and automatic leveling covers new videos too.

- **Only the sound is touched.** On FPP versions with Normalize, a volume-only fix goes through FPP's Normalize and the file isn't changed at all. Otherwise the file is rewritten with the picture, subtitles and any extra sound tracks copied bit for bit (`-c copy`); only the first sound track is re-encoded (AAC at 256 to 320 kbps for MP4/MOV/MKV, Opus for WebM, MP3 320 kbps for AVI). The picture is stream-copied, never re-encoded; in the author's spot checks it came out byte-identical and the sound stayed within a few milliseconds of the picture.
- Videos with no sound track aren't listed at all (the Videos tab says how many were left out), and jobs skip them. Finding out is a quick look at each video's header (ffprobe, no decoding), done in the background by `bin/probe_videos.py` (two at a time, low priority) so the page opens at once even with hundreds of videos; videos appear on the tab as they're checked. Each answer is remembered until the file changes, so a video re-uploaded with sound shows up.
- Videos are backed up like songs (in `backups/videos/`), and they can be large, so keep an eye on free space.
- Internally a video is named `videos/<file>`, the same name FPP's own Normalize uses for it.

## Song info (Title and Artist)

The **Song info** tab lists every song's Title and Artist: what FPP shows while a song plays, and what an FM transmitter plugin sends to car radios as RDS text (Kulp's K-FMT plugin, for one, sends exactly these). The tab's badge counts songs worth a look: no title, no artist, a title that's just a track number, or junk like `(Official Video)`, `[Lyrics]` or a website.

- **Scan for songs** looks in the music folder again, so songs uploaded while the page is open show up (unsaved changes are kept). The Songs and Videos tabs have the same button (**Scan for songs** / **Scan for videos**) beside Measure.
- **Fill blanks from file names** fills in missing titles and artists from file names like `Artist - Title.mp3` (track numbers and a trailing ` (1)` are dropped). Some files are named the other way round, so each row has a **⇄** button to swap Title and Artist.
- **Clean up junk** strips the usual junk from every title and artist.
- You can type straight into any row. Changes are highlighted and nothing is written until you press **Save**.
- **Only the info inside the MP3 changes.** The file name never changes, so sequences and playlists keep finding the song. The audio, including the timing header, stays byte-for-byte the same (checked before every file is replaced), and the file's date is kept. When the new info fits in the tag's spare room, which is usual, the file keeps its size, so FPP's Normalize setting and the song's measurements stay valid. When the tag has to grow, both are moved over to the new size. A backed-up original gets the same info, so **Restore** keeps it.
- MP3s only. Other formats, files using a very old tag format, and files that aren't really MP3s (an M4A renamed `.mp3`, say) are listed but left alone.
- Uploading a song again (from xLights, say) brings back whatever info your computer's copy has. The tab remembers what you saved (`songinfo.json`) and flags any song an upload has changed: **Put back your info** stages your saved info for all of them (look it over, then Save), and each row has **Put back** and **Keep upload's** (for when the new info is the one you want). Nothing is put back on its own, since the upload may be the version you meant. To make a fix stick for good, also make it on your computer.

## Automatic leveling

With **Level new uploads automatically** switched on, which is off by default, songs added or changed afterwards are measured and given their fix with no page visit needed. That covers re-uploads from xLights' FPP Connect, which would otherwise undo leveling. The plugin checks:

- when fppd starts (`lifecycle` callback),
- when a playlist stops (`playlist` callback, `Action: stop` only; the per-item `playing` calls are ignored),
- when the Audio Leveler page opens.

Each check is a quick file comparison run by `bin/auto_check.sh`, which returns at once: fppd waits for callbacks. At most one check runs a minute. Work starts only if there are new songs, runs in the background at low priority, and waits until no show is playing. Songs set to Skip are left alone. A file changed in the last minute (likely still uploading) waits for the next check. Songs that were already there when it was switched on are left for you to level from the page.

## Good to know

- **Clipping it can and can't fix.** Leveling brings every peak under the ceiling, so nothing goes over full scale when it plays. Distortion that was recorded or mastered into a song can't be removed by any leveling tool.

- **Timing stays frame-accurate.** FPP plays audio through GStreamer, which only reads an MP3's gapless information from a tag labelled "LAME". ffmpeg encodes MP3s with LAME but labels that tag "Lavc" or "Lavf", so GStreamer would play the encoder's lead-in and the song would land about 25 ms late against its sequence. Every MP3 the plugin re-encodes or changes losslessly gets its tag relabelled, and **Fix MP3 timing** (on the Songs tab, shown when it finds any) does the same for MP3s ffmpeg made before: only that 9-byte label and its checksum change; the audio, size and file date stay the same, so measurements and Normalize settings stay valid. Raw `.aac` files can't record the lead-in, so the plugin starts the input 1024 samples later instead. The author checked this by decoding each original and result with ffmpeg (as xLights does), applying GStreamer's rule, and lining the two up: they matched to the sample for every format and fix tried (MP3, M4A, AAC, OGG, FLAC and WAV, with volume, limiter and compression). That check isn't a test shipped in this repo.
- **Leveling is slow on a Pi.** Each song is decoded to measure it, then changed and checked again (a re-encoded song is decoded a few times), which can take a minute or more per song at the low priority it runs at, so a whole library can take a few hours. It's safe to leave a big job running overnight, because it waits for shows and keeps going with the browser closed. Speed doesn't affect quality.
- **Uploading a song again replaces the leveled copy** (unless automatic leveling is on). This includes re-uploading after fixing a sequence, or xLights' FPP Connect sending the audio along with a sequence. The plugin flags the song as *Replaced since leveling* (there's a **Replaced** filter for it). Level it again to bring it back on target. The new upload becomes the new original for backups.

## Requirements

FPP 10.0 or later, with `ffmpeg` and `python3` (both on standard FPP images; `ffmpeg` is declared as a dependency). FPPD must be running to measure or level: all the plugin's background work is started by fppd, through its **Audio Leveler: Start Job** command, never by the web server.

The settings are FPP setting rows (`settings.json`, drawn with `PrintPluginSetting` and saved by FPP to `config/plugin.AudioLeveler`).

## Audio Leveler or FPP's built-in Normalize?

Both, on FPP 10.4+: Audio Leveler drives FPP's Normalize (see above) and adds the readout, suggestions, Background levels, automatic leveling, the optional limiter and the MP3 timing fix. On older FPP, which has no Normalize, Audio Leveler does the leveling itself.

## Files

| Path | Purpose |
|---|---|
| `pluginInfo.json` | Plugin listing: name, description, FPP versions, dependencies and privacy disclosure |
| `menu.inc` | Adds the page to FPP's Content Setup menu |
| `content.php`, `assets/audioleveler.js`, `assets/audioleveler.css` | The Content Setup page |
| `api.php` | `/api/plugin/AudioLeveler/...` endpoints (also loaded by `content.php` for its helpers) |
| `bin/leveler.py` | Background worker that runs ffmpeg |
| `bin/auto_check.sh` | Automatic leveling check: started from the callbacks and the page, returns at once |
| `bin/eq_apply_after.sh` | "Save & Apply after the show": when a playlist stops, and when fppd starts, asks the plugin's own eq/apply once a minute until it's done (it waits unless FPP is idle and no scheduled playlist's time window is open, and lapses after 12 hours); one copy at a time, runs detached |
| `bin/preview_cleanup.sh` | Removes a leftover `AudioLeveler-Preview` playlist once it isn't playing: started from the callbacks, runs detached and returns at once |
| `bin/mp3lossless.py` | Lossless MP3 volume change (frame `global_gain` edit, as MP3Gain does) |
| `bin/id3tags.py` | Reads and changes an MP3's Title and Artist (the Song info tab); no extra modules needed |
| `commands/descriptions.json` | Declares the "Audio Leveler: Start Job" command to fppd |
| `commands/start_job.sh` | FPP command "Audio Leveler: Start Job": the page asks fppd to run it for a queued job, the video sound check or an automatic-leveling check. Run on its own it does nothing more than that. |
| `bin/probe_videos.py` | Background check for which videos have a sound track |
| `settings.json` | The settings, drawn with FPP's `PrintPluginSetting` |
| `callbacks.sh` | fppd callbacks: lets fppd load the plugin without a restart, runs the automatic leveling check and the preview-playlist cleanup when fppd starts and when a playlist stops (and a requested EQ Save & Apply after the show), and asks a running job to stop after its current song when fppd stops or unloads the plugin |
| `scripts/fpp_install.sh`, `scripts/fpp_uninstall.sh` | Install and uninstall (both safe to run twice; uninstall keeps backups, and a Reinstall keeps everything) |
| `about.php` | Help page |
| `icon.png`, `icon.svg` | Plugin icon |
| `tests/test_worker_lock.py` | Tests for how a queued job starts when another holds the worker lock or the page has moved on (`python3 tests/test_worker_lock.py`; no FPP needed) |
| `LICENSE` | GPLv2 licence text |

The log is `logs/plugin-AudioLeveler.log`.

## Credits

Created by **G Hancox**, built with **Claude**.

## License

GPLv2. See `LICENSE`. Copyright (C) 2026 G Hancox.
