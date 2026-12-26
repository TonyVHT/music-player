# Interface integration

The standalone Flutter prototype interface has been moved into the MusicXFlow
application. Screens use Riverpod state and the existing `AudioEngine` contract;
the app-scoped engine remains owned by its provider. Closing a screen leaves the
playback session alive. Engine adoption and native playback guarantees remain
subject to `SPIKE-01` and the [testing strategy](testing-strategy.md).

## Screen inventory

| Surface | Integrated interactions | Remaining integration |
| :--- | :--- | :--- |
| Library and inline search | Recent card, accent-insensitive filtering, sort, list/grid, empty results, track actions; an empty library shows only add-music actions | Native discovery, permissions, metadata, artwork |
| Album, artist, and genre details | Shared detail template, track lists, album favorites, playback entry point; album identity uses normalized title and album artist, falling back to track artist | Persistent library records |
| Playlists and song selection | Create/rename/delete, search, add, remove/reorder duplicate occurrences, capacity rejection | Persistent collections |
| Favorites and recents | Song/album views and shared playback; independent histories retain 50 tracks and 20 albums using compound album identity | Persistent history/favorites |
| Player and mini-player | Play/pause, one seek on drag release, previous/next with actual shuffled visit history, shuffle/repeat, gestures, reduced motion, favorites; bounded source-error recovery and temporary-volume access feedback | Native background/media-session integration and device validation |
| Queue | Select, remove, drag, accessible move actions; stable occurrence identity | Session restoration |
| Equalizer and presets | Ten-band draft editing, locale-formatted gains and accessibility labels, automatic/manual preamp, built-in/custom presets, reset | Applying DSP to audio; master switch remains disabled |
| Removable storage | Android volume snapshot and mount/eject/removal events; temporary unavailable state, pause, retained references, explicit retry | Physical SD validation and discovery-provided volume identity |
| Import | Platform-specific entry point and availability message | Android scanning and iOS file/folder import |
| Settings | Opened from the app bar of every main tab; session language/theme, album continuation, navigation to import, EQ, updates and legal information | Persistent preferences |
| Updates | Availability message | Configured update feed and checks |
| About and legal text | Offline GPL, Flutter registry license browser, original native notices and Unicode data notice, libmpv attribution | Published release metadata/source link and binary distribution audit |

## Visual system

`lib/app/theme.dart` defines explicit monochrome light and dark color schemes
without surface tint. Screens read color roles from the theme. Red is reserved
for favorites and errors; placeholder artwork is neutral.
Cards and search fields have a subtle outline in the light theme only.

- Buttons, chips, and search fields are full pills. Large artwork, cards, sheets,
  and dialogs use a 16 px radius; artwork below 96 px uses 12 px.
- Icons use the Material rounded family, with outlined/filled pairs for
  navigation state.
- Exclusive filters use `FilterChips`: one scrolling row without a checkmark.
- The mini-player sits on the same bordered dock on main and secondary screens.
- The player shows artwork beside the controls in landscape and above them in
  portrait. Artwork takes the height the controls leave, down to 120 px; longer
  titles, larger text, or shorter screens scroll. The seek bar and transport row
  span the same margins as the artwork's column.
- Main navigation has four labeled destinations: Library, Playlists, Favorites,
  and Recent. The selected one differs by weight and contrast, and by a filled
  icon where one exists. Flutter caps these labels at 130% text scaling; long
  press shows the enlarged label.
- The current song has a bold title and an icon over its artwork, so its state
  does not depend on color.

Shared name sheets retain keyboard drafts and validate names in both locales.
The same Dart-only name policy also validates controller mutations: names are
stored trimmed in NFC, compared using Unicode 17.0 full case folding followed by
NFC, and limited to 25 grapheme clusters. Canonically equivalent spellings are
duplicates; accents remain significant for uniqueness. Database uniqueness
constraints still belong to the pending persistence integration. Library and
song-selection search use a separate accent-insensitive key over title, artist
and album only.
Destructive actions require confirmation. The app starts with an empty library;
sample metadata and fake audio engines exist only under `test/`. Prototype demo
scenarios, simulated imports, playback timers, and simulated update checks are
excluded from the application. Collection changes and preferences currently live
only for the session.

Resuming the current paused track sends a play command without reopening the
source. This preserves its position, queue modes, occurrence identity, and
accumulated listening time. Explicit recovery after an audio failure reopens the
source at its previous position only when the last accepted engine source
matches the selected track. A failed switch to a different source retries from
zero and cannot inherit the previous song's position.

Android storage monitoring is independent of library discovery. The native event
channel reports removable-volume identity, readable state, and a file root when
available. The Dart availability model matches file paths, volume-specific
MediaStore URIs, or an explicit `Track.storageVolumeId`. Future discovery must
set that ID for legacy aggregate `content://media/external/...` URIs, which do not
identify an individual SD card themselves. A monitoring failure does not invent
a volume removal or delete references. A newly unavailable active volume pauses
its session; reinsertion restores availability but leaves the error and transport
paused until explicit retry. A queued song whose volume was already unavailable
is skipped without opening it, so mixed phone/SD queues can continue. Repeated
removal events do not interrupt that traversal. After active removal, manual
Next remains available to select a phone track in the paused state. Native
discovery and permission reconciliation remain pending.

## Corrected integration defects

- Built-in gains are checked against independent values from architecture.md;
  Treble Boost is `[0, 0, 0, 0, 0, 1, 2, 4, 5, 6]`.
- Missing, unsupported and corrupt sources pause previous audio and traverse
  queue occurrences without retrying a failed occurrence in the same recovery
  traversal, including with repeat enabled. If none can play, the session stops
  with a retained error. Output/device failures stop and require explicit retry.
