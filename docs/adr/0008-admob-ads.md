# ADR 0008: Google AdMob banner ads

Status: accepted (owner request, 2026-12)

## Decision
- Banner ads (google_mobile_ads) on Home and Reports only, above the bottom bar. No ads on lock, entry forms or full-screen.
- Live ad units only in builds with `--dart-define=ADS_LIVE=true` (android-release-test, android-release, ios-release). Debug builds use Google test units.
- Android: app ID ca-app-pub-4471463654588927~6182215522, banner .../7247885180.
- iOS: live ads off (`_iosLiveReady=false`) until the owner creates an iOS app in AdMob; the iOS unit .../3141119215 was created under the Android app ID.
- Google UMP consent form shown where required before ads load; "Ad privacy choices" in Settings.
- app-ads.txt kept in docs/site/app-ads.txt; must be hosted at the developer website root.

## Why
Owner wants ad revenue. Financial data stays encrypted on device; ads SDK receives device data only (disclosed in privacy policy and store forms). Supersedes the "no ads" line in the PRD and earlier policy.
