# Business Rules

These rules define valid data and behavior across MusicXFlow. Acceptance scenarios in [user-stories.md](user-stories.md) reference them by ID.

---

## Summary Table

| ID | Category | Rule Name | Summary |
| :--- | :--- | :--- | :--- |
| **BR-01** | Fact | No Account Required | No account creation or sign-in is required to use the app. |
| **BR-02** | Constraint | Named Entity Length | Playlist and custom preset names are 1–25 Unicode grapheme clusters after trimming. |
| **BR-03** | Constraint | Named Entity Characters & Uniqueness | Any language, digits, spaces, punctuation, and emojis allowed; no line breaks; case-insensitive uniqueness. |
| **BR-04** | Constraint | Custom Playlist Capacity | A custom playlist holds at most 10,000 tracks. |
| **BR-05** | Action Enabler | Missing Metadata Fallbacks | Fallback values for missing title, artist, album, genre, and artwork. |
| **BR-06** | Action Enabler | Listening History Retention | History keeps up to 50 tracks and 20 albums, deduplicated and ordered by recency; 10-second play threshold. |
| **BR-07** | Constraint | Non-Destructive Library Actions | Deleting a playlist or unfavoriting never deletes the underlying audio file. |
| **BR-08** | Fact | Album Identity | An album is uniquely identified by album name + album artist (falling back to track artist). |
| **BR-09** | Constraint | Custom Equalizer Presets Limit & Immutability | Up to 20 custom presets; built-in presets are immutable. |
| **BR-10** | Action Enabler | Equalizer Scope & Persistence | Equalizer applies globally and persists its last state; defaults to off and Flat on first launch. |
| **BR-11** | Constraint | About Screen & Legal Disclosures | Offline legal notices, GPLv3 text, copyright, source link, and third-party licenses. |
| **BR-12** | Computation | Equalizer DSP Chain & Auto-Preamp | Auto-preamp formula, signal chain order, limiter parameters, bypass, and reset behavior. |
| **BR-13** | Action Enabler | Imported Copy Deletion & Reconciliation | Atomic reference cleanup, playback recovery, and crash reconciliation on iOS. |
| **BR-14** | Constraint | Track Identity | Stable internal IDs preserve references across successful rescans. |
| **BR-15** | Constraint | Safe Imports & Duplicates | Recoverable per-file imports; identical iOS copies are skipped. |
| **BR-16** | Constraint | Access & Reconciliation | Permission loss and incomplete scans never imply deletion. |
| **BR-17** | Action Enabler | Playback & Queue Policies | Defined controls, shuffle order, failure handling, and session snapshots. |
| **BR-18** | Constraint | Interface Languages | English and Spanish; persisted language preference and locale-independent data. |
| **BR-19** | Constraint | Network Boundaries & Consent | Local music stays private; approved SDK requests follow consent and privacy settings. |
| **BR-20** | Constraint | Banner Placements | Foreground banners only, without blocking controls or interrupting audio. |
| **BR-21** | Action Enabler | JSON Update Notices | Bounded metadata checks and explicit store navigation; no self-installation. |
| **BR-22** | Action Enabler | Chosen Covers | Albums and playlists can use the Listener's image or a built-in design; audio files never change. |

---

## Detailed Rules

### Access & Privacy

#### BR-01 — No Account Required
- **Category:** Fact
- **Rule:** Using MusicXFlow does not require creating an account or signing in.

---

### Naming & Capacity Constraints

#### BR-02 — Named Entity Length
- **Category:** Constraint
- **Rule:** The name of a custom playlist (or custom equalizer preset, per BR-09) must contain between **1 and 25 user-perceived characters (Unicode grapheme clusters)** after trimming leading and trailing whitespace. A compound emoji counts as a single character.

