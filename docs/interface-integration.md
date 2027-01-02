# Interface integration

The standalone Flutter prototype interface has been moved into the MusicXFlow
application. Screens use Riverpod state and the existing `AudioEngine` contract;
the app-scoped engine remains owned by its provider. Closing a screen leaves the
playback session alive. Engine adoption and native playback guarantees remain
subject to `SPIKE-01` and the [testing strategy](testing-strategy.md).

## Screen inventory

| Surface | Integrated interactions | Remaining integration |
| :--- | :--- | :--- |
| Library and inline search | Accent-insensitive filtering, sort, list/grid, empty results, track actions; an empty library shows one add-music action | Paged loading for very large libraries |
| Album, artist, and genre details | Shared detail template, track lists, album favorites, playback entry point; album identity uses normalized title and album artist, falling back to track artist | Physical-device validation |
| Playlists and song selection | Create/rename/delete, search, add, remove/reorder duplicate occurrences, capacity rejection; stored in the local database | Paged loading for very large libraries |
| Favorites and recents | Songs, and favorite playlists with albums, or recent albums; shared playback; independent histories retain 50 tracks and 20 albums using compound album identity; stored in the local database | Physical-device validation |
| Player and mini-player | Play/pause, one seek on drag release, previous/next with actual shuffled visit history, shuffle/repeat, gestures, reduced motion, favorites; bounded source-error recovery and temporary-volume access feedback | iOS and physical-device validation of background playback, headsets, and calls |
| Queue | Select, remove, drag, accessible move actions; stable occurrence identity; the queue, modes, and position return paused after a restart | Storage recovery before restoring |
| Equalizer and presets | Ten bands applied to the audio, response curve, frequency/Q/shelf tuning, master switch, locale-formatted gains and accessibility labels, automatic/manual preamp, built-in/custom presets, reset | Physical-device validation of sound and latency |
| Removable storage | Android volume snapshot and mount/eject/removal events; temporary unavailable state, pause, retained references, explicit retry | Physical SD validation |
| Import | Android: permission request, scan with progress and cancellation, codec probing with the bundled engine, result with unsupported files, rescan, denied and blocked access, access restored from the system settings. iOS: availability message | iOS file/folder import |
| Settings | Opened from the app bar of every main tab; saved language/theme, album continuation, navigation to import, EQ and legal information | Update-check preferences |
| Updates | Not shown yet | Update feed, checks, and their settings entry |
| About and legal text | Offline GPL, Flutter registry license browser, original native notices and Unicode data notice, libmpv attribution | Link to the source of the installed version, required for a release (`BR-11`), and binary distribution audit |

## Visual system

`lib/app/theme.dart` defines explicit monochrome light and dark color schemes
without surface tint. Screens read color roles from the theme. Red is reserved
for favorites and errors; placeholder artwork takes the color of a known genre and
is neutral otherwise (`lib/shared/genre_colors.dart`). Genre colors share two
tones of equal perceived lightness, so none stands out. The shape is flat and
varies between albums. A track's own cover replaces the placeholder once it is
read, and a cover chosen by the Listener replaces both (`BR-22`).
Cards, secondary buttons, and search fields have a subtle outline in both themes.

- Buttons, chips, and search fields are full pills. Large artwork, cards, sheets,
  and dialogs use a 16 px radius; artwork below 96 px uses 12 px.
- Icons use the Material rounded family, with outlined/filled pairs for
  navigation state.
- Library category filters use `FilterChips`: one scrolling row without a
  checkmark. Favorites and Recent use equal-width `FilterSegments` that stack,
  and then wrap, when enlarged labels do not fit. Label, selection, and tap action share one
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
  count and use a grid when at least two columns fit. A single
  column uses compact rows with visible names and counts instead of square
  placeholder artwork. Text height stays flexible; automatic album, artist and
  genre collections remain accessible.
- The points of the equalizer curve can be dragged, and show their frequency and
  gain meanwhile. A drag that starts away from them scrolls the page, and a tap
  opens the tuning of the closest band. Sliders offer the same changes to screen
  readers and keyboards.
- Band tuning resets one band or the whole equalizer. Resetting everything, there
  or on the equalizer screen, turns that button into Undo until the next change.
- On Android, the menu of a song can share its file through the system's share
  sheet.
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
  Shuffle and repeat show a dot while active. The equalizer and the queue have
  buttons of less weight than the transport.
- The library opens as a grid until the Listener chooses the list. The grid
  applies to songs, albums, artists, and genres. Its tiles show the cover
  without text over it, one line of title, and one of details, so every row has
  the same height. The current song and those whose file is unavailable are
  marked in the grid as in the list. Artists are round and show a silhouette without a cover.
- What is shown can be changed where it is shown: the cover of an album or a
  playlist opens the cover options, and the name of a playlist its rename sheet.
  Holding an album, a playlist, or a saved equalizer preset in a list opens its
  actions, as it does with songs. Each action also has a visible button on the
  page of the item or in its row.
- Group and playlist screens show their name in the app bar only after its
  heading scrolls away.
- A cover without an image, genre color, or chosen design is a black record with
  a gray label on the theme's surface color. System controls use a dark label,
  because Android writes in white over the cover.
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

## Playback and data behavior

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
  state. The button is disabled during a blocking output error, and while the
  first occurrence opens; adjacent-track swipe boundaries remain unchanged.
- A button or a swipe changes the song at once, and the slide follows: the next
  song enters from the right, and a swipe to the left selects it. Only the
  artwork and the texts of the song move. Songs skipped before the engine gets to
  them are not opened. Play/Pause shows what was requested while a song opens.
- With shuffle active, Previous and its preview follow successfully opened
  occurrence visits, including explicit queue jumps. Queue reordering does not
  change that order; duplicate occurrences remain distinct and removed visits
  are pruned. This is independent of qualified listening history. With shuffle
  disabled, Previous continues to follow queue order after explicit jumps.
- Equalizer gains, preamp values, tooltips, and semantic announcements use the
  selected locale's number format (`0.0 dB` in English and `0,0 dB` in Spanish).
  ARB descriptions provide translation context instead of repeating keys.
- About opens the standard license browser, rather than displaying this
  repository's inventory-status note. See [third-party notices](../THIRD_PARTY_LICENSES.md)
  for data provenance and the remaining binary audit.

## Verification

Run the [automated checks](testing-strategy.md#checks-by-stage) before merging.
CI runs formatting, analysis, unit tests, business-logic coverage, and widget tests.

Unit tests cover playback recovery, queue and history policies, persistence,
equalizer state, and the engine adapter. Host audio tests compare the bundled
engine output with the equalizer response and limiter settings. Widget tests
cover navigation, playback controls, collections, and equalizer interactions in
English and Spanish, including small viewports and enlarged text.

Device checks for permissions, SD removal, background playback, audible output,
latency, and TalkBack/VoiceOver remain pending. See the
[device matrix](testing-strategy.md) for acceptance requirements.

The [December 2026 verification records](verification/interface-2026-12.md)
retain the earlier commands, outcomes, and limitations.
