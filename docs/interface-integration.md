# Interface integration

The standalone Flutter prototype interface has been moved into the MusicXFlow
application. Screens use Riverpod state and the existing `AudioEngine` contract;
the app-scoped engine remains owned by its provider. Closing a screen leaves the
playback session alive. Engine adoption and native playback guarantees remain
subject to `SPIKE-01` and the [testing strategy](testing-strategy.md).

## Screen inventory

| Surface | Integrated interactions | Remaining integration |
| :--- | :--- | :--- |
| Library and inline search | Recent card, accent-insensitive filtering, sort, list/grid, empty results, track actions; an empty library shows one add-music action | Paged loading for very large libraries |
| Album, artist, and genre details | Shared detail template, track lists, album favorites, playback entry point; album identity uses normalized title and album artist, falling back to track artist | Physical-device validation |
| Playlists and song selection | Create/rename/delete, search, add, remove/reorder duplicate occurrences, capacity rejection; stored in the local database | Paged loading for very large libraries |
| Favorites and recents | Song/album views and shared playback; independent histories retain 50 tracks and 20 albums using compound album identity; stored in the local database | Physical-device validation |
| Player and mini-player | Play/pause, one seek on drag release, previous/next with actual shuffled visit history, shuffle/repeat, gestures, reduced motion, favorites; bounded source-error recovery and temporary-volume access feedback | iOS and physical-device validation of background playback, headsets, and calls |
| Queue | Select, remove, drag, accessible move actions; stable occurrence identity; the queue, modes, and position return paused after a restart | Storage recovery before restoring |
| Equalizer and presets | Ten bands applied to the audio, response curve, frequency/Q/shelf tuning, master switch, locale-formatted gains and accessibility labels, automatic/manual preamp, built-in/custom presets, reset | Physical-device validation of sound and latency |
| Removable storage | Android volume snapshot and mount/eject/removal events; temporary unavailable state, pause, retained references, explicit retry | Physical SD validation |
| Import | Android: permission request, scan with progress and cancellation, result, rescan, denied and blocked access, access restored from the system settings. iOS: availability message | iOS file/folder import; codec probing with the bundled engine |
| Settings | Opened from the app bar of every main tab; saved language/theme, album continuation, navigation to import, EQ, updates and legal information | Update-check preferences |
| Updates | Availability message | Configured update feed and checks |
| About and legal text | Offline GPL, Flutter registry license browser, original native notices and Unicode data notice, libmpv attribution | Published release metadata/source link and binary distribution audit |

## Visual system

`lib/app/theme.dart` defines explicit monochrome light and dark color schemes
without surface tint. Screens read color roles from the theme. Red is reserved
for favorites and errors; placeholder artwork takes the color of a known genre and
is neutral otherwise (`lib/shared/genre_colors.dart`). Its shape is flat and
varies between albums. A track's own cover replaces the placeholder once it is
read, and a cover chosen by the Listener replaces both (`BR-22`).
Cards, secondary buttons, and search fields have a subtle outline in both themes.

- Buttons, chips, and search fields are full pills. Large artwork, cards, sheets,
  and dialogs use a 16 px radius; artwork below 96 px uses 12 px.
- Icons use the Material rounded family, with outlined/filled pairs for
  navigation state.
- Library category filters use `FilterChips`: one scrolling row without a
  checkmark. Favorites and Recent use equal-width `FilterSegments` that stack
  when enlarged labels do not fit. Label, selection, and tap action share one
  semantics node. Their header stays mounted and aligned across empty/populated
  content so activation preserves keyboard focus.
- `EmptyStatePage` centers a shared icon, heading, explanation and action in the
  available viewport. It scrolls on short screens or with enlarged text, and uses
  a horizontal arrangement when at least 440 px wide and under 400 px tall.
  Add music scans on Android and offers a working return action on platforms
  whose import is not implemented.
  Empty icons use a 76 px surface, 22 px corners, and a 32 px symbol. Landscape
  copy and actions share a leading edge, 24 px from the symbol. Descriptions use
  a 260 px portrait reading width (320 px in landscape), expanding with text
  scaling; intrinsic measurement honors that width so wrapped text can scroll.
  Empty-state actions have a 48 px minimum touch target, 14 px text, and flexible
  height. Library exposes its extra toolbar add action only when tracks exist.
