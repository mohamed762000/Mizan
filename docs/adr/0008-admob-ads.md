# ADR 0008: Google AdMob banner ads

Status: accepted (owner request, 2026-12)

## Decision
- Banner ads (google_mobile_ads) on Home and Reports only, above the bottom bar. No ads on lock, entry forms or full-screen.
- Real ad units in every build, debug included (owner decision). No Google test units anywhere. Never tap own ads.
- Android: app ID ca-app-pub-4471463654588927~6182215522, banner .../7247885180.
- iOS: app ID ca-app-pub-4471463654588927~6118957147, banner .../5410003991.
- Google UMP consent form shown where required before ads load; "Ad privacy choices" in Settings.
- app-ads.txt kept in docs/site/app-ads.txt; must be hosted at the developer website root.

## Why
Owner wants ad revenue. Financial data stays encrypted on device; ads SDK receives device data only (disclosed in privacy policy and store forms). Supersedes the "no ads" line in the PRD and earlier policy.