- A selected occurrence owns its asynchronous opening and completion events.
  Completion while another occurrence is opening cannot skip that selection;
  updates from an old source cannot clear a new occurrence's error.
- Progress dragging previews locally and commits one seek on release. Discrete
  keyboard/accessibility adjustments remain available; changing occurrence
  cancels a drag draft.
- Same-title albums from different artists stay separate in library, detail,
  favorites, playback resume and history. An explicit album artist groups
  compilation tracks. Missing identity components use null sentinels rather
  than translated display labels.
- Album history has its own retention order, so fifty distinct tracks from one
  album do not erase previously heard albums.
- Recent songs and albums render in explicit separate branches. Missing album
  records are omitted and the empty state uses the visible album list; song rows
  never appear as an album fallback. Both populated/empty tabs and switching
  back to songs are covered in English and Spanish.
- Removing the active failed occurrence clears its session error; emptying the
  queue also resets recovery bookkeeping. Play and Resume open the new
  occurrence even when its URI matches a previous failed source. Removing an
  unrelated occurrence preserves the active error.
- Retry checks the current transport failure again after restoring position,
  before requesting playback. Both thrown seek failures and failures emitted
  while seek is pending remain visible and stop playback.
- Retry restores position only when the last accepted engine source is the
  selected track's source. An unavailable or corrupt selection that never
  opened starts at zero, rather than seeking to the preceding song's position.
- Album continuation applies after source-error recovery exhausts eligible queue
  occurrences as well as after natural completion. Repeat/queue candidates take
  priority; enabled continuation freezes library candidates at the first source
  failure and appends previously unqueued candidates without retrying failed
  occurrences. Exhaustion stops with a retained error. Disabled continuation,
  paused selection and output/device errors do not extend the queue.
- Only one automatic library candidate is provisional at a time. Failure before
  playback progress or completion removes it and restores the preceding
  selection and visit history. A 2,000-track all-unreadable snapshot leaves the
  original queue intact with a peak of one extra candidate. A confirmed active
  SD-volume loss stops probing immediately and preserves library references.
- Previous resets the first opened, error-free occurrence to `0:00`, including
  during its first three seconds, without reopening it or changing paused/playing
  state. The button is disabled during opening or a blocking output error;
  adjacent-track swipe boundaries remain unchanged.
- With shuffle active, Previous and its preview follow successfully opened
  occurrence visits, including explicit queue jumps. Queue reordering does not
  change that order; duplicate occurrences remain distinct and removed visits
  are pruned. This is independent of qualified listening history. With shuffle
  disabled, Previous continues to follow queue order after explicit jumps.
- Equalizer gains, preamp values, tooltips, and semantic announcements use the
  selected locale's number format (`0.0 dB` in English and `0,0 dB` in Spanish).
  ARB descriptions provide translation context instead of repeating keys.
- Library category and sort choices use enums; album grouping has one shared
  implementation. Unreachable presentation branches were removed and import
  ordering is enforced by the analyzer.
- About opens the standard license browser, rather than displaying this
  repository's inventory-status note. See [third-party notices](../THIRD_PARTY_LICENSES.md)
  for data provenance and the remaining binary audit.

## Verification

Verification uses Flutter 3.50.4 and Dart 3.14.4 on Linux. Run:

```sh
flutter pub get --enforce-lockfile
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage test/unit
dart run tool/check_coverage.dart
flutter test test/widget
```

The unit suite covers queue transitions, retry, stale opens, history, playlist
capacity and duplicate occurrences, preset lifecycle, and the engine adapter's
completion-event mapping. The existing coverage gate includes the transferred
controllers and handwritten models. Its declaration-only preset-table exception
is documented in the [testing strategy](testing-strategy.md#coverage-gate).

Widget tests cover the search → player → queue → preset → playlist → favorites
flow in English and Spanish; recent-song resume; library list/grid actions;
player gestures; queue/playlist drag and accessible reordering; album continuation;
keyboard reachability; and navigation without losing the playback session.
Adaptive checks cover all integrated routes at small/large portrait and landscape
viewports, including 200% text scaling on the smallest portrait configuration.

### Correction verification record — December 26, 2026

Validated on Linux with Flutter 3.50.4 (`fd84ba6db8`) and Dart 3.14.4, in the
uncommitted working tree based on `f0f515d`. This record does not describe a
published release or a new committed revision.

- Locked dependency resolution and localization generation passed.
- Formatting, fatal analysis checks, and `git diff --check` passed.
- `flutter test --coverage test/unit`: 198 tests passed, including mixed queues
  with already unavailable SD tracks, repeated removal events, retry position
  ownership, and ordered Previous after explicit jumps.
- `dart run tool/check_coverage.dart`: 96.24% (870/904 executable lines).
- `flutter test test/widget`: 82 tests passed, including both locales, shuffled
  Previous controls, SD loss/reinsertion with explicit retry, and manual Next to
  phone storage after active SD removal.
- `flutter build apk --debug`: passed. The APK's original native and Unicode
  notice assets matched the source files byte-for-byte; its generated NOTICES
  inventory included Flutter and the resolved direct runtime packages.
- Unicode and native-notice generators reproduced their working-tree
  outputs without changes. Python tooling syntax checks passed.

Host tests with the iOS target selected verify Flutter layouts only. Android/iOS
device behavior, audible playback, permissions, release builds, native DSP, and
background controls require separate evidence and remain pending. The Android
removable-storage observer compiled in the debug APK; physical SD removal,
reinsertion, and broadcast delivery have not been validated on a device.