- Empty playlists show one compact create action. Populated playlists share a
  count/create header and use a grid when at least two columns fit. A single
  column uses compact rows with visible names and counts instead of square
  placeholder artwork. Text height stays flexible; automatic album, artist and
  genre collections remain accessible.
- The equalizer groups bands and preamp in outlined cards. Gain tracks fill from
  zero and numerical values use tabular figures. Reset/save actions dock above
  the mini-player on tall screens at standard text sizes. Below 500 px of safe
  height or above 150% body text, they join the content scroll so the bands retain
  usable space. Compact mode depends on safe height, including 568×320, and
  reduces band padding while preserving 48 px controls. Wide layouts use two
  columns of bands when text fits. Compact mode moves the named active preset
  and disabled master switch into the toolbar only with at least 500 px of safe
  width. Narrow windows keep these controls in the content scroll, preserving
  title space; full preset names remain available in tooltips.
- Song selection docks its confirmation, labeled with the selected count, above
  the mini-player. Select all applies to the current search results and keeps
  songs chosen in other searches. The mini-player hides below 500 px of safe
  height or above 150% body text, leaving that space to the list.
- Settings groups have inset dividers and consistent navigation chevrons. A
  contained notice above the main tabs appears only while saved data cannot be
  read or changes cannot be stored.
- The mini-player sits on the same bordered dock on main and secondary screens.
- The player shows artwork beside the controls in landscape and above them in
  portrait. Artwork takes the height the controls leave, down to 120 px; longer
  titles, larger text, or shorter screens scroll. The seek bar and transport row
  span the same margins as the artwork's column.
- Main navigation has four labeled destinations: Library, Playlists, Favorites,
  and Recent. The selected one differs by weight and contrast, and by a filled
  icon where one exists. At 600 px wide, or in landscape below 480 px tall,
  navigation moves to a rail spanning the available height, beside the app bar
  and mini-player. Every rail destination has a visible label and meets the
  48 dp Android target minimum. Both navigation forms omit a selection capsule;
  icon treatment, text weight, contrast, and semantics identify selection.
  Destinations divide the safe rail height evenly when they fit, with expanded
  tap areas. Larger text and shorter viewports retain minimum padding and scroll
  instead. Library's empty-state glyph uses the original stacked music symbol.
  Selection and filter state survive rotation. Flutter caps
  bottom-navigation labels at 130% text scaling; tooltips expose full labels.
- The current song has a bold title and an icon over its artwork, so its state
  does not depend on color.

Shared name sheets retain keyboard drafts and validate names in both locales.
The same Dart-only name policy also validates controller mutations: names are
stored trimmed in NFC, compared using Unicode 17.0 full case folding followed by
NFC, and limited to 25 grapheme clusters. Canonically equivalent spellings are
duplicates; accents remain significant for uniqueness. The database
enforces the same uniqueness for playlists and presets. Library and
song-selection search use a separate accent-insensitive key over title, artist
and album only.
Destructive actions require confirmation. The app starts with an empty library;
sample metadata and fake audio engines exist only under `test/`. Prototype demo
scenarios, simulated imports, playback timers, and simulated update checks are
excluded from the application. Collections, the queue,
equalizer state, and preferences are stored in the local database.

Resuming the current paused track sends a play command without reopening the
source. This preserves its position, queue modes, occurrence identity, and
accumulated listening time. Explicit recovery after an audio failure reopens the
source at its previous position only when the last accepted engine source
matches the selected track. A failed switch to a different source retries from
zero and cannot inherit the previous song's position.

Android storage monitoring is independent of library discovery. The native event
channel reports removable-volume identity, readable state, and a file root when
available. The Dart availability model matches file paths, volume-specific
MediaStore URIs, or an explicit `Track.storageVolumeId`. Discovery sets that ID
because legacy aggregate `content://media/external/...` URIs do not identify
an individual SD card themselves. A monitoring failure does not invent
a volume removal or delete references. A newly unavailable active volume pauses
its session; reinsertion restores availability but leaves the error and transport
paused until explicit retry. A queued song whose volume was already unavailable
is skipped without opening it, so mixed phone/SD queues can continue. Repeated
removal events do not interrupt that traversal. After active removal, manual
Next remains available to select a phone track in the paused state.

