# Use Cases

The Listener is the primary actor for these use cases. The table maps each goal to its rules, quality requirements, and detailed acceptance scenarios in [user-stories.md](user-stories.md). Accessibility and language requirements apply to all user-facing flows through the [Definition of Done](definition-of-done.md).

---

## Use Case Catalog & Traceability Matrix

| ID | Use Case Name (User-Goal) | Goal Summary | Business Rules | Quality Attributes | User Stories |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **UC-01** | **Load Local Audio Library** | Discover/import compressed and lossless files decoded by the bundled engine, preserve identities, recover imports, and handle access loss. | `BR-05`, `BR-08`, `BR-14`, `BR-15`, `BR-16` | `NFR-05`, `NFR-06`, `NFR-09` | `US-01`, `US-02`, `US-03`, `US-04`, `US-05` |
| **UC-02** | **Control Track Playback** | Play, pause, skip, and seek across native audio formats; continue in background, restore paused sessions, and handle interruptions or unavailable files. | `BR-16`, `BR-17` | `NFR-01`, `NFR-02`, `NFR-05`, `NFR-06`, `NFR-07`, `NFR-09` | `US-09`, `US-12`, `US-13`, `US-14`, `US-15` |
| **UC-03** | **Create Custom Playlist** | Create a new named playlist validated against naming constraints. | `BR-02`, `BR-03` | `NFR-06` | `US-21` |
| **UC-04** | **Modify Custom Playlist** | Rename a playlist or add, remove, and reorder its occurrences within capacity limits. | `BR-02`, `BR-03`, `BR-04`, `BR-07`, `BR-17` | `NFR-06` | `US-21`, `US-22` |
| **UC-05** | **Delete Custom Playlist** | Remove a custom playlist without affecting underlying audio files. | `BR-07` | `NFR-06` | `US-21` |
| **UC-06** | **Browse Auto-Generated Playlists** | Explore dynamic playlists grouped by genre, artist, and album that update automatically with the library. | `BR-05`, `BR-08` | `NFR-03` | `US-23` |
| **UC-07** | **Add Track to Favorites** | Mark a track as a favorite for quick access. | — | `NFR-06` | `US-24` |
| **UC-08** | **Remove Track from Favorites** | Unmark a favorite track without deleting the underlying file. | `BR-07` | `NFR-06` | `US-24` |
| **UC-09** | **Toggle Album or Playlist Favorite Status** | Mark or unmark an entire album or custom playlist as a favorite without deleting underlying files. | `BR-07`, `BR-08` | `NFR-06` | `US-25` |
| **UC-10** | **View Recently Played History** | Inspect recently listened tracks and albums ordered from newest to oldest. | `BR-06`, `BR-08` | `NFR-06` | `US-26` |
| **UC-11** | **Browse and Search Library** | Browse and sort tracks, albums, artists, and genres; search without case or accent sensitivity. | `BR-08`, `BR-18` | `NFR-03`, `NFR-07`, `NFR-14` | `US-07`, `US-08` |
| **UC-12** | **Manage Playback Queue and Modes** | Inspect, reorder, add/remove occurrences, and control shuffle and repeat with defined boundaries. | `BR-17` | `NFR-06` | `US-10`, `US-11` |
| **UC-13** | **Tune Audio with Equalizer** | Adjust bands, presets, preamp, and limiter; tune frequency and Q; compare processing at the file's rate with bypass across native formats. | `BR-10`, `BR-12` | `NFR-05`, `NFR-07`, `NFR-11` | `US-16`, `US-17`, `US-18`, `US-19` |
| **UC-14** | **Manage Custom Equalizer Presets** | Save, rename, update, and delete presets while preserving built-in definitions and active adjustments. | `BR-02`, `BR-03`, `BR-09`, `BR-10`, `BR-12` | `NFR-06` | `US-20` |
| **UC-15** | **Delete Imported Tracks on iOS** | Delete app-owned copies with reference cleanup and crash recovery; preserve data on access failures. | `BR-13`, `BR-16` | `NFR-06` | `US-06` |
| **UC-16** | **Inspect Source Code and Licenses** | View copyright, GPLv3 terms, third-party licenses offline, and open the version's source repository link. | `BR-11` | `NFR-08`, `NFR-12` | `US-27` |
| **UC-17** | **Choose Interface Language** | Follow device language or persist an English/Spanish choice without interrupting playback. | `BR-05`, `BR-18` | `NFR-04`, `NFR-07`, `NFR-14` | `US-28` |
| **UC-18** | **Use the Player with Banners** | Display eligible foreground banners while keeping music and controls available. | `BR-19`, `BR-20` | `NFR-02`, `NFR-03`, `NFR-07`, `NFR-08`, `NFR-15` | `US-29` |
| **UC-19** | **Manage Advertising Privacy Choices** | Obtain current consent eligibility and expose required privacy options without gating playback. | `BR-19`, `BR-20` | `NFR-08`, `NFR-09`, `NFR-12`, `NFR-15` | `US-30` |
| **UC-20** | **Check for App Updates** | Query release metadata, inspect a newer build, and explicitly open its matching store listing. | `BR-19`, `BR-21` | `NFR-02`, `NFR-08`, `NFR-09`, `NFR-16` | `US-31` |
