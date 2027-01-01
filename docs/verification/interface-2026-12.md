# Interface verification records — December 2026

These historical records were moved from the
[interface integration document](../interface-integration.md). Test counts and
outcomes apply to the working trees described in each entry. They do not describe
the current revision.

## Correction verification record — December 26, 2026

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

## Responsive interface verification record — December 27, 2026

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

## Accessibility follow-up — December 27, 2026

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

## Empty-state visual refinement — December 27, 2026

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

## Rail distribution correction — December 27, 2026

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

## Content-space regressions — December 27, 2026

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

## Narrow compact EQ header — December 27, 2026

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
