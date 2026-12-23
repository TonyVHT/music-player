# Use Cases

This catalog defines MusicFlow's use cases following **Alistair Cockburn** (*Writing Effective Use Cases*) and **Craig Larman** (*Applying UML and Patterns*):

- **Level:** User-Goal (Sea Level) — each use case represents a complete, valuable goal achieved by the primary actor in one sitting.
- **Naming Convention:** Active verb phrase (`<Verb> <Object>`) expressing the actor's intent, independent of UI widgets or implementation details.
- **Primary Actor:** **Listener** (for all use cases).

---

## Use Case Catalog & Traceability Matrix

| ID | Use Case Name (User-Goal) | Goal Summary | Business Rules | Quality Attributes | User Stories |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **UC-01** | **Load Local Audio Library** | Discover local MP3 files on Android or import copies from Files on iOS and extract metadata. | `BR-05`, `BR-08` | `NFR-05`, `NFR-06`, `NFR-09` | `US-01`, `US-02`, `US-03`, `US-04`, `US-05` |
| **UC-02** | **Control Track Playback** | Play, pause, skip, scrub, continue in background, resume last session, and handle system interruptions or missing files. | — | `NFR-01`, `NFR-02`, `NFR-06`, `NFR-07`, `NFR-09` | `US-09`, `US-12`, `US-13`, `US-14`, `US-15` |
| **UC-03** | **Create Custom Playlist** | Create a new named playlist validated against naming constraints. | `BR-02`, `BR-03` | `NFR-06` | `US-21` |
| **UC-04** | **Modify Custom Playlist** | Rename a playlist or add, remove, and reorder its tracks within capacity limits. | `BR-02`, `BR-03`, `BR-04`, `BR-07` | `NFR-06` | `US-21`, `US-22` |
| **UC-05** | **Delete Custom Playlist** | Remove a custom playlist without affecting underlying audio files. | `BR-07` | `NFR-06` | `US-21` |
| **UC-06** | **Browse Auto-Generated Playlists** | Explore dynamic playlists grouped by genre, artist, and album that update automatically with the library. | `BR-05`, `BR-08` | `NFR-03` | `US-23` |
| **UC-07** | **Add Track to Favorites** | Mark a track as a favorite for quick access. | — | `NFR-06` | `US-24` |
| **UC-08** | **Remove Track from Favorites** | Unmark a favorite track without deleting the underlying file. | `BR-07` | `NFR-06` | `US-24` |
| **UC-09** | **Toggle Album Favorite Status** | Mark or unmark an entire album as a favorite without deleting underlying files. | `BR-07`, `BR-08` | `NFR-06` | `US-25` |
| **UC-10** | **View Recently Played History** | Inspect recently listened tracks and albums ordered from newest to oldest. | `BR-06`, `BR-08` | `NFR-06` | `US-26` |
| **UC-11** | **Browse and Search Library** | Navigate tracks, albums, artists, and genres with sorting, and search in real time ignoring case and accents. | `BR-08` | `NFR-03`, `NFR-07` | `US-07`, `US-08` |
| **UC-12** | **Manage Playback Queue and Modes** | Inspect, reorder, add to, and remove from the active queue, and toggle shuffle and repeat modes. | — | `NFR-06` | `US-10`, `US-11` |
| **UC-13** | **Tune Audio with Equalizer** | Adjust 10 frequency bands, apply built-in presets, toggle bypass, reset to flat, and control preamp/limiter in real time. | `BR-10`, `BR-12` | `NFR-07`, `NFR-11` | `US-16`, `US-17`, `US-18`, `US-19` |
| **UC-14** | **Manage Custom Equalizer Presets** | Save, rename, modify, and delete custom equalizer presets while keeping built-in presets immutable. | `BR-02`, `BR-03`, `BR-09` | `NFR-06` | `US-20` |
| **UC-15** | **Delete Imported Tracks on iOS** | Delete app-owned audio copies on iOS to free space with atomic reference cleanup and crash reconciliation. | `BR-13` | `NFR-06` | `US-06` |
| **UC-16** | **Inspect Source Code and Licenses** | View copyright, GPLv3 terms, third-party licenses offline, and open the version's source repository link. | `BR-11` | `NFR-08`, `NFR-12` | `US-27` |
