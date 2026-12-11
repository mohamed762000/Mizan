# CLAUDE.md

<!-- handoff:learnings:begin -->
## Session Learnings (auto-updated by handoff)

### Implicit Rules
- Reply to user ONLY in Egyptian Arabic, short clear steps, non-expert audience, state benefit+cost of tools
- Commit/push only to claude/beautiful-bohr-lh8tqb; no PR unless asked; commit trailer Co-Authored-By Claude Opus 5.5 + Claude-Session link; no model id in commits
- Flutter: export PATH=/opt/sdk/flutter/bin:$PATH; app in apps/mobile, core in packages/mizan_core (pub workspace); material from package:material_ui
- Riverpod 3 (Override from flutter_riverpod/misc.dart), go_router, Drift
- Strings: python3 tools/add_strings.py tools/strings/<file>.py then flutter gen-l10n
- Supabase project rcurouywsiobynxcyljj; publishable key only; never service_role/sb_secret
- Checks: flutter analyze --fatal-infos; flutter test; dart test in packages/mizan_core
- Developer name only on About page; no real financial data in tests

### Key Decisions
- Decision: encrypted DB (Drift + SQLite3MultipleCiphers) from phase 1 — Reason: migrating plaintext user DBs later is risky (D2)
- Decision: money as integer minor units, postings ledger, balance = opening + sum(delta) — Reason: no float errors, single source of balances
- Decision: goals/emergency fund as earmarks, not accounts — Reason: simpler (D5)
- Decision: E2EE sync via libsodium XChaCha20-Poly1305 + X25519 sealed boxes over Supabase anonymous auth, LWW per record group, transaction conflicts resolved by user — Reason: server must never read data; Supabase gives no E2EE itself
- Decision: AI advisor uses Google Gemini free tier (GEMINI_API_KEY; Anthropic fallback), chosen by owner to avoid cost, training-use disclosed in consent text/privacy policy
- Decision: AI advisor only via Edge Function ai-advisor, key in function secrets, 20/day quota, payload previewed and confirmed — Reason: no secrets in app; AI never invents numbers or edits data
- Decision: zakat follows Egypt Dar al-Ifta published fatwas (D13, chosen by owner); every rule cites its fatwa in packages/mizan_core/lib/src/zakat.dart and docs/adr/0003; unsettled cases shown as "ask Dar al-Ifta", never calculated — Reason: PRD forbids inventing a fatwa/method
- Decision: delete_my_vault deletes vault + all members' anonymous auth users, works without vault — Reason: store data-deletion requirement and privacy policy promise
- Decision: ITSAppUsesNonExemptEncryption not set in Info.plist — Reason: export compliance is the user's legal decision
- Decision: only publishable Supabase key in app/Codemagic via dart-define group 'supabase' — Reason: service_role/sb_secret keys bypass RLS

<!-- handoff:learnings:end -->
