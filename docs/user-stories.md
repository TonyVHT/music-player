# User Stories Backlog

Each story describes a user outcome and the scenarios that verify it. All stories follow the applicable checks in [definition-of-done.md](definition-of-done.md) and [testing-strategy.md](testing-strategy.md). Reference these IDs from issues, pull requests, and tests.

---

## Pre-Sprint Technical Spike

### SPIKE-01: Validate `mpv_audio_kit` (`libmpv`) audio engine prototype on reference devices
- **Type:** Technical experiment; gates engine adoption and engine-dependent features
- **Reference:** [architecture.md](./architecture.md#audio-engine-validation-spike)
- **Time limit:** Five working days, up to 40 hours of implementation and investigation.
- **Goal:** Evaluate local source access, the [native format matrix](audio-formats.md#format-matrix), representative lossless source rates/depths, live DSP and bypass, start latency, background controls, interruption policies, paused engine opening, builds, native page-size compatibility, and license/source availability using the minimal harness in architecture.md. Test both reference phones and an additional Android 16 KB environment without adding decoders or transcoding files.
- **Deliverable:** Reproducible harness and a report with measurements, build/native revisions, pass/fail/inconclusive outcome, blockers, and adoption decision. Full browsing/memory benchmarks and database recovery belong to product tests. An inconclusive experiment does not approve the engine.

---

## Epic 1 — Library Ingestion & Metadata

### US-01: Scan local audio files on Android
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08`, `BR-14`, `BR-16` | **NFRs:** `NFR-05`, `NFR-06`, `NFR-09`
- **Story:** As a Listener on Android, I want the app to scan local music formats supported by its bundled engine once I grant audio permission, so that my compressed and lossless files appear in one library.
- **Acceptance Criteria:**
  - **Given** the Listener grants audio read permission (`READ_MEDIA_AUDIO` on API 33+, `READ_EXTERNAL_STORAGE` on API 26–32),
    **when** the initial scan runs via `MediaStore` (`content://`),
    **then** readable audio files in the validated native format set, 30 seconds or longer and excluding ringtones/notification sounds, are indexed with stable internal IDs after the complete scan commits (`NFR-05`, `BR-14`, `BR-16`).
  - **Given** the device contains ringtones, notification sounds, or audio clips shorter than 30 seconds,
    **when** the scan runs,
    **then** those files are excluded from the library.
  - **Given** MediaStore contains FLAC, ALAC/M4A, WAV, AAC/M4A, Opus/Ogg, Vorbis/Ogg, and MP3 fixtures supported by the bundled engine,
    **when** a complete scan runs,
    **then** eligible files from every family are discovered without an `audio/mpeg`-only filter, and codec/container identity is obtained from probing (`NFR-05`).
  - **Given** a file has an audio extension but the bundled engine cannot decode its contents,
    **when** a complete scan runs,
    **then** the file is left out of the library, the result shows how many were unsupported, and a track that was already in the library keeps its references (`BR-16`).

### US-02: Manually rescan the library on Android
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08`, `BR-14`, `BR-16` | **NFRs:** `NFR-05`, `NFR-06`
- **Story:** As a Listener on Android, I want to trigger a manual library rescan, so that newly added or removed supported audio files appear accurately in my library.
- **Acceptance Criteria:**
  - **Given** the Listener has added supported audio files or removed existing ones on the device,
    **when** the Listener triggers a manual rescan,
    **then** new valid audio files are added and confirmed removals are reconciled without losing playlists or favorites for unchanged tracks, regardless of format.
  - **Given** an existing MediaStore source entry has updated tags or a changed display name,
    **when** a complete rescan succeeds,
    **then** its internal ID, playlist occurrences, favorites, and history remain unchanged (`BR-14`).
  - **Given** a scan loses permission, encounters an unavailable volume, fails, or is canceled,
    **when** it stops before completing,
    **then** no destructive reconciliation occurs and all existing references are preserved (`BR-16`).
  - **Given** a complete authorized scan confirms the current track was removed,
    **when** reconciliation commits,
    **then** references are cleaned and the next available track is selected at `0:00` paused, or the queue becomes empty (`BR-16`).

### US-03: Import audio files from Files on iOS
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08`, `BR-14`, `BR-15`, `BR-16` | **NFRs:** `NFR-05`, `NFR-06`
- **Story:** As a Listener on iOS, I want to import supported compressed and lossless audio files or folders from Files, so that my music remains available inside MusicXFlow even if the originals are moved.
- **Acceptance Criteria:**
  - **Given** the Listener selects audio files or folders from the native format matrix in the iOS document picker,
    **when** the import completes,
    **then** MusicXFlow stores byte-identical app-owned copies referenced by relative paths, validates their native codec/container support, and indexes completed imports without re-encoding (`NFR-05`, `NFR-06`).
  - **Given** an original file in Files is later moved or renamed,
    **when** the Listener plays the imported track in MusicXFlow,
    **then** playback succeeds using the app's local copy.
  - **Given** the same file bytes were already imported under a different file name,
    **when** the Listener imports them again,
    **then** the import is counted as a duplicate, no second copy or track is created, and the existing track ID and references are preserved (`BR-15`).
  - **Given** a batch contains two different supported audio files with the same file name,
    **when** both imports complete,
    **then** both tracks are stored under separate internal paths without overwriting either copy.
  - **Given** a selected file has a misleading extension or an unsupported codec/profile,
    **when** the engine probes its contents,
    **then** detected supported audio can import, while unsupported content is skipped with a localized explanation; no decoder download or transcoding is attempted.
  - **Given** an import is canceled, runs out of space, or includes invalid/unavailable files,
    **when** the batch finishes or stops,
    **then** completed tracks remain usable, incomplete copies are cleaned, and imported/duplicate/skipped/failed counts are shown (`BR-15`).
  - **Given** the app terminates between journal creation, copying, rename, or database commit,
    **when** it restarts,
    **then** repeated recovery preserves committed tracks and removes only abandoned files identified by the import journal.

### US-04: Extract track metadata and apply fallbacks
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-05`
- **Story:** As a Listener, I want the app to read track metadata and artwork—and apply sensible defaults when tags are missing—so that every song is identifiable and properly grouped.
- **Acceptance Criteria:**
  - **Given** a supported audio file with the valid version-specific ID3 tags, Vorbis/Opus comments, FLAC metadata/pictures, MP4/iTunes atoms, or available WAV tags listed in [audio-formats.md](audio-formats.md#discovery-and-metadata),
    **when** it is indexed,
    **then** available title, artist, album artist, album, genre, track number, duration, and embedded cover art match fixture expectations and the detected codec/container is retained for validation reports (`NFR-05`).
  - **Given** a supported file is missing metadata fields or its container carries no tags,
    **when** it is indexed,
    **then** fallbacks from `BR-05` are applied (title = filename, artist/album = Unknown, genre = Other, default cover art).
  - **Given** an untagged file named `Concert.FLAC` or `Concert.m4a`,
    **when** it is indexed,
    **then** its fallback title is `Concert` and playback remains available without a metadata conversion step (`BR-05`).
  - **Given** two different artists each have an album with the same title,
    **when** the library groups albums,
    **then** they remain separate albums according to `BR-08`.

### US-05: Handle denied audio permissions gracefully
- **Use Case:** `UC-01` | **Rules:** `BR-16` | **NFRs:** `NFR-06`, `NFR-09`
- **Story:** As a Listener, I want a clear explanation and a shortcut to system settings if I deny audio permissions, so that I understand what is unavailable and can enable access whenever I choose.
- **Acceptance Criteria:**
  - **Given** the app requests audio read permission on Android,
    **when** the Listener denies the permission,
    **then** the app explains clearly what it cannot do, provides a button to open system app settings, and remains open without crashing.
  - **Given** a populated library and active playback,
    **when** audio permission is revoked and the active source becomes unreadable,
    **then** playback pauses, affected entries are marked unavailable, and playlists, favorites, history, and queue references are retained (`BR-16`).
  - **Given** access was lost and later restored,
    **when** a complete retry succeeds,
    **then** available tracks recover their existing references without duplicate entities or automatic playback.
  - **Given** music is playing from a removable SD card,
    **when** the card is ejected, unmounted, or removed unexpectedly,
    **then** playback pauses with a localized access error, affected tracks appear unavailable, and the current position, library, playlists, favorites, history, and existing queue references are retained.
  - **Given** that SD card is inserted again,
    **when** its volume becomes readable,
    **then** availability is restored without resuming playback; an explicit retry reopens the selected source at the retained position.

### US-06: Delete imported audio copies on iOS
- **Use Case:** `UC-15` | **Rules:** `BR-13`, `BR-16` | **NFRs:** `NFR-06`
- **Story:** As a Listener on iOS, I want to delete imported audio copies from within the app, so that I can free device storage without touching my original files.
- **Acceptance Criteria:**
  - **Given** the Listener requests to delete an imported copy,
    **when** the confirmation dialog is displayed,
    **then** it states that the original file will not be touched and that references will be removed per `BR-13`.
  - **Given** an imported copy is currently playing and belongs to a playlist, favorites, and history,
    **when** the Listener confirms deletion,
    **then** playback stops, only the app's copy is deleted, all references are cleaned atomically in a DB transaction, and the next available track is selected from the start in a paused state (or queue becomes empty if none remain).
  - **Given** file deletion fails due to an I/O error,
    **when** the error occurs,
    **then** all database references are preserved and the Listener is informed of the error.
  - **Given** the app terminates after deleting the file copy but before completing the DB transaction,
    **when** the app restarts,
    **then** startup reconciliation detects the missing file and completes reference cleanup before restoring the playback queue.

---

## Epic 2 — Library Exploration & Search

### US-07: Browse and sort library by tracks, albums, artists, and genres
- **Use Case:** `UC-11` | **Rules:** `BR-08`, `BR-18` | **NFRs:** `NFR-03`, `NFR-07`, `NFR-14`
- **Story:** As a Listener, I want to browse my music by tracks, albums, artists, and genres and sort by title, artist, or date added, so that I can quickly find what I feel like hearing.
- **Acceptance Criteria:**
  - **Given** an indexed library,
    **when** the Listener switches between Tracks, Albums, Artists, and Genres views,
    **then** items are grouped accurately (using `BR-08` for albums) and remain smooth on 5,000 tracks (`NFR-03`).
  - **Given** any library list view,
    **when** the Listener selects a sort order (Title, Artist, or Date Added),
    **then** results update within 300 ms on the benchmark library (`NFR-14`). Text sorts use case-folded, accent-preserving keys from `BR-03`; default to ascending text and newest-first Date Added, with internal ID as a stable tie-breaker. Album/artist/genre groups use their name for Title, relevant artist display for Artist when available (otherwise group name), and their latest member addition for Date Added.

### US-08: Search library in real time without case or accent sensitivity
- **Use Case:** `UC-11` | **Rules:** `BR-08`, `BR-18` | **NFRs:** `NFR-07`, `NFR-14`
- **Story:** As a Listener, I want to search by track title, artist, or album as I type without worrying about accents or capitalization, so that I can locate songs effortlessly.
- **Acceptance Criteria:**
  - **Given** a track titled "Corazón" exists in the library,
    **when** the Listener types "corazon" in the search bar,
    **then** "Corazón" appears within 300 ms of the final input on the benchmark library (`NFR-14`).
  - **Given** a query matching an artist or album name in mixed case,
    **when** the Listener types the query,
    **then** matching tracks, albums, and artists are displayed within 300 ms using `BR-18` normalization.
  - **Given** a query has no matches or is empty after trimming,
    **when** results update,
    **then** the app displays a localized no-results state or restores browsing respectively.
  - **Given** an earlier query completes after a newer query,
    **when** the earlier result arrives,
    **then** it is discarded and the current results remain unchanged.

---

## Epic 3 — Core Playback, Queue & System Integration

### US-09: Control track playback and scrub timeline
- **Use Case:** `UC-02` | **Rules:** `BR-17` | **NFRs:** `NFR-01`, `NFR-05`, `NFR-06`, `NFR-07`
- **Story:** As a Listener, I want to play, pause, skip next/previous, and scrub along the progress bar, so that I have full control over the active track.
- **Acceptance Criteria:**
  - **Given** a track is selected from the library,
    **when** the Listener taps it,
    **then** audible playback starts in ≤ 1 second (`NFR-01`).
  - **Given** an ordered album or playlist,
    **when** the Listener selects one of its tracks,
    **then** that collection becomes the queue and playback starts at the selected occurrence (`BR-17`).
  - **Given** the current position is greater than 3 seconds,
    **when** Previous is pressed,
    **then** the current track restarts at `0:00`; at 3 seconds or less it selects the preceding occurrence, if present.
  - **Given** the first occurrence is opened without a blocking error,
    **when** Previous is pressed at `0:00` or during its first 3 seconds,
    **then** it resets to `0:00` without reopening or replacing the occurrence, and retains its playing/paused state.
  - **Given** shuffle is enabled and the Listener jumps from `t1` to `t7` using the queue,
    **when** Previous is pressed at 3 seconds or less,
    **then** it returns to the visited `t1` occurrence rather than `t7`'s queue neighbor; reordering the queue does not change that visit history.
  - **Given** shuffle is disabled and the Listener jumps from `t1` to `t6` in an ordered queue,
    **when** Previous is pressed at 3 seconds or less,
    **then** it selects the preceding queued `t5` occurrence.
  - **Given** playback is paused,
    **when** the Listener seeks or selects Next/Previous,
    **then** the resulting position/track follows `BR-17` and remains paused.
  - **Given** the queue is empty or the current entry is the last one,
    **when** controls are used,
    **then** empty controls are disabled/no-ops and end-of-queue behavior follows `BR-17` without an out-of-range error.
  - **Given** a queue mixes supported compressed files and 16/24-bit lossless sources at different rates through 192 kHz,
    **when** the Listener plays, seeks, or advances between them,
    **then** every validated file plays through the bundled engine, positions remain correct, and stored file bytes and source parameters are unchanged (`NFR-05`, `NFR-06`).

### US-10: Manage playback queue order and additions
- **Use Case:** `UC-12` | **Rules:** `BR-17` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to view the upcoming queue, reorder or remove tracks, and add tracks to play next or at the end, so that I can shape my listening session on the fly.
- **Acceptance Criteria:**
  - **Given** an active playback queue,
    **when** the Listener reorders or removes upcoming tracks,
    **then** the displayed queue matches the committed occurrence order, the current occurrence and position remain unchanged, and playback continues without interruption.
  - **Given** the Listener selects "Play Next" or "Add to Queue" on a track,
    **when** the action completes,
    **then** the track is inserted immediately after the current track or appended to the end of the queue respectively.
  - **Given** the current queue occurrence is removed,
    **when** the change commits,
    **then** it stops and the next available occurrence is selected at `0:00` paused, or the queue/player clears if none remain. Original files are unchanged.
  - **Given** the same track is added twice,
    **when** one occurrence is removed or moved,
    **then** the other occurrence remains independently addressable (`BR-17`).

### US-11: Toggle shuffle and repeat playback modes
- **Use Case:** `UC-12` | **Rules:** `BR-17` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to toggle shuffle mode and cycle repeat modes (off, repeat queue, repeat one), so that playback matches my mood.
- **Acceptance Criteria:**
  - **Given** repeat mode is off and the last track in the queue finishes,
    **when** playback reaches the end,
    **then** playback stops cleanly.
  - **Given** repeat queue or repeat one is enabled,
    **when** the current track finishes,
    **then** playback loops the queue or replays the current track respectively.
  - **Given** shuffle mode is toggled on,
    **when** advancing through the queue,
    **then** the current occurrence and position are preserved and remaining occurrences play without replacement for that pass (`BR-17`).
  - **Given** shuffle is active and the Listener uses Play Next or reorders upcoming entries,
    **when** the current track ends,
    **then** the explicit upcoming order is honored until the next shuffle pass.
  - **Given** shuffle is active,
    **when** it is disabled,
    **then** the explicitly edited queue order is restored without restarting the current occurrence.
  - **Given** repeat-one is enabled,
    **when** the Listener manually selects Next,
    **then** the player advances according to queue boundaries rather than replaying the current occurrence.

### US-12: Restore last playback session in paused state
- **Use Case:** `UC-02` | **Rules:** `BR-16`, `BR-17` | **NFRs:** `NFR-02`, `NFR-06`
- **Story:** As a Listener, I want the app to remember my queue, current track, and playback position when I reopen it—always paused—so that I can resume right where I left off without unexpected sound.
- **Acceptance Criteria:**
  - **Given** the Listener paused at `01:42` and the session snapshot was committed,
    **when** the Listener reopens MusicXFlow,
    **then** the queue, track, and position (`01:42`) are restored in a **paused** state and playback never starts automatically.
  - **Given** playback terminates unexpectedly after a progress checkpoint,
    **when** the app reopens,
    **then** the last committed position restores paused within the checkpoint tolerance in `BR-17`, after storage recovery.
  - **Given** saved shuffle and repeat modes and duplicate track occurrences,
    **when** the session restores,
    **then** the occurrence order, current occurrence, shuffle state, and repeat mode match the committed snapshot.

### US-13: Continue playback in background with system and hardware controls
- **Use Case:** `UC-02` | **Rules:** `BR-17` | **NFRs:** `NFR-09`
- **Story:** As a Listener, I want music to keep playing when I leave the app or lock the screen, and to control it from notifications, lock screen, headsets, or Bluetooth devices, so that I can listen hands-free.
- **Acceptance Criteria:**
  - **Given** a track is playing,
    **when** the Listener backgrounds the app or locks the screen,
    **then** audio continues uninterrupted and media controls appear in the notification shade and lock screen.
  - **Given** wired or Bluetooth media controls are used (play/pause, next, previous),
    **when** a hardware media button is pressed,
    **then** MusicXFlow executes the corresponding playback command.

### US-14: Handle audio focus loss, calls, and headset disconnection
- **Use Case:** `UC-02` | **Rules:** `BR-17` | **NFRs:** `NFR-09`
- **Story:** As a Listener, I want playback to pause automatically on calls, audio focus loss, or headset disconnection—and only resume when safe—so that music never blasts unexpectedly.
- **Acceptance Criteria:**
  - **Given** music is playing,
    **when** a phone call or transient audio interruption starts,
    **then** music pauses without requiring phone-state permission (`READ_PHONE_STATE`).
  - **Given** music was paused by a transient interruption (e.g., a call),
    **when** the interruption ends,
    **then** playback resumes from the same position **only if** it was playing beforehand, the system allows resumption, audio focus is regained, and no cancellation event occurred.
  - **Given** a call interrupted music that was playing over headphones,
    **when** the headphones are disconnected during the call and the call later ends,
    **then** MusicXFlow retains the track and position but remains **paused** until the Listener taps play.
  - **Given** a manual pause or permanent audio focus loss occurs,
    **when** the interruption ends,
    **then** automatic resumption is canceled and playback waits for the Listener to tap play.

### US-15: Skip missing or corrupted audio files without crashing
- **Use Case:** `UC-02` | **Rules:** `BR-16`, `BR-17` | **NFRs:** `NFR-05`, `NFR-06`
- **Story:** As a Listener, I want the app to skip missing, corrupt, or unsupported audio files and notify me instead of crashing, so that my listening session continues smoothly.
- **Acceptance Criteria:**
  - **Given** a queue is playing and the next track's file has been deleted from the phone or is corrupted,
    **when** that track's turn arrives,
    **then** MusicXFlow skips it, informs the Listener, and plays the next playable track.
  - **Given** a mixed queue contains phone track `a`, SD track `b`, and phone track `c`, and the SD is already unavailable while `a` plays,
    **when** `a` completes or the Listener selects Next,
    **then** `b` is skipped without opening it, `c` plays, the original queue references remain, and the SD error does not block navigation. Manual skipping while paused keeps `c` paused.
  - **Given** an SD removal paused its active song in a mixed queue,
    **when** the Listener presses Next to select a phone track,
    **then** navigation remains usable and selects the phone track at `0:00` paused, without automatic resumption.
  - **Given** `a` is at 30 seconds and selecting `b` fails before its source opens,
    **when** access or the file is repaired and the Listener retries `b`,
    **then** `b` starts at `0:00`; retry of the same previously opened source instead restores its retained position.
  - **Given** the last song of an album is missing, corrupt, or unsupported and Continue after the album is enabled,
    **when** recovery exhausts eligible queue occurrences,
    **then** MusicXFlow informs the Listener and continues with the next library track outside the current queue, skipping failed library candidates within a bounded snapshot (`BR-17`).
  - **Given** no playable tracks remain in the eligible queue and continuation is disabled or its candidate snapshot has no playable track,
    **when** recovery exhausts those candidates,
    **then** playback stops cleanly, the error remains visible, and the app never crashes.
  - **Given** all remaining occurrences fail while repeat-one or repeat-queue is enabled,
    **when** error recovery traverses the queue,
    **then** each queued occurrence is tried at most once before eligible library continuation is attempted; each new snapshot candidate is also tried at most once, and playback stops with an error if none succeeds (`BR-17`).
  - **Given** the session is paused or an output/device failure occurs,
    **when** recovery cannot continue in the queue,
    **then** the app does not automatically extend the queue or start playback through library continuation.
  - **Given** every library candidate becomes unreadable without a volume event,
    **when** automatic continuation tries its bounded snapshot,
    **then** failed provisional candidates are removed, the original queue is retained, and at most one extra candidate is present at a time.
  - **Given** a removable volume containing the active source becomes unavailable,
    **when** the app receives the volume event during playback or recovery,
    **then** recovery stops immediately with a temporary-access error instead of probing the rest of the card or classifying its songs as corrupt (`BR-16`).

---

## Epic 4 — 10-Band Equalizer & Audio DSP

### US-16: Adjust 10-band equalizer frequencies in real time
- **Use Case:** `UC-13` | **Rules:** `BR-10`, `BR-12` | **NFRs:** `NFR-07`, `NFR-11`
- **Story:** As a Listener, I want to adjust 10 frequency bands (31 Hz to 16 kHz) from −12 to +12 dB in 0.5 dB steps and hear changes live, so that I can tailor the sound to my preferences.
- **Acceptance Criteria:**
  - **Given** a track is playing with the equalizer enabled,
    **when** the Listener moves any of the 10 bands (31, 62, 125, 250, 500 Hz; 1, 2, 4, 8, 16 kHz) between −12 and +12 dB in 0.5 dB steps,
    **then** the change is audible in ≤ 200 ms without clicks or playback interruption (`NFR-11`).
  - **Given** the Listener opens the tuning of a band,
    **when** its frequency, Q, or gain changes, or the first or last band becomes a shelf,
    **then** the curve shows the combined result at the rate of the open file and the audio follows it (`BR-12`).
  - **Given** the equalizer curve is visible,
    **when** the Listener drags the point of a band,
    **then** its gain follows the finger in 0.5 dB steps; while tuning, in 0.1 dB steps and its frequency follows too.
  - **Given** the Listener adjusts the equalizer and closes the app,
    **when** the app is reopened,
    **then** the equalizer preserves its enabled/disabled state and band settings (`BR-10`).

### US-17: Select built-in equalizer presets
- **Use Case:** `UC-13` | **Rules:** `BR-10`, `BR-12` | **NFRs:** `NFR-11`
- **Story:** As a Listener, I want to choose from 10 built-in equalizer presets, so that I can quickly switch sound profiles for different genres.
- **Acceptance Criteria:**
  - **Given** the equalizer screen is open,
    **when** the Listener selects any of the 10 built-in presets (Flat, Rock, Pop, Jazz, Classical, Electronic, Hip-hop, Bass Boost, Treble Boost, Vocal),
    **then** all 10 band gains match the specification table in [architecture.md](./architecture.md#built-in-preset-gains-db), auto-preamp activates (`BR-12`), and the master EQ on/off switch retains its current state.
  - **Given** the Listener selected Rock with EQ enabled and closes the app,
    **when** the app is reopened,
    **then** Rock remains selected, EQ remains enabled, the queue restores paused, and the Rock curve applies as soon as playback starts.

### US-18: Toggle equalizer bypass and reset bands to flat
- **Use Case:** `UC-13` | **Rules:** `BR-10`, `BR-12` | **NFRs:** `NFR-05`, `NFR-11`
- **Story:** As a Listener, I want a master toggle to compare audio with and without the equalizer and a reset button to return all bands to 0 dB, so that I can A/B test my adjustments easily.
- **Acceptance Criteria:**
  - **Given** the equalizer is enabled with custom gains,
    **when** the Listener turns the master switch off,
    **then** the entire DSP chain is bypassed within the 200 ms transition limit without clicks or playback interruption (`BR-12`, `NFR-11`).
  - **Given** the equalizer has non-zero band gains or manual preamp,
    **when** the Listener taps Reset,
    **then** all 10 bands return to `0 dB` and preamp returns to automatic mode (`BR-12`), and Undo brings the adjustment back.
  - **Given** a validated 24-bit/192 kHz lossless source is playing,
    **when** the Listener toggles EQ,
    **then** the chain processes at 192 kHz and bypass leaves the signal unchanged, without re-encoding the file or promising an identical device output rate; transitions meet `NFR-11`.

### US-19: Control preamp gain with automatic mode and output limiter
- **Use Case:** `UC-13` | **Rules:** `BR-12` | **NFRs:** `NFR-11`
- **Story:** As a Listener, I want a preamp control (−24 to 0 dB in 0.5 dB steps) with an automatic mode and output limiter, so that boosting bands never introduces digital output clipping.
- **Acceptance Criteria:**
  - **Given** auto-preamp is enabled and the combined curve reaches `+5 dB` at its highest point,
    **when** the DSP chain runs,
    **then** preamp gain is set to `−5 dB` per `BR-12`.
  - **Given** auto-preamp is enabled and no band has a positive gain,
    **when** a shelf with a high Q makes the curve rise above `0 dB`,
    **then** the preamp compensates that peak too (`BR-12`).
  - **Given** the equalizer is enabled in either auto or manual preamp mode and test signals approach `0 dBFS`,
    **when** processed through the `Preamp → 10 Bands → Limiter` chain,
    **then** no output sample peak exceeds `−1 dBFS` (`NFR-11`).

### US-20: Create, rename, edit, and delete custom equalizer presets
- **Use Case:** `UC-14` | **Rules:** `BR-02`, `BR-03`, `BR-09`, `BR-10`, `BR-12` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to save, rename, update, and delete my own equalizer presets, so that I can reuse my favorite custom sound profiles.
- **Acceptance Criteria:**
  - **Given** the Listener modifies the bands of a built-in preset (e.g., Jazz),
    **when** the Listener chooses to save,
    **then** the app prompts for a new custom preset name and leaves Jazz unchanged (`BR-09`).
  - **Given** the Listener enters a preset name,
    **when** saving or renaming,
    **then** the name is validated against `BR-02` (1–25 grapheme clusters) and `BR-03` (no line breaks, case-insensitive uniqueness).
  - **Given** the Listener already has 20 custom presets,
    **when** attempting to save a 21st custom preset,
    **then** the app prevents creation and explains the 20-preset limit (`BR-09`).
  - **Given** a custom preset is saved,
    **when** selected later,
    **then** its 10 bands (gain, frequency, Q, and shelf), auto/manual preamp mode, and manual preamp value are restored while preserving the master EQ on/off state.
  - **Given** a saved custom preset has been adjusted,
    **when** the Listener explicitly saves the changes,
    **then** its saved payload is replaced without creating another preset.
  - **Given** the active custom preset is renamed or deleted,
    **when** the action completes,
    **then** renaming updates its label, while deletion retains the sound as an unsaved adjustment and clears the saved selection; the master switch retains its state (`BR-09`).

---

## Epic 5 — Playlists, Favorites & Listening History

### US-21: Create, rename, and delete custom playlists
- **Use Case:** `UC-03`, `UC-04`, `UC-05` | **Rules:** `BR-02`, `BR-03`, `BR-07` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to create, rename, and delete my own playlists, so that I can organize my music into personal collections.
- **Acceptance Criteria:**
  - **Given** the Listener is creating or renaming a playlist,
    **when** they enter a name longer than 25 Unicode grapheme clusters,
    **then** the app rejects it and informs them that the maximum is 25 characters (`BR-02`).
  - **Given** a playlist named "Workout" already exists,
    **when** the Listener attempts to create "workout",
    **then** the app rejects the duplicate name (`BR-03`).
  - **Given** a valid unique name or a rename that keeps the entity's own normalized key,
    **when** the Listener saves it,
    **then** creation/rename succeeds and the trimmed NFC name persists.
  - **Given** a blank name, a line break, or a canonically equivalent duplicate such as composed/decomposed `Café`,
    **when** the Listener saves it,
    **then** validation rejects the input using `BR-02` and `BR-03` with a localized explanation.
  - **Given** the Listener deletes a custom playlist,
    **when** deletion completes,
    **then** the playlist is removed while all underlying audio files remain intact (`BR-07`).

### US-22: Add, remove, and reorder tracks in a custom playlist
- **Use Case:** `UC-04` | **Rules:** `BR-04`, `BR-07`, `BR-17` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to add, remove, and reorder tracks inside a custom playlist, so that I can curate the exact listening sequence.
- **Acceptance Criteria:**
  - **Given** a custom playlist exists,
    **when** the Listener adds, removes, or reorders tracks,
    **then** valid changes persist in occurrence order, additions respect `BR-04`, and removing an occurrence never deletes its audio file (`BR-07`). Removal and reordering remain available at capacity.
  - **Given** a custom playlist already contains 10,000 tracks,
    **when** the Listener attempts to add another track,
    **then** the app prevents the addition and informs them of the 10,000-track limit (`BR-04`).
  - **Given** a playlist has 9,999 occurrences,
    **when** a two-track batch would exceed the limit,
    **then** the entire addition is rejected without partial insertion. Duplicate tracks are allowed and each occurrence counts toward capacity (`BR-17`).

### US-23: Browse auto-generated playlists by genre, artist, and album
- **Use Case:** `UC-06` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-03`
- **Story:** As a Listener, I want automatically generated playlists for each genre, artist, and album, so that I can play grouped music without manual curation.
- **Acceptance Criteria:**
  - **Given** an indexed library,
    **when** the Listener opens auto-generated playlists,
    **then** playlists are available for every genre, artist, and album (respecting `BR-05` and `BR-08`).
  - **Given** the library changes (rescan, import, or iOS deletion),
    **when** auto-generated playlists are viewed,
    **then** they reflect the updated library automatically.

### US-24: Mark and unmark favorite tracks
- **Use Case:** `UC-07`, `UC-08` | **Rules:** `BR-07` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to mark and unmark individual tracks as favorites, so that I can access my favorite songs quickly.
- **Acceptance Criteria:**
  - **Given** any track in the library or player,
    **when** the Listener toggles its favorite status,
    **then** the track is added to or removed from the Favorites list without deleting the audio file (`BR-07`).

### US-25: Mark and unmark favorite albums and playlists
- **Use Case:** `UC-09` | **Rules:** `BR-07`, `BR-08` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to mark and unmark full albums and playlists as favorites, so that I can jump straight to the ones I love.
- **Acceptance Criteria:**
  - **Given** any album identified by `BR-08`,
    **when** the Listener toggles its favorite status,
    **then** the album is added to or removed from Favorite Albums without deleting any audio files (`BR-07`).
  - **Given** any custom playlist, including an empty one,
    **when** the Listener toggles its favorite status,
    **then** it is added to or removed from Favorites, where playlists are listed before albums, and keeps its tracks (`BR-07`).

### US-26: View recently played tracks and albums
- **Use Case:** `UC-10` | **Rules:** `BR-06`, `BR-08` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to see lists of my recently played tracks and albums, so that I can easily revisit what I was listening to.
- **Acceptance Criteria:**
  - **Given** a track plays for at least 10 seconds (or completes if shorter than 10 seconds),
    **when** the Listener opens Recently Played,
    **then** the track and its album appear at the top of their respective lists with no duplicates (`BR-06`).
  - **Given** more than 50 distinct tracks or 20 distinct albums have been played,
    **when** a new item is recorded,
    **then** the oldest entry beyond the limit is evicted (`BR-06`).

---

## Epic 6 — Open-Source Compliance & About Screen

### US-27: View copyright, GPLv3 license, third-party notices, and source link
- **Use Case:** `UC-16` | **Rules:** `BR-11` | **NFRs:** `NFR-08`, `NFR-12`
- **Story:** As a Listener or open-source reviewer, I want an About screen with offline legal notices, third-party licenses, and the exact source code link for the installed version, so that I can verify my rights under the GPL.
- **Acceptance Criteria:**
  - **Given** the device is completely offline (airplane mode),
    **when** the Listener opens the About screen,
    **then** `Copyright (C) 2026 Tony Villegas Hurtado`, `GPL-3.0-or-later`, no-warranty notice, redistribution rights, full legal texts, and all third-party licenses (including `libmpv`) are readable offline (`BR-11`).
  - **Given** a published release of MusicXFlow,
    **when** comparing the About screen, Google Play listing, and repository release tag,
    **then** all links identify the exact same version and point to the downloadable corresponding source code with build instructions (excluding author signing keys).
  - **Given** the Listener taps an external link in the About screen,
    **when** the tap occurs,
    **then** the link opens explicitly via the system browser (`BR-11`).

---

## Epic 7 — Language Settings

### US-28: Use MusicXFlow in English or Spanish
- **Use Case:** `UC-17` | **Rules:** `BR-05`, `BR-18` | **NFRs:** `NFR-04`, `NFR-07`, `NFR-14`
- **Story:** As a Listener, I want to use the interface in English or Spanish and choose whether it follows my device language, so that controls and messages are understandable to me.
- **Acceptance Criteria:**
  - **Given** first launch with a Spanish device preference such as `es-MX`,
    **when** MusicXFlow resolves System language,
    **then** its interface is Spanish; an English preference selects English and unsupported preferences fall back to English.
  - **Given** System, English, and Spanish are available in language settings,
    **when** the Listener explicitly selects English or Spanish and restarts the app,
    **then** the choice remains selected regardless of device language; switching back to System follows supported device preferences.
  - **Given** music is playing and the library contains user names, metadata, and missing tags,
    **when** the Listener switches language,
    **then** app labels, errors, preset labels, missing-tag labels, and accessibility messages change while playback, queue, IDs, names, and metadata remain unchanged.
  - **Given** either supported language and 200% text scaling,
    **when** the Listener navigates each screen and operates the EQ with a screen reader,
    **then** translated controls and values remain reachable, readable, and announced under `NFR-04` and `NFR-07`; original legal texts remain available offline.

---

## Epic 8 — Banners & Privacy

### US-29: Display banners without interrupting music
- **Use Case:** `UC-18` | **Rules:** `BR-19`, `BR-20` | **NFRs:** `NFR-02`, `NFR-03`, `NFR-07`, `NFR-08`, `NFR-15`
- **Story:** As a Listener, I want banners to support the app while playback and controls remain available, so that advertising does not interrupt my music.
- **Acceptance Criteria:**
  - **Given** a visible approved placement and SDK-established ad eligibility,
    **when** a test banner loads,
    **then** it occupies separate accessible space without covering controls or changing playback state, focus, or volume.
  - **Given** the app is offline, inventory is empty, or banner initialization/loading fails,
    **when** the placement becomes unavailable,
    **then** local features remain usable, empty space collapses safely, and no blocking error or immediate retry loop appears.
  - **Given** a screen owns a banner,
    **when** the screen is disposed or the app enters background playback,
    **then** the banner is disposed or suspended as appropriate and no background-service ad requests/refreshes occur.
  - **Given** English or Spanish and 200% text scaling,
    **when** playback controls and banners are displayed,
    **then** controls remain reachable and no interstitial, app-open, rewarded, or audio/video-ad placement is requested.

### US-30: Manage advertising consent and privacy options
- **Use Case:** `UC-19` | **Rules:** `BR-19`, `BR-20` | **NFRs:** `NFR-08`, `NFR-09`, `NFR-12`, `NFR-15`
- **Story:** As a Listener, I want to understand and manage advertising privacy choices, so that the app respects my choices while keeping local music usable.
- **Acceptance Criteria:**
  - **Given** a foreground app launch,
    **when** the first usable screen is rendered,
    **then** the consent service updates eligibility and presents a required form without making network completion a startup prerequisite.
  - **Given** the SDK does not establish permission to request ads,
    **when** consent is unknown, denied for the requested mode, or an error occurs,
    **then** no ineligible banner is requested, no consent is inferred from an app boolean, and music remains usable.
  - **Given** privacy options are required or current eligibility changes,
    **when** the Listener opens Settings and changes choices,
    **then** the required options are accessible, eligibility is re-evaluated, and late callbacks cannot request ads under the previous state.
  - **Given** duplicate consent/startup callbacks and a pending update notice,
    **when** foreground services settle,
    **then** SDK initialization/requests are deduplicated and privacy/update dialogs do not overlap.
  - **Given** the release SDK configuration and privacy policy,
    **when** disclosures and dependency inventories are audited,
    **then** actual collection/sharing and permissions are documented, local music data is excluded from payloads/targeting, and SDK license compatibility is resolved before distribution.

---

## Epic 9 — Update Checks

### US-31: Check release JSON and open an available update
- **Use Case:** `UC-20` | **Rules:** `BR-19`, `BR-21` | **NFRs:** `NFR-02`, `NFR-08`, `NFR-09`, `NFR-16`
- **Story:** As a Listener, I want to check whether a newer app build is available and choose whether to open its store listing, so that I can update without interrupting playback.
- **Acceptance Criteria:**
  - **Given** the update URL has not been configured,
    **when** an automatic or manual check is considered,
    **then** the repository reports not configured and sends no request; the feature remains pending rather than falsely reporting up-to-date.
  - **Given** a configured endpoint and automatic checks enabled,
    **when** a foreground launch occurs at least 24 hours after the last attempt,
    **then** a deduplicated HTTPS check runs after the first usable screen without blocking playback (`BR-21`).
  - **Given** automatic checks are disabled or a manual attempt occurred less than 60 seconds ago,
    **when** another check is considered,
    **then** automatic requests remain disabled or the manual action is throttled respectively, with no background polling.
  - **Given** a valid matching platform/channel/application entry,
    **when** its integer build number is compared with the installed build,
    **then** a greater value offers a dismissible notice with localized notes, while equal/lower values report no newer matching build; string version ordering is not used.
  - **Given** invalid JSON, wrong types, unsupported schema, duplicate matching entries, invalid destinations, oversized content, timeout, or no connection,
    **when** the check fails validation or exceeds its deadline,
    **then** local playback continues, no unsafe link is offered, and a manual retryable error or silent automatic failure is recorded separately from a cached valid result.
  - **Given** a newer build and required consent UI,
    **when** notices are scheduled,
    **then** the update notice waits for consent UI, automatic presentation occurs at most once for that newer build, and dismissing it preserves playback and library access.
  - **Given** a Google Play build with an approved matching store URL,
    **when** the Listener explicitly selects Update,
    **then** the store listing opens without an APK download, installer permission, forced update gate, or changes to consent/ad eligibility.
