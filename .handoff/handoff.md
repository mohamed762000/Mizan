---
date: 2026-12-11T22:11:34.328Z
project: Mizan
session: 60392e46
schema_version: 1
next_steps_count: 4
has_blockers: true
keywords: mizan, codemagic release, supabase sync, store release, privacy policy, zakat d13, e2ee, flutter
headline: Build MIZAN: Flutter personal finance app + Supabase backend, built on Codemagic, per docs/MIZAN_PRD_AR.md, all phases t
---

# Session Handoff Snapshot
> **Generated:** 12/11/2026, 10:11:34 PM

## 🎯 High-Level Objective
* **Goal:** Build MIZAN: Flutter personal finance app + Supabase backend, built on Codemagic, per docs/MIZAN_PRD_AR.md, all phases through store-release readiness. Intent: private, encrypted, offline-first money manager the user can publish on Google Play / App Store.

## 📌 Current State & Next Steps
* **Status:** Done: all code phases + release docs. Remaining: only user-owned actions (accounts, keys, Supabase dashboard toggles, legal answers) and real-device/live-Supabase testing, which sandbox cannot reach (supabase.co not in allowlist, no Android SDK).
* **Blocker:** User-owned: enable Supabase anonymous sign-ins; ANTHROPIC_API_KEY secret; Play/Apple accounts; signing keys in Codemagic (mizan_upload_key, mizan_asc); public privacy policy URL + contact email; D13 sharia authority; review pre-existing public.rls_auto_enable(); Supabase Pro plan.
* **Next Action:** Wait for user feedback from Codemagic builds / real-phone test of android-release-test; fix any build logs they send

### Remaining Queue
- [ ] After user enables anonymous sign-ins, help verify live sync between two devices and AI advisor
- [ ] If App Store Connect reports ITMS-91053, add app-level PrivacyInfo.xcprivacy
- [ ] Unlock zakat calculation once user names D13 authority and method

## 🛠️ Modified Files Delta
* codemagic.yaml: added android-release and ios-release workflows
* apps/mobile/android/app/build.gradle.kts: release signingConfig from key.properties, debug fallback
* apps/mobile/android/app/src/main/AndroidManifest.xml: INTERNET permission
* apps/mobile/ios/Runner/Info.plist: camera usage text includes pairing QR
* apps/mobile/lib/data/sync/supabase_transport.dart: local signOut after delete_my_vault
* supabase/migrations/20261211150000_delete_account.sql: new delete_my_vault (applied)
* docs/phase-7/RELEASE_GUIDE.md, docs/phase-7/FINAL_REPORT.md, docs/store/{PRIVACY_POLICY_AR,PRIVACY_POLICY_EN,STORE_LISTING,DATA_SAFETY}.md: new

## 🚫 Failed Approaches (DO NOT RETRY)
* Approach: dart format on whole tree → Result: ~50 files reformatted + curly_braces lints → Lesson: never format whole tree; use targeted dart fix
* Approach: BLAKE2b recovery verifier on client → Result: mismatch with server SHA-256 (pgcrypto) → Lesson: use package:crypto sha256
* Approach: recover_vault plpgsql with column-named variables → Result: ambiguous column vault_id → Lesson: add #variable_conflict use_column
* Approach: sync skip when local hlc newer before checking outbox → Result: missed conflicts → Lesson: any pending transaction outbox entry + remote change = conflict

## 🔑 Crucial Context & Implicit Rules
* Reply to user ONLY in Egyptian Arabic, short clear steps, non-expert audience, state benefit+cost of tools
* Commit/push only to claude/beautiful-bohr-lh8tqb; no PR unless asked; commit trailer Co-Authored-By Claude Opus 5.5 + Claude-Session link; no model id in commits
* Flutter: export PATH=/opt/sdk/flutter/bin:$PATH; app in apps/mobile, core in packages/mizan_core (pub workspace); material from package:material_ui
* Riverpod 3 (Override from flutter_riverpod/misc.dart), go_router, Drift
* Strings: python3 tools/add_strings.py tools/strings/<file>.py then flutter gen-l10n
* Supabase project rcurouywsiobynxcyljj; publishable key only; never service_role/sb_secret
* Checks: flutter analyze --fatal-infos; flutter test; dart test in packages/mizan_core
* Developer name only on About page; no real financial data in tests

## Key Decisions
- Decision: encrypted DB (Drift + SQLite3MultipleCiphers) from phase 1 — Reason: migrating plaintext user DBs later is risky (D2)
- Decision: money as integer minor units, postings ledger, balance = opening + sum(delta) — Reason: no float errors, single source of balances
- Decision: goals/emergency fund as earmarks, not accounts — Reason: simpler (D5)
- Decision: E2EE sync via libsodium XChaCha20-Poly1305 + X25519 sealed boxes over Supabase anonymous auth, LWW per record group, transaction conflicts resolved by user — Reason: server must never read data; Supabase gives no E2EE itself
- Decision: AI advisor only via Edge Function ai-advisor, key in function secrets, 20/day quota, payload previewed and confirmed — Reason: no secrets in app; AI never invents numbers or edits data
- Decision: zakat calculation disabled pending D13 — Reason: PRD forbids inventing a fatwa/method
- Decision: delete_my_vault deletes vault + all members' anonymous auth users, works without vault — Reason: store data-deletion requirement and privacy policy promise
- Decision: ITSAppUsesNonExemptEncryption not set in Info.plist — Reason: export compliance is the user's legal decision
- Decision: only publishable Supabase key in app/Codemagic via dart-define group 'supabase' — Reason: service_role/sb_secret keys bypass RLS

## 🙋 User Contribution (human-authored)
Tested Phase 1 build on own phone; reported slow static-logo startup and missing add-account option, both fixed.

## 🙋 User Decisions (made by the human)
- **Approved all Phase 0 recommendations D1-D15**
  - Reason: Stated: موافق على كل التوصيات
- **Build with Codemagic, publish code on GitHub and Supabase**
  - Reason: User's chosen build service
- **Continue all phases nonstop to final release, approving needed tool permissions**
  - Reason: Wants a publish-ready app

## Summary
Phases 0-7 done, pushed to branch claude/beautiful-bohr-lh8tqb (last commit 4c8829e). Phase 7 this session: Codemagic android-release (signed AAB) + ios-release (TestFlight) workflows; Gradle release signing from key.properties; INTERNET permission for release; iOS camera text covers QR pairing; delete_my_vault extended to delete anonymous auth users (migration applied + verified via rolled-back simulation); app signs out locally after cloud delete; docs: RELEASE_GUIDE, FINAL_REPORT, privacy policy AR/EN, store listing, data safety. Analyze clean; core 93 tests + app 71 tests pass.

---
*A short hint surfaces on session start; full context loads only if your next prompt matches a keyword above, or via manual `/handoff-resume`. The same record is available as a sibling `.json` file for external tools.*