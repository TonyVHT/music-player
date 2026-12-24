# Advertising and Update Checks

MusicXFlow plays local music without a connection. Network access is used for banner advertising, its consent flow, and a JSON release check. Library browsing, playback, the equalizer, playlists, favorites, and history remain usable when those services are unavailable.

The release includes banners only. The update feed URL is pending. Google Play remains the initial Android distribution channel; this specification does not add APK installation, purchases, subscriptions, or review prompts.

## State and startup

Use a root `ProviderScope` and Riverpod providers for dependencies and observable state. Theme/locale preferences, the audio coordinator, consent/banner state, and update state have separate providers. Widgets render state and dispatch actions; SDK and HTTP calls belong behind injected service interfaces. Domain models do not import Riverpod, the advertising SDK, or the HTTP client.

Render the first usable screen without waiting for ads, consent network calls, or update checks. Schedule those operations after the first frame. Consent forms can appear in the foreground when required, but initialization failures never prevent local playback. Dispose banners with their owning screen and keep the audio session app-scoped. Serialize SDK initialization and consent changes; a late callback cannot load an ad after eligibility was revoked.

## Banner advertising

- Use banner placements in foreground screens with reserved space, clear separation from playback controls, and accessible layout in English and Spanish. Never cover the mini-player, navigation, sliders, dialogs, or safe areas. Keep controls reachable at 200% text scaling.
- Do not use interstitial, app-open, rewarded, audio, or video-ad placements. Do not load or refresh banners from the background playback service, lock screen, or notifications. Banner activity must not pause, duck, replace, or otherwise interrupt local audio; validate actual creative behavior and SDK configuration on devices before release.
- Use Google Mobile Ads through a service boundary as the proposed provider, subject to the dependency/license review below. Pin the selected plugin and record the bundled native SDK versions during implementation; no SDK version is approved by this requirements change.
- Use test ad units and registered test devices during development and automated checks. Configure production units per platform for release; do not request live ads during tests. Mediation and extra ad-network SDKs are outside the initial scope.
- Empty inventory, offline operation, timeouts, blocked requests, and SDK errors produce an unavailable banner state, without a blocking dialog. Remove the empty slot without covering controls. The app adds no immediate retry loop; rely on the SDK's approved refresh behavior for visible placements.

### Consent and privacy choices

Follow the provider's current [Flutter UMP guidance](https://developers.google.com/admob/flutter/privacy). Update consent information once on each foreground app launch, load/show a form when required, and check the SDK's `canRequestAds()` before requesting ads. Do not infer eligibility from a cached application boolean or from a preselected consent response. Guard callbacks so SDK initialization and banner requests are not duplicated.

Provide a privacy-options entry in Settings when required by the SDK. Re-evaluate eligibility after choices change and dispose/suppress banners that are no longer allowed. A denied choice does not automatically mean all ad modes are forbidden: request only the mode and data use the SDK explicitly permits. If eligibility cannot be established, show no banner; keep local music available. Serialize consent UI with other foreground notices.

On iOS, request tracking authorization only if the chosen implementation actually uses tracking that requires it; support denial. On Android, review any advertising-ID permissions and disable/remove those not needed by the approved configuration. Record the SDK's collection and sharing behavior in store disclosures and the privacy policy. Never promise that the whole app sends no data when an advertising SDK is active.

Do not send audio, tags, artwork, library contents, file paths, playlists, favorites, history, or listening activity to the ad service, consent service, or update endpoint. Do not derive ad targeting from the local music library. Separate application analytics/crash-upload SDKs are outside the initial scope.

## JSON update check

Implement an injected `UpdateRepository` with a replaceable HTTP client and clock. It fetches release metadata; it does not download or execute code. Platform and distribution channel are build configuration, not remote feature flags.

### Scheduling and failure behavior