`HomeScreen` checks audio access whenever the app becomes visible. Without it,
every device track is unavailable, the saved library stays visible under a
notice, and nothing is removed. A scan waiting for access continues by itself
once the Listener grants it in the system settings.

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
viewports. Empty-state regression tests additionally cover widths from 280 to
1440 px, 200% text scaling in portrait and landscape, both locales, both themes,
rotation, real create/return/navigation actions, and fixed equalizer actions with
active playback. Host tests do not establish device validation.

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

### Responsive interface verification record — December 27, 2026

Validated on Linux with Flutter 3.50.4 (`fd84ba6db8`) and Dart 3.14.4, in the
uncommitted working tree based on `3b10549`.

- Locked dependency resolution and localization generation passed.
- Formatting, fatal analysis checks, and `git diff --check` passed.
- `flutter test --coverage test/unit`: 198 tests passed.
- `dart run tool/check_coverage.dart`: 96.24% (870/904 executable lines).
- `flutter test test/widget`: 150 tests passed, including 45 new responsive
  regressions for collection actions, rotation, compact equalizer access, and
  fixed actions during playback. Empty-state cases exercise both themes and
  locales at 280–1440 px widths with text scaling up to 200%.
- Local rendered previews were inspected for Add music, empty Playlists/Recent,
  Settings, and portrait/landscape Equalizer. These are host-rendered layouts,
  not Android/iOS device screenshots.

No native builds or physical-device checks were performed for this layout
change. Native scanning, file import, applied equalizer DSP, and the previously
listed platform validation remain pending.

### Accessibility follow-up — December 27, 2026

The initial layout checks above did not verify selection on actionable semantics
nodes, filter focus across empty/populated transitions, unbroken enlarged labels,
or the rail's Android tap targets. Passing those checks did not establish these
accessibility behaviors.

- Filter selection, label, and tap action now share a merged semantics node.
- Favorites/Recent retain one scroll view and header across content changes.
  Tests activate filters with Enter and verify the same focus node and position.
- Filter labels stack when they cannot fit side by side at system text sizes.
- Rail destinations show their names and pass `androidTapTargetGuideline` at
  phone-landscape and tablet sizes in English and Spanish.
- Compact Equalizer displays the active preset and exposes its full name in a
  localized tooltip. Spanish terminology consistently uses lists and adjustments.
- Unused localization keys and duplicate Spanish resource metadata were removed.
  Spanish ARB metadata was valid; removing it is a consistency cleanup.
- Name-sheet tests scroll to the create action before opening the sheet on
  compact screens. Their keyboard, validation, draft retention, and save checks
  remain intact; NFR-04 permits scrolling content.

On the same Flutter 3.50.4 / Dart 3.14.4 Linux toolchain, locked resolution,
localization generation, formatting, fatal analysis, and `git diff --check`
passed. All 198 unit tests and 164 widget tests passed; business-logic coverage
remained 96.24% (870/904). The widget count includes 14 new accessibility
regressions. Physical TalkBack/VoiceOver walkthroughs remain pending.

### Empty-state visual refinement — December 27, 2026

Empty states now use a smaller flat icon surface and simpler Material symbols
for Library and Playlists. Landscape headings, descriptions, and actions align
at the leading edge; portrait descriptions use a shorter reading width that
expands with system text scaling. `ConstraintsTransformBox` applies that width
to intrinsic measurement too, so the scroll extent includes wrapped text.
Buttons use less vertical padding while retaining a 48 dp minimum and flexible
height. The empty Library keeps its add action in the central block; populated
libraries retain the toolbar shortcut. The rail omits its selection capsule and
retains visible labels, contrast, icon treatment, and selected semantics.

