# User Stories Backlog

This backlog decomposes MusicFlow's use cases into **INVEST** vertical slices ready to be created as **GitHub Issues**.

Conventions applied:
- **Story Format** (Mike Cohn, *User Stories Applied*): `As a <role>, I want <goal>, so that <benefit>.`
- **Organization** (Jeff Patton, *User Story Mapping*): Grouped by user-facing Epics.
- **Acceptance Criteria** (Gojko Adzic, *Specification by Example*): Gherkin (`Given / When / Then`) scenarios.
- **Global Quality Gates:** Every story inherits [definition-of-done.md](./definition-of-done.md).

---

## Pre-Sprint Technical Spike

### SPIKE-01: Validate `mpv_audio_kit` (`libmpv`) audio engine prototype on reference devices
- **Type:** Technical Spike (blocks feature implementation)
- **Reference:** [architecture.md](./architecture.md#audio-engine-validation-spike)
- **Goal:** Prove on Samsung Galaxy A13 (Android 13) and iPhone SE 3rd gen (iOS 16) that `mpv_audio_kit` behind `AudioEngine` meets all 7 validation criteria (10-band live EQ, lock-screen controls, call/headset interruptions, `NFR-01`/`NFR-03`/`NFR-11`, paused restore & reconciliation, 16 KB page alignment, and LGPL/FFmpeg license compliance).

---

## Epic 1 — Library Ingestion & Metadata

### US-01: Scan local audio files on Android
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-05`, `NFR-09`
- **Story:** As a Listener on Android, I want the app to automatically scan my device for MP3 music files once I grant audio permission, so that my library is ready to play without manual setup.
- **Acceptance Criteria:**
  - **Given** the Listener grants audio read permission (`READ_MEDIA_AUDIO` on API 33+, `READ_EXTERNAL_STORAGE` on API 26–32),
    **when** the initial scan runs via `MediaStore` (`content://`),
    **then** all MP3 files of 30 seconds or longer are indexed and displayed in the library.
  - **Given** the device contains ringtones, notification sounds, or audio clips shorter than 30 seconds,
    **when** the scan runs,
    **then** those files are excluded from the library.

### US-02: Manually rescan the library on Android
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-06`
- **Story:** As a Listener on Android, I want to trigger a manual library rescan, so that newly added or removed MP3 files appear accurately in my library.
- **Acceptance Criteria:**
  - **Given** the Listener has added new MP3 files or removed existing ones on the device,
    **when** the Listener triggers a manual rescan,
    **then** new valid MP3s are added and removed files are reconciled without losing existing playlists or favorites for unchanged tracks.

### US-03: Import audio files from Files on iOS
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-05`, `NFR-06`
- **Story:** As a Listener on iOS, I want to import MP3 files or folders from the system Files app, so that my music remains available inside MusicFlow even if the original files are moved.
- **Acceptance Criteria:**
  - **Given** the Listener selects one or more MP3 files or folders in the iOS document picker,
    **when** the import completes,
    **then** MusicFlow stores its own copy referenced by a relative path inside the app container and indexes each valid MP3.
  - **Given** an original file in Files is later moved or renamed,
    **when** the Listener plays the imported track in MusicFlow,
    **then** playback succeeds using the app's local copy.

### US-04: Extract track metadata and apply fallbacks
- **Use Case:** `UC-01` | **Rules:** `BR-05`, `BR-08` | **NFRs:** `NFR-05`
- **Story:** As a Listener, I want the app to read track metadata and artwork—and apply sensible defaults when tags are missing—so that every song is identifiable and properly grouped.
- **Acceptance Criteria:**
  - **Given** an MP3 file with ID3v1, ID3v2.3, or ID3v2.4 tags (ISO-8859-1, UTF-16, or UTF-8),
    **when** it is indexed,
    **then** title, artist, album artist, album, genre, track number, duration, and cover art are extracted accurately.
  - **Given** an MP3 file is missing metadata fields,
    **when** it is indexed,
    **then** fallbacks from `BR-05` are applied (title = filename, artist/album = Unknown, genre = Other, default cover art).
  - **Given** two different artists each have an album with the same title,
    **when** the library groups albums,
    **then** they remain separate albums according to `BR-08`.

### US-05: Handle denied audio permissions gracefully
- **Use Case:** `UC-01` | **Rules:** — | **NFRs:** `NFR-09`
- **Story:** As a Listener, I want a clear explanation and a shortcut to system settings if I deny audio permissions, so that I understand what is unavailable and can enable access whenever I choose.
- **Acceptance Criteria:**
  - **Given** the app requests audio read permission on Android,
    **when** the Listener denies the permission,
    **then** the app explains clearly what it cannot do, provides a button to open system app settings, and remains open without crashing.

### US-06: Delete imported audio copies on iOS
- **Use Case:** `UC-15` | **Rules:** `BR-13` | **NFRs:** `NFR-06`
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
- **Use Case:** `UC-11` | **Rules:** `BR-08` | **NFRs:** `NFR-03`, `NFR-07`
- **Story:** As a Listener, I want to browse my music by tracks, albums, artists, and genres and sort by title, artist, or date added, so that I can quickly find what I feel like hearing.
- **Acceptance Criteria:**
  - **Given** an indexed library,
    **when** the Listener switches between Tracks, Albums, Artists, and Genres views,
    **then** items are grouped accurately (using `BR-08` for albums) and remain smooth on 5,000 tracks (`NFR-03`).
  - **Given** any library list view,
    **when** the Listener selects a sort order (Title, Artist, or Date Added),
    **then** the list reorders immediately according to the chosen criterion.

### US-08: Search library in real time without case or accent sensitivity
- **Use Case:** `UC-11` | **Rules:** `BR-08` | **NFRs:** `NFR-07`
- **Story:** As a Listener, I want to search by track title, artist, or album as I type without worrying about accents or capitalization, so that I can locate songs effortlessly.
- **Acceptance Criteria:**
  - **Given** a track titled "Corazón" exists in the library,
    **when** the Listener types "corazon" in the search bar,
    **then** "Corazón" appears in the live results as the Listener types.
  - **Given** a query matching an artist or album name in mixed case,
    **when** the Listener types the query,
    **then** matching tracks, albums, and artists are displayed immediately.

---

## Epic 3 — Core Playback, Queue & System Integration

### US-09: Control track playback and scrub timeline
- **Use Case:** `UC-02` | **Rules:** — | **NFRs:** `NFR-01`, `NFR-07`
- **Story:** As a Listener, I want to play, pause, skip next/previous, and scrub along the progress bar, so that I have full control over the active track.
- **Acceptance Criteria:**
  - **Given** a track is selected from the library,
    **when** the Listener taps it,
    **then** audible playback starts in ≤ 1 second (`NFR-01`).
  - **Given** a track is playing or paused,
    **when** the Listener taps play/pause, next, previous, or drags the progress bar,
    **then** the audio engine responds accurately and updates the playback position.

### US-10: Manage playback queue order and additions
- **Use Case:** `UC-12` | **Rules:** — | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to view the upcoming queue, reorder or remove tracks, and add tracks to play next or at the end, so that I can shape my listening session on the fly.
- **Acceptance Criteria:**
  - **Given** an active playback queue,
    **when** the Listener reorders or removes upcoming tracks,
    **then** the queue updates immediately without interrupting the currently playing track.
  - **Given** the Listener selects "Play Next" or "Add to Queue" on a track,
    **when** the action completes,
    **then** the track is inserted immediately after the current track or appended to the end of the queue respectively.

### US-11: Toggle shuffle and repeat playback modes
- **Use Case:** `UC-12` | **Rules:** — | **NFRs:** —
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
    **then** tracks play in shuffled order.

### US-12: Restore last playback session in paused state
- **Use Case:** `UC-02` | **Rules:** — | **NFRs:** `NFR-02`, `NFR-06`
- **Story:** As a Listener, I want the app to remember my queue, current track, and playback position when I reopen it—always paused—so that I can resume right where I left off without unexpected sound.
- **Acceptance Criteria:**
  - **Given** the Listener was at `01:42` of a track in a queue and closes the app,
    **when** the Listener reopens MusicFlow,
    **then** the queue, track, and position (`01:42`) are restored in a **paused** state and playback never starts automatically.

### US-13: Continue playback in background with system and hardware controls
- **Use Case:** `UC-02` | **Rules:** — | **NFRs:** `NFR-09`
- **Story:** As a Listener, I want music to keep playing when I leave the app or lock the screen, and to control it from notifications, lock screen, headsets, or Bluetooth devices, so that I can listen hands-free.
- **Acceptance Criteria:**
  - **Given** a track is playing,
    **when** the Listener backgrounds the app or locks the screen,
    **then** audio continues uninterrupted and media controls appear in the notification shade and lock screen.
  - **Given** wired or Bluetooth media controls are used (play/pause, next, previous),
    **when** a hardware media button is pressed,
    **then** MusicFlow executes the corresponding playback command.

### US-14: Handle audio focus loss, calls, and headset disconnection
- **Use Case:** `UC-02` | **Rules:** — | **NFRs:** `NFR-09`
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
    **then** MusicFlow retains the track and position but remains **paused** until the Listener taps play.
  - **Given** a manual pause or permanent audio focus loss occurs,
    **when** the interruption ends,
    **then** automatic resumption is canceled and playback waits for the Listener to tap play.

### US-15: Skip missing or corrupted audio files without crashing
- **Use Case:** `UC-02` | **Rules:** — | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want the app to skip missing or corrupted MP3 files and notify me instead of crashing, so that my listening session continues smoothly.
- **Acceptance Criteria:**
  - **Given** a queue is playing and the next track's file has been deleted from the phone or is corrupted,
    **when** that track's turn arrives,
    **then** MusicFlow skips it, informs the Listener, and plays the next playable track.
  - **Given** no playable tracks remain in the queue,
    **when** all remaining tracks fail to load,
    **then** playback stops cleanly and the app never crashes.

---

## Epic 4 — 10-Band Equalizer & Audio DSP

### US-16: Adjust 10-band equalizer frequencies in real time
- **Use Case:** `UC-13` | **Rules:** `BR-10`, `BR-12` | **NFRs:** `NFR-07`, `NFR-11`
- **Story:** As a Listener, I want to adjust 10 frequency bands (31 Hz to 16 kHz) from −12 to +12 dB in 0.5 dB steps and hear changes live, so that I can tailor the sound to my preferences.
- **Acceptance Criteria:**
  - **Given** a track is playing with the equalizer enabled,
    **when** the Listener moves any of the 10 bands (31, 62, 125, 250, 500 Hz; 1, 2, 4, 8, 16 kHz) between −12 and +12 dB in 0.5 dB steps,
    **then** the change is audible in ≤ 200 ms without clicks or playback interruption (`NFR-11`).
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
- **Use Case:** `UC-13` | **Rules:** `BR-10`, `BR-12` | **NFRs:** `NFR-11`
- **Story:** As a Listener, I want a master toggle to compare audio with and without the equalizer and a reset button to return all bands to 0 dB, so that I can A/B test my adjustments easily.
- **Acceptance Criteria:**
  - **Given** the equalizer is enabled with custom gains,
    **when** the Listener turns the master switch off,
    **then** the entire DSP chain is bypassed immediately without interrupting playback (`BR-12`).
  - **Given** the equalizer has non-zero band gains or manual preamp,
    **when** the Listener taps Reset,
    **then** all 10 bands return to `0 dB` and preamp returns to automatic mode (`BR-12`).

### US-19: Control preamp gain with automatic mode and output limiter
- **Use Case:** `UC-13` | **Rules:** `BR-12` | **NFRs:** `NFR-11`
- **Story:** As a Listener, I want a preamp control (−12 to 0 dB in 0.5 dB steps) with an automatic mode and output limiter, so that boosting bands never introduces digital output clipping.
- **Acceptance Criteria:**
  - **Given** auto-preamp is enabled and the highest positive band gain is `+5 dB`,
    **when** the DSP chain runs,
    **then** preamp gain is set to `−5 dB` per `BR-12`.
  - **Given** the equalizer is enabled in either auto or manual preamp mode and test signals approach `0 dBFS`,
    **when** processed through the `Preamp → 10 Bands → Limiter` chain,
    **then** no output sample peak exceeds `−1 dBFS` (`NFR-11`).

### US-20: Create, rename, edit, and delete custom equalizer presets
- **Use Case:** `UC-14` | **Rules:** `BR-02`, `BR-03`, `BR-09` | **NFRs:** `NFR-06`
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
    **then** its 10 band gains, auto/manual preamp mode, and manual preamp value are restored while preserving the master EQ on/off state.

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
  - **Given** the Listener deletes a custom playlist,
    **when** deletion completes,
    **then** the playlist is removed while all underlying MP3 files remain intact (`BR-07`).

### US-22: Add, remove, and reorder tracks in a custom playlist
- **Use Case:** `UC-04` | **Rules:** `BR-04`, `BR-07` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to add, remove, and reorder tracks inside a custom playlist, so that I can curate the exact listening sequence.
- **Acceptance Criteria:**
  - **Given** a custom playlist has fewer than 1,000 tracks,
    **when** the Listener adds, removes, or reorders tracks,
    **then** changes persist accurately and removing a track never deletes its audio file (`BR-07`).
  - **Given** a custom playlist already contains 1,000 tracks,
    **when** the Listener attempts to add another track,
    **then** the app prevents the addition and informs them of the 1,000-track limit (`BR-04`).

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

### US-25: Mark and unmark favorite albums
- **Use Case:** `UC-09` | **Rules:** `BR-07`, `BR-08` | **NFRs:** `NFR-06`
- **Story:** As a Listener, I want to mark and unmark full albums as favorites, so that I can jump straight to albums I love.
- **Acceptance Criteria:**
  - **Given** any album identified by `BR-08`,
    **when** the Listener toggles its favorite status,
    **then** the album is added to or removed from Favorite Albums without deleting any audio files (`BR-07`).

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
  - **Given** a published release of MusicFlow,
    **when** comparing the About screen, Google Play listing, and repository release tag,
    **then** all links identify the exact same version and point to the downloadable corresponding source code with build instructions (excluding author signing keys).
  - **Given** the Listener taps an external link in the About screen,
    **when** the tap occurs,
    **then** the link opens explicitly via the system browser (`BR-11`).
