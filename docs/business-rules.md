# Business Rules

This catalog defines the atomic domain policies, constraints, and computations that govern MusicFlow across all features. Business rules are independent of UI design and are referenced by [use-cases.md](./use-cases.md) and [user-stories.md](./user-stories.md).

Rules are categorized following Karl Wiegers & Joy Beatty (*Software Requirements*):
- **Fact** — A structural truth about the domain.
- **Constraint** — A restriction on valid data or system behavior.
- **Computation** — A deterministic formula or algorithm.
- **Action Enabler** — A condition that triggers or governs a specific system action.

---

## Summary Table

| ID | Category | Rule Name | Summary |
| :--- | :--- | :--- | :--- |
| **BR-01** | Fact | No Account Required | No account creation or sign-in is required to use the app. |
| **BR-02** | Constraint | Named Entity Length | Playlist and custom preset names are 1–25 Unicode grapheme clusters after trimming. |
| **BR-03** | Constraint | Named Entity Characters & Uniqueness | Any language, digits, spaces, punctuation, and emojis allowed; no line breaks; case-insensitive uniqueness. |
| **BR-04** | Constraint | Custom Playlist Capacity | A custom playlist holds at most 1,000 tracks. |
| **BR-05** | Action Enabler | Missing Metadata Fallbacks | Fallback values for missing title, artist, album, genre, and artwork. |
| **BR-06** | Action Enabler | Listening History Retention | History keeps up to 50 tracks and 20 albums, deduplicated and ordered by recency; 10-second play threshold. |
| **BR-07** | Constraint | Non-Destructive Library Actions | Deleting a playlist or unfavoriting never deletes the underlying audio file. |
| **BR-08** | Fact | Album Identity | An album is uniquely identified by album name + album artist (falling back to track artist). |
| **BR-09** | Constraint | Custom Equalizer Presets Limit & Immutability | Up to 20 custom presets; built-in presets are immutable. |
| **BR-10** | Action Enabler | Equalizer Scope & Persistence | Equalizer applies globally and persists its last state; defaults to off and Flat on first launch. |
| **BR-11** | Constraint | About Screen & Legal Disclosures | Offline legal notices, GPLv3 text, copyright, source link, and third-party licenses. |
| **BR-12** | Computation | Equalizer DSP Chain & Auto-Preamp | Auto-preamp formula, signal chain order, limiter parameters, bypass, and reset behavior. |
| **BR-13** | Action Enabler | Imported Copy Deletion & Reconciliation | Atomic reference cleanup, playback recovery, and crash reconciliation on iOS. |

---

## Detailed Rules

### Access & Privacy

#### BR-01 — No Account Required
- **Category:** Fact
- **Rule:** Using MusicFlow does not require creating an account or signing in.

---

### Naming & Capacity Constraints

#### BR-02 — Named Entity Length
- **Category:** Constraint
- **Rule:** The name of a custom playlist (or custom equalizer preset, per BR-09) must contain between **1 and 25 user-perceived characters (Unicode grapheme clusters)** after trimming leading and trailing whitespace. A compound emoji counts as a single character.

#### BR-03 — Named Entity Characters & Uniqueness
- **Category:** Constraint
- **Rule:** Names allow letters from any language, digits, spaces, punctuation, and emojis, but **not** line breaks. Two custom playlists (or two custom presets) cannot share the same name using **case-insensitive** comparison.

#### BR-04 — Custom Playlist Capacity
- **Category:** Constraint
- **Rule:** A custom playlist can contain up to **1,000 tracks**.

---

### Library Metadata & Identity

#### BR-05 — Missing Metadata Fallbacks
- **Category:** Action Enabler
- **Rule:** When audio metadata fields are missing, the app applies the following fallbacks:
  - **Title:** File name (without extension if applicable, or file name as stored)
  - **Artist:** `Unknown` (*Desconocido* in localized UI)
  - **Album:** `Unknown` (*Desconocido* in localized UI)
  - **Genre:** `Other` (*Otros* in localized UI)
  - **Artwork:** Default placeholder cover art

#### BR-08 — Album Identity
- **Category:** Fact
- **Rule:** An album is uniquely identified by the pair **`(album_name, album_artist)`**. If `album_artist` is missing, the track's `artist` is used instead. This prevents distinct albums that share the same title from being merged.

---

### Favorites, Playlists & History

#### BR-06 — Listening History Retention
- **Category:** Action Enabler
- **Rule:** Listening history stores up to **50 recently played tracks** and **20 recently played albums**, with no duplicates. If an item is played again, it moves to the top of the list. A track counts as played after **10 seconds** of playback, or upon completion if its total duration is shorter than 10 seconds.

#### BR-07 — Non-Destructive Library Actions
- **Category:** Constraint
- **Rule:** Deleting a custom playlist or removing a track or album from favorites never deletes the underlying audio file from storage.

---

### Equalizer & Audio DSP

#### BR-09 — Custom Equalizer Presets Limit & Immutability
- **Category:** Constraint
- **Rule:** The Listener can save up to **20 custom equalizer presets**. Preset names follow **BR-02** and **BR-03**. Built-in presets cannot be modified or deleted; if the Listener edits a built-in preset and chooses to save, it must be saved as a new custom preset.

#### BR-10 — Equalizer Scope & Persistence
- **Category:** Action Enabler
- **Rule:** The equalizer applies globally to all playback and persists its last state across app restarts. On first launch, the equalizer is **disabled (off)** and set to the **Flat** preset.

#### BR-12 — Equalizer DSP Chain & Auto-Preamp
- **Category:** Computation
- **Rule:**
  1. **Auto-preamp formula:** Automatic preamp gain is the negative of the highest positive band gain:
     $$\text{preamp}_{\text{auto}} = -\max(0, g_1, g_2, \dots, g_{10})\ \text{dB}$$
  2. **Signal chain order:** `Preamp → 10 Peaking Bands → Output Limiter`.
  3. **Output limiter:** Ceiling `-1 dBFS`, attack `5 ms`, release `50 ms`, automatic makeup gain disabled. The limiter remains active in manual preamp mode as well, since adjacent bands can sum gain.
  4. **Bypass:** Turning the equalizer off bypasses the entire DSP chain.
  5. **Reset:** Resetting sets all 10 bands to `0 dB` and switches preamp back to automatic mode.

---

### Storage Integrity (iOS)

#### BR-13 — Imported Copy Deletion & Reconciliation
- **Category:** Action Enabler
- **Rule:** Deleting an imported audio copy on iOS removes its references from the library, custom playlists, favorites, listening history, and playback queue while preserving the relative order of all remaining items.
  - Any album left with zero tracks is also removed from favorites and listening history.
  - If the deleted track was the current track, the next available track in the queue is selected from the beginning (`0:00`) in a **paused** state; if no tracks remain, the queue becomes empty.
  - Database references are updated inside a single database transaction **after** deleting the file copy.
  - If the app terminates between file deletion and the database transaction, startup reconciliation detects missing imported files and completes the reference cleanup **before** restoring the playback queue.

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