Locked dependency resolution, localization generation, formatting, fatal
analysis, and `git diff --check` passed with Flutter 3.50.4 / Dart 3.14.4 on Linux.
All 198 unit tests and 166 widget tests passed; business-logic coverage remains
96.24% (870/904). Additional layout checks verify shared leading alignment and
working create actions in both locales; existing cases exercise enlarged text,
focus preservation, and Android tap-target guidelines. Host-rendered portrait
and landscape previews were inspected. Physical TalkBack/VoiceOver validation
remains pending.

### Rail distribution correction — December 27, 2026

The empty Library again uses its original stacked music glyph. Rail destinations
now divide the available safe height using measured label height and the labeled
M3 spacing from the pinned `material_ui` 1.14.0 implementation. Additional space
increases the real tap area of each destination. Minimum padding and scrolling
remain when the destinations cannot fit, including 200% text on short screens.

Eight new widget cases cover even distribution across the rail, taps in the
expanded areas, and scrolling to every destination with enlarged labels in both
locales. The distribution checks reproduced the previous top-grouped layout
before the fix. A host-rendered landscape preview was inspected.

Locked resolution, localization generation, formatting, fatal analysis, and
`git diff --check` passed with Flutter 3.50.4 / Dart 3.14.4 on Linux. All 198 unit
and 174 widget tests passed; business-logic coverage remains 96.24% (870/904).
Physical TalkBack/VoiceOver validation remains pending.

### Content-space regressions — December 27, 2026

The fixed equalizer actions reduced the active-playback content viewport to
54 dp at 568×320 with standard text, and effectively zero at 200% text. Earlier
widget counts were correct, but their active-playback claim was too broad: some
EQ fixtures had no library tracks, so the session could not resolve a visible
current track and the mini-player rendered empty.

- `mountAdaptiveInterface` now lives in `test/support/interface_harness.dart` and
  accepts explicit tracks. Playback tests require both playing state and a
  mini-player at least 48 dp high before checking layouts.
- Short safe viewports and enlarged text put reset/save in the content scroll.
  Compact mode also covers 568×320 and keeps the named preset in the toolbar.
  Band padding shrinks while controls keep their 48 dp targets. Host-rendered
  568×320 viewports now measure 126 dp normally and 94 dp at 200% text.
- Eighteen new cases require at least 80 dp of content space, then scroll to
  each complete band row, drag every slider, reset, and open save while playback
  remains active. The row includes its frequency, gain, and slider.
- Twelve new playlist cases cover single-column rows and full name visibility
  on small/enlarged layouts. The populated header shares the count and a compact
  create action, whose rendered foreground/background contrast is checked.
- All-route checks now include 568×320 at 100%, 150%, and 200% text in both
  locales. Shared mounting helpers are no longer imported from test files.
- Spanish distinguishes Settings from sound preajustes, and scanning from
  opening the library. The unused `bandGain` resource and redundant library
  empty-state branches were removed.

With Flutter 3.50.4 / Dart 3.14.4 on Linux, locked resolution, localization
regeneration, formatting, fatal analysis, and `git diff --check` passed. All 198
unit tests and 210 widget tests passed; business-logic coverage remains 96.24%
(870/904). Rendered short-landscape EQ and compact playlist previews were
inspected. Playback uses a fake engine in host tests; physical-device audio and
TalkBack/VoiceOver walkthroughs remain pending.

### Narrow compact EQ header — December 27, 2026

Compact height no longer implies room for toolbar controls. Preset access and
the disabled master switch use the toolbar only at 500 dp or more of safe width;
narrower views keep both in the content scroll. Compact band spacing and the
scrolling reset/save policy remain height/text dependent. Toolbar preset width
also respects horizontal safe insets.

Ten new Android-target widget cases reproduce the prior title truncation and
check full rendered titles in English and Spanish at 360×400, 320×480, the
499/500 dp boundary, and lateral cutouts. They use the pinned SDK's Roboto fonts
for actual ellipsis detection, and verify preset access, gain changes, and save
with an active mini-player. These are host checks, not device walkthroughs.

Locked resolution, localization generation, formatting, fatal analysis, and
`git diff --check` passed with Flutter 3.50.4 / Dart 3.14.4 on Linux. All 198 unit
and 220 widget tests passed; business-logic coverage remains 96.24% (870/904).
Physical TalkBack/VoiceOver validation remains pending.