- Store the HTTPS feed URL in public build configuration. It is currently **pending**. An absent URL yields `notConfigured` and no request; never ship a fabricated production URL. Configure and validate it before closing the update story or advertising the feature as operational.
- Default automatic checks to enabled, with a Settings switch and a manual Check for updates action. On foreground launch, automatically attempt at most once per 24 hours, using a persisted last-attempt timestamp. Do not create a background polling service or poll while music plays with the app closed.
- A manual action bypasses the automatic interval but is limited to one attempt per 60 seconds. Deduplicate concurrent requests. If the device clock moves backward, permit one check and reset the interval rather than permanently disabling checks.
- Use an HTTPS GET with normal certificate validation, no credentials, cookies, advertising IDs, user/install IDs, device fingerprint, or library information. Use a fixed application User-Agent, without a device identifier. The host still observes ordinary request metadata such as the source IP; document hosting/log-retention behavior when the URL is selected.
- Set a 10-second overall deadline and a 64 KiB response limit on decoded bytes. Accept a successful JSON response only; reject HTTP downgrade, unexpected redirects, invalid certificates, invalid JSON, unsupported schema versions, wrong field types, and ambiguous matching release entries. Do not retry automatically within the same attempt.
- Offline/errors never block launch or playback. Manual failures show a localized retryable state. Retain the last valid result and timestamp for display as cached information; failed checks must not be labeled as a successful up-to-date result. Silent automatic failures must not show a modal error.

### Feed contract

The feed is public UTF-8 JSON. The example below defines the data shape, not a published release or endpoint:

```json
{
  "schemaVersion": 1,
  "releases": [
    {
      "platform": "android",
      "channel": "googlePlay",
      "applicationId": "com.tonyvht.musixflow",
      "version": "0.1.1",
      "buildNumber": 2,
      "releaseUrl": "https://play.google.com/store/apps/details?id=com.tonyvht.musixflow",
      "notes": {
        "en": "Playback improvements.",
        "es": "Mejoras de reproducción."
      }
    }
  ]
}
```

`schemaVersion` must be the integer `1`; `releases` is an array. Match platform, build-configured channel, and exact application identifier. Allow at most one matching entry; ignore entries for other targets and unknown optional fields. A matching entry requires a nonempty display-version string, a positive integer `buildNumber`, a validated `releaseUrl`, and nonempty English/Spanish notes as plain text. Reject malformed required values; never render remote HTML or execute remote instructions.

The project's `version: x.y.z+N` uses an integer build number. Compare the feed build number with the installed build number numerically: greater means an update is available; equal/lower means no newer matching build. Do not compare display-version strings lexicographically. No matching release is an unavailable-channel result, not proof that the installed app is current. Pre-release channels are not part of the initial feed.

### Update presentation and destination

Show a dismissible in-app notice for a newer build with version and localized notes. Automatic notices appear at most once per newer build after required consent UI has settled; defer presentation while another modal is open. A manual check can show the result again. Notices do not pause playback or gate access to the library.

For a Google Play build, accept only HTTPS `play.google.com` app-detail URLs whose package query matches the installed application ID. Open the external store only after the Listener chooses Update. An unavailable/invalid destination yields an error, never an installer fallback. Future iOS distribution must configure the exact approved App Store listing and feed channel before enabling its update action; the numeric App Store ID remains pending until assigned.

Do not download APKs, request `REQUEST_INSTALL_PACKAGES`, install updates, enforce a remote minimum version, or use the feed to change ad eligibility. Google Play distribution uses the store's update mechanism under the [Device and Network Abuse policy](https://support.google.com/googleplay/android-developer/answer/16559646).

## Release configuration and licensing

Pending implementation values are the feed HTTPS URL/hosting policy, production ad app/unit IDs, pinned plugin/native SDK versions, consent messages, and applicable iOS distribution configuration. Missing configuration must have a safe local-development state and remains a release blocker for the corresponding feature.

First-party code remains `GPL-3.0-or-later`. Approval of banners is not approval of every SDK license. Audit the Flutter ad plugin, native Google SDKs, UMP, and any transitive components separately. An open-source Flutter wrapper does not establish GPL-compatible redistribution of its native dependencies. If the proposed SDK cannot be distributed with the current licensing, block its distribution and document a compatible provider or an explicitly authorized licensing decision before release; do not silently change LICENSE or grant exceptions.

The endpoint, ads, and consent flows require `INTERNET` on Android. Permit `ACCESS_NETWORK_STATE` only if required by the approved SDK. Keep cleartext traffic disabled; audit added permissions and native SDK privacy manifests. No broad storage, phone-state, or installer permissions are introduced.