#### BR-03 — Named Entity Characters & Uniqueness
- **Category:** Constraint
- **Rule:** Names allow letters from any language, digits, spaces, punctuation, and emojis, but not line breaks. Store the trimmed display name in Unicode NFC. Compute a uniqueness key with locale-independent Unicode full case folding followed by NFC. Preserve accents: `Cafe` and `Café` are distinct names, but composed and decomposed spellings of `Café` are the same name. Enforce uniqueness separately for custom playlists and custom presets in the database. Renaming an entity to its own current key is allowed. The Unicode implementation/version must be pinned and shared across both platforms; [SQLite's built-in `NOCASE`](https://www.sqlite.org/datatype3.html#collating_sequences) only folds ASCII and is insufficient.

#### BR-04 — Custom Playlist Capacity
- **Category:** Constraint
- **Rule:** A custom playlist can contain up to **10,000 tracks**.

---

### Library Metadata & Identity

#### BR-05 — Missing Metadata Fallbacks
- **Category:** Action Enabler
- **Rule:** When audio metadata fields are missing, the app applies the following fallbacks:
  - **Title:** File name without its final recognized audio extension from [audio-formats.md](audio-formats.md#format-matrix), compared case-insensitively; retain the original file name if no extension matches or removing it leaves an empty name
  - **Artist:** `Unknown` (*Desconocido* in localized UI)
  - **Album:** `Unknown` (*Desconocido* in localized UI)
  - **Genre:** `Other` (*Otros* in localized UI)
  - **Artwork:** A flat placeholder in the color of a known genre; missing and unknown genres share one neutral default
  - Treat absent, empty, and whitespace-only text tags as missing. Missing track number remains unset; missing album artist uses `BR-08`.
  - Store missing metadata as an absent value or stable sentinel; render its translated label at display time (`BR-18`).

#### BR-22 — Chosen Covers
- **Category:** Action Enabler
- **Rule:** The Listener can give an album or a custom playlist one of their images or a built-in design with a color, and can go back to the original cover at any time.
  - A chosen album cover takes precedence over the covers in its files and is shown by its songs everywhere. A playlist without a chosen cover shows the one of its first track.
  - The app keeps its own square copy of the image, at most 1080 px, and never writes to audio files or to the original image. Picking uses the system's picker and needs no permission.
  - The choice of an album is removed with the album under `BR-13`. Copies that are no longer used are deleted at the next start.

#### BR-08 — Album Identity
- **Category:** Fact
- **Rule:** An album is identified by **`(album_name, album_artist)`**. Trim, normalize to NFC, and apply the case-folded key rules from `BR-03` to each component; preserve accents and original display text. If album artist is missing, use the track artist. Missing fields use stable sentinels, never translated `Unknown` labels. Tracks with no album title and the same artist share the unknown-album group; this grouping does not claim those files came from one actual release.

---

### Favorites, Playlists & History

#### BR-06 — Listening History Retention
- **Category:** Action Enabler
- **Rule:** Listening history stores up to **50 recently played tracks** and **20 recently played albums**, with no duplicates. A track qualifies after 10 cumulative seconds of audible playback during its current playback occurrence, or on natural completion if shorter than 10 seconds. Paused time and seeking over content do not count. Pausing/resuming the same occurrence retains its counter; starting a new occurrence resets it. Record the track and album once when the occurrence qualifies, moving existing entries to the top. Use internal IDs to deduplicate.

#### BR-07 — Non-Destructive Library Actions
- **Category:** Constraint
- **Rule:** Deleting a custom playlist or removing a track, playlist, or album from favorites never deletes the underlying audio file from storage.

---

### Equalizer & Audio DSP

#### BR-09 — Custom Equalizer Presets Limit & Immutability
- **Category:** Constraint
- **Rule:** The Listener can save up to **20 custom equalizer presets**. Preset names follow **BR-02** and **BR-03**. Built-in presets cannot be modified or deleted; if the Listener edits a built-in preset and chooses to save, it must be saved as a new custom preset.
  - Updating a custom preset replaces its saved payload only after an explicit save. Deleting the selected custom preset keeps the current gains and preamp settings as an unsaved custom adjustment, clears the saved preset selection, and preserves the master switch. Renaming a selected preset changes its label without changing the sound. Editing or resetting gains changes the active adjustment without overwriting a saved preset.

#### BR-10 — Equalizer Scope & Persistence
- **Category:** Action Enabler
- **Rule:** The equalizer applies globally to all playback and persists its last state across app restarts. On first launch, the equalizer is **disabled (off)** and set to the **Flat** preset.

#### BR-12 — Equalizer DSP Chain & Auto-Preamp
- **Category:** Computation
- **Rule:**
  1. **Auto-preamp formula:** Automatic preamp gain is the negative of the highest point of the combined curve of all bands, rounded up to 0.1 dB, because adjacent bands add their gains and a shelf with a high Q overshoots, even one that only cuts:
     $$\text{preamp}_{\text{auto}} = -\max(0, \max_{f,r} \textstyle\sum_i G_i(f, r))\ \text{dB}$$
     $f$ covers 20 Hz–20 kHz and $r$ every rate at which the equalizer works, so the preamp does not change between files. An excess of up to 0.01 dB is ignored.
  2. **Signal chain order:** `Preamp → 10 Bands → Output Limiter`.
  3. **Bands:** Each band has a frequency (20 Hz–20 kHz), a gain (±12 dB), and a Q (0.3–10). The first band can be a low shelf and the last one a high shelf. Built-in presets use the standard frequencies and Q; custom presets store every property. Manual preamp ranges from −24 to 0 dB.
  4. **Output limiter:** Ceiling `-1 dBFS`, attack `5 ms`, release `50 ms`, automatic makeup gain disabled. The limiter remains active in manual preamp mode as well, since adjacent bands can sum gain.
  5. **Bypass:** Turning the equalizer off leaves the signal unchanged. During playback the filters stay without effect, because removing them would cut the audio, and they leave the engine with the next source. The equalizer works at the rate of the file and never lowers it. See [audio-formats.md](audio-formats.md#decoding-equalizer-and-output).
  6. **Reset:** Resetting returns all 10 bands to `0 dB` and their standard frequency and Q, and switches preamp back to automatic mode.
  7. **Transition validation:** Apply smoothing when changing gains, switching presets, or toggling bypass. Use the limiter after the bands and disable any additional engine normalization or automatic gain that would alter the specified comparison.

---

### Storage Integrity (iOS)

#### BR-13 — Imported Copy Deletion & Reconciliation
- **Category:** Action Enabler
- **Rule:** Deleting an imported audio copy on iOS removes its references from the library, custom playlists, favorites, listening history, and playback queue while preserving the relative order of all remaining items.
  - Any album left with zero tracks is also removed from favorites and listening history.
  - If the deleted track was the current track, the next available track in the queue is selected from the beginning (`0:00`) in a **paused** state; if no tracks remain, the queue becomes empty.
  - Database references are updated inside a single database transaction **after** deleting the file copy.
  - If the app terminates between file deletion and the database transaction, startup reconciliation detects missing imported files and completes the reference cleanup **before** restoring the playback queue.
  - A failed deletion preserves all database references. If playback was stopped to attempt the deletion, retain its position in a paused state and report the failure. Temporary file protection or storage access failures are governed by `BR-16`, not treated as confirmed deletion.

---

### Library Identity & Import Recovery

#### BR-14 — Track Identity
- **Category:** Constraint
- **Rule:** Each indexed track has an immutable internal ID. Playlists, favorites, history, and queue entries reference this ID rather than names, tags, or display paths.
  - On Android, map the MediaStore volume and row ID to the internal ID and preserve it while that source entry remains present. Updating tags or renaming a file without changing its source entry preserves references. Detect row replacement using provider generation information where available; once an entry is confirmed removed, a later source entry receives a new ID. Do not infer identity solely from file name, title, artist, or size.
  - Identical files at different Android source entries remain separate tracks. Moving a file in a way that creates a different provider entry is treated as removal plus addition unless identity can be established; do not promise automatic reference recovery for that case.
  - iOS imports assign an internal ID independent of the selected file name, then use `BR-15` to detect subsequent imports of the same bytes. App-owned paths are relative and use internal storage names so equal file names cannot overwrite one another.

#### BR-15 — Safe Imports & Duplicates
- **Category:** Constraint
- **Rule:** Import local audio files readable by the bundled engine according to [audio-formats.md](audio-formats.md), leaving original files unchanged. Folder selection includes supported audio in readable descendants; do not follow symlinks outside the selection or revisit directories. Unsupported or unreadable entries are skipped with a summary. If a Files provider cannot supply a local copy while offline, report that file as unavailable without fetching the music through an app network service. Advertising and update traffic remain separate under `BR-19`.
  - Before copying, record a pending import in an app-owned journal. Stream into a temporary file, probe its container/codec with the engine without starting playback, validate local audio support, and compute byte size and SHA-256. Do not transcode or alter tags. An existing committed iOS copy with the same size and checksum is a duplicate: skip it and retain its original ID and references. Different encodings of the same performance are separate files, not byte-identical duplicates.
  - Rename the completed file into its final app-owned location on the same volume, then commit the library record and completion state in a database transaction. Only committed records appear in the library. Serialize duplicate detection and commit so concurrent selections cannot create duplicate copies.
  - On cancellation, insufficient space, invalid content, or I/O failure, remove that import's temporary files and keep earlier completed imports. Never overwrite an existing copy. Report imported, duplicate, skipped, and failed counts.
  - At startup, recover before restoring the queue: remove abandoned temporary files and uncommitted final copies identified by the journal, then clear their pending records. Preserve committed imports. Recovery is idempotent and never sweeps unrelated app or user files.

#### BR-16 — Access & Reconciliation
- **Category:** Constraint
- **Rule:** Reconcile removals only after a successful, complete scan of an accessible, authorized source. Distinguish not-found from permission denied, unavailable volume/provider, canceled scan, I/O failure, and temporarily protected iOS files.
  - When access is lost, preserve tracks, playlists, favorites, history, and queue references. Show affected tracks as unavailable, pause if the active source cannot be read, and offer a retry or system-settings action appropriate to the cause. Retry after access returns without duplicating entities.
  - Removing or unmounting an SD card is a temporary volume-access failure, not evidence that each song is corrupt or deleted. When the active source's volume changes from available to unavailable, pause playback or recovery, retain the current position and existing references, and do not probe or append its remaining songs. Repeated unavailable events do not interrupt recovery past an already unavailable selection. Reinserting the card restores availability but never resumes playback automatically; require explicit retry. Manual navigation to another source remains available and retains the paused state.
  - Stage scan results and commit additions, changes, and confirmed removals together after completion. A partial or failed scan cannot trigger destructive cleanup.
  - Confirmed removals clean references and empty albums as in `BR-13`. If the current track is removed during reconciliation, select the next available track at `0:00` paused, or clear the queue if none remain. Revoked access never triggers automatic file deletion.

---

### Playback Policies

#### BR-17 — Playback & Queue Policies
- **Category:** Action Enabler
- **Rule:** Use one playback coordinator for app and system controls.
  - Selecting a track from an ordered library, album, or playlist replaces the queue with that visible ordered collection and starts the selected occurrence. Starting from a search result uses the displayed track results. Unavailable items are skipped with feedback. Queue entries have occurrence IDs, allowing a track to appear more than once.
  - Play and pause retain the current position. Seeking clamps to the track's valid range and retains playing/paused state. Previous restarts the current track when position is greater than 3 seconds; otherwise it selects the preceding occurrence at `0:00`. With no preceding entry it resets the current track at any position, including the first 3 seconds and `0:00`; the button remains enabled for an opened track without a blocking error. Manual next/previous preserve playing/paused state and restarting retains occurrence identity. At the last entry, Next wraps only in repeat-queue mode; otherwise it stops at the end. Repeat-one affects natural completion, not manual skipping.
  - Explicit retry restores the engine position only when its last accepted source matches the selected track's source. If the selected source was never opened, retry starts at `0:00` rather than inheriting another song's position.
  - Reordering upcoming entries leaves the current occurrence and position unchanged. Removing the current queue entry stops it and selects the next available occurrence at `0:00` paused; removing the last entry clears the player. These actions never delete audio. Playlist duplicates are allowed and count toward `BR-04` by occurrence.
  - Shuffle preserves the current occurrence and randomizes the remaining occurrences without replacement for that pass. Manual Previous uses actual playback history. Disabling shuffle restores the explicitly edited queue order and sets its cursor to the current occurrence without restarting it. Repeat-queue starts another pass and reshuffles when shuffle remains enabled. Play Next inserts immediately after the current occurrence even with shuffle enabled; Add to Queue appends to the remaining order. Explicit reordering is honored until another shuffle pass.
  - With shuffle enabled, record successfully opened occurrences in visit order, including explicit queue selections. Previous at 3 seconds or less follows that history rather than neighboring shuffled entries; its adjacent-track preview uses the same target. With shuffle disabled, Previous follows queue order, including after an explicit jump. Keep duplicate occurrences distinct, discard removed occurrences from the visit history, and clear that history when replacing the queue. This navigation history is separate from the qualified listening history in `BR-06`.
  - Natural completion follows repeat-off, repeat-queue, or repeat-one. A failed occurrence is attempted at most once during a single error-recovery traversal, even with repeat enabled. Source errors advance through eligible queue occurrences instead of repeatedly trying a failed repeat-one occurrence.
  - When a selected occurrence's volume is already known to be unavailable, skip it without opening the source and continue to the next eligible occurrence, retaining playing/paused state and the original queue references. For example, phone `a` → unavailable SD `b` → phone `c` advances from `a` to `c`; it does not apply the active-volume interruption policy in `BR-16` merely because `b` is selected.
  - Continue after the album is enabled by default and applies to exhaustion of the current queue. When playback is requested and this option is enabled, natural completion at the queue end or exhaustion of eligible queue occurrences after a source error may append the next library track not already in the queue, preserving library order after the current track and wrapping once. Queue/repeat candidates take priority over library continuation. For error recovery, freeze library candidates at the first source failure and try each previously unqueued track ID at most once; preserve the failed-occurrence set while appending candidates. Stop and report the error when the option is disabled or neither the queue nor that snapshot has a playable candidate. A paused selection does not automatically extend the queue, and manual Next never invokes library continuation. Output/device failures always stop for explicit retry, regardless of this option; never loop indefinitely on corrupt files.
  - Keep at most one automatic continuation candidate provisional while opening it. If it fails before playback progress or natural completion confirms it, remove that provisional occurrence and restore the preceding selection and visit history before trying another. Retain the Listener's original queue entries. Even without an identifiable volume-loss event, an entirely unreadable library must not leave thousands of failed candidates in the queue. Skip known unavailable volumes; a confirmed active-volume loss stops recovery under `BR-16`.
  - Persist the queue, occurrence order, shuffle state, repeat mode, current occurrence, and position in a transaction after committed queue/mode changes, pause, seek, and track changes. Checkpoint progress at least once per second while playback is active and the OS allows execution. Orderly pause/reopen restores the saved position; unexpected termination may lose up to one checkpoint interval. Recover storage before restoring the session. A restored session is always paused and does not resume from a stale interruption event.
  - Lock-screen, notification, headset, and Bluetooth commands follow these same policies, including preserved playing/paused state on Next and Previous. System controls appear when the first track opens in a run and show its title, artist, album, and the cover the app shows (`BR-22`). A missing artist uses the app's label, in its language, and a default cover is always the dark one, because Android writes in white over it. A system pause, or a single-button press that toggles playback, received while a track opens leaves it paused.
  - One press of a wired headset button toggles playback and two select Next. Wireless headsets translate their own gestures into play, pause, Next, and Previous. Android sends headset buttons to the phone app during a call.
  - Playback resumes by itself only after a temporary interruption that paused it. A pause by the Listener, another player taking over, or an external output disconnected during the interruption cancels that resumption. Leaving the app keeps the music playing; closing it from the recent apps stops the music.
  - The default repeat mode is off and shuffle is disabled. Empty-queue play, next, and previous are disabled or no-ops. Per-source access failures follow `BR-16`.

---

### Languages & Search

#### BR-18 — Interface Languages
- **Category:** Constraint
- **Rule:** Support English (`en`) and Spanish (`es`) in the release interface, including validation, permission explanations, errors, settings, accessibility labels, and media controls supplied by the app. OS-owned permission dialogs and controls follow system localization.
  - The language setting offers System, English, and Spanish; default to System. Resolve supported device preferences by language code (for example `es-MX` to `es`) and fall back to English if none match. An explicit choice overrides device changes and persists across restarts. System mode follows device language changes.
  - Changing language updates the interface without restarting playback, resetting the queue, or changing saved data. Preserve user-entered names and track metadata exactly as provided. Built-in preset IDs and missing-metadata sentinels stay unchanged; their display labels are translated.
  - Keep the authoritative English legal texts intact and available offline in both interface languages. Translated explanatory labels do not replace original licenses or third-party notices.
  - Search matches titles, artists, and albums by substring using normalized Unicode, locale-independent case folding, and removal of diacritic marks; `Corazón` matches `corazon` and `niño` matches `nino`. Preserve display text. Search normalization is separate from accent-preserving uniqueness keys (`BR-03`). Trim the query; an empty query restores browsing and no match displays a localized empty state. Results from an older query never replace newer results.

---

### Licensing & Legal

#### BR-11 — About Screen & Legal Disclosures
- **Category:** Constraint
- **Rule:** The app includes an **About** screen displaying:
  - Copyright notice: `Copyright (C) 2026 Tony Villegas Hurtado`
  - License notice: GNU GPL v3 or later (`GPL-3.0-or-later`)
  - No-warranty notice and redistribution rights
  - Offline access to the full legal texts
  - Link to the corresponding source code for the installed version
  - Licenses of all bundled third-party components, including `libmpv`
  - Opening any external link requires an explicit Listener action via the system browser.

---

### Advertising & Updates

#### BR-19 — Network Boundaries & Consent
- **Category:** Constraint
- **Rule:** Core music features work offline. Network access is limited to approved banner/consent SDK traffic, the release JSON query, and external links explicitly opened by the Listener. Do not upload audio, music metadata, artwork, paths, library contents, or listening activity, or use them for ad targeting. Sharing a song hands its file to the app the Listener picks; MusicXFlow sends nothing itself. Disclose actual SDK data collection and hosting logs; do not describe the complete app as having zero network/data collection.
  - Refresh consent through the SDK on foreground launch, show required forms, and request ads only when its current eligibility permits. Provide required privacy options; serialize callbacks and re-check eligibility after changes. Unknown/error states without SDK-established eligibility show no ad and never prevent music use.
  - First-party code remains GPL-3.0-or-later. Proposed ad/native/consent dependencies require separate license review; unresolved compatibility blocks their distribution. Follow [network-and-services.md](network-and-services.md).

#### BR-20 — Banner Placements
- **Category:** Constraint
- **Rule:** Only foreground banners are in scope. Reserve accessible space separate from playback controls, navigation, sliders, and dialogs. Banners do not pause, duck, replace, or interrupt audio. No interstitial, app-open, rewarded, or audio/video-ad placements are allowed.
  - Dispose screen-owned banners, suppress background requests/refreshes, and handle offline, no-fill, and failure without blocking dialogs. Use test ad units during development and tests. Privacy forms and update notices cannot overlap. SDK initialization and ad requests are deduplicated and respect current eligibility (`BR-19`).

#### BR-21 — JSON Update Notices
- **Category:** Action Enabler
- **Rule:** Query a configured HTTPS JSON feed for the matching platform, distribution channel, and exact application ID using the contract in [network-and-services.md](network-and-services.md#feed-contract). The endpoint is pending; no configured URL means no request.
  - Automatic checks default on, can be disabled, and run at most once per 24 hours after foreground launch; manual checks have a 60-second attempt limit. Deduplicate requests, enforce a 10-second deadline and 64 KiB decoded response limit, validate types/destinations, and compare integer build numbers. The feed cannot change code, consent, ad configuration, or feature flags.
  - Newer builds produce a dismissible localized notice after required consent UI settles. Equal/older matching builds show no update; failures and missing channels remain distinguishable from up-to-date. Cached results retain their timestamp. Network failure never blocks playback.
  - Update opens only the approved matching store listing after explicit user action. No APK download, installer permission, mandatory update gate, or self-updating path is included. Configuration and license prerequisites remain release checks.
