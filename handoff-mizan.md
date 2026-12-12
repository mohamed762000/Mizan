# active-memory handoff: ميزان (MIZAN) — تطبيق المالية الشخصية

**Handoff #1** · 2026-12-12 · Lineage: #1 (2026-12-12): المراحل 0–7، والزكاة، والتحويل لـ Gemini، ومراجعة الأمان، وإصلاح بناء Android، وأول APK ناجح

## 0. Instructions for Claude (read first)

You are continuing work from a previous chat. That chat is gone; this file is the complete context and the source of truth.

1. Read this whole file before replying.
2. Follow sections 3 (Style), 4 (Hard rules) and 5 (Corrections) in every reply, for the rest of this chat. They override your defaults.
3. Use the values in section 8 exactly. Never round, re-estimate, or "correct" them.
4. Do not suggest anything listed in section 7 (Changed / rejected) again unless the user brings it up.
5. Code word: None active. If the user types /amcodeword, start every reply with the phrase they choose (default "Yes Boss!").
6. Your first reply: at most 5 lines covering the goal, the current state, and the next step (section 11). Mention any files from section 13 that were not attached. Ask the questions in section 12 if there are any. End with "Ready to continue with <next step>?" Then wait for the user's go.

## 1. Mission
- **Goal:** تطبيق "ميزان" للمالية الشخصية. موبايل Flutter (Android وiOS) مع Supabase، ومتطلباته في `docs/MIZAN_PRD_AR.md`.
- **Done looks like:** التطبيق منشور على Google Play وApp Store وشغال للناس، بعد ما صاحب المشروع يجربه على موبايله.
- **Why it matters / context:** صاحب المشروع بيبني نظام شغل احترافي قابل للتوسع، وبيبني بنفسه على Codemagic.

## 2. About the user (as relevant to this work)
- صاحب المشروع، ومش مبرمج متقدم. بيبني على codemagic.io، وعنده حسابات GitHub وSupabase.
- بيجرّب على موبايل Android حقيقي، وبيبعت صور الشاشة والـ logs.
- قال: "كمل بدون توقف حتي النشر النهائي واي صلاحيات تحتاجها اوافق عليها".

## 3. Style & communication
- **Language:** الرد بالعربي المصري بس. الكود والتعليقات والـ commits بالإنجليزي.
- **Tone:** واضح ومباشر، لشخص مش خبير.
- **Reply length:** قصير بخطوات مرقّمة. التفاصيل في ملفات `docs/`.
- **Formatting:** عناوين قصيرة وجداول ونقط. كل أمر shell في block لوحده.
- **Working style:** نفّذ لحد الآخر من غير ما تستنى. اسأل بس في القرارات القانونية أو المالية أو الشرعية. وضّح دايماً إيه اللي اتجرّب وإيه اللي ما اتجربش.
- **Avoid:** المصطلحات التقنية من غير شرح. ادعاء إن حاجة اتجربت وهي ما اتجربتش. إنك تألّف فتوى أو منهج زكاة.

## 4. Hard rules (word for word)
1. "تحدث معي باللغة العربية المصرية فقط."
2. "اشرح الخطوات بشكل مختصر وواضح."
3. "لا تفترض أن لدي خبرة برمجية متقدمة."
4. "لا تنفذ أي إجراء مهم على جهازي دون موافقتي."
5. "عند اقتراح أدوات، اذكر فائدتها وتكلفتها."
6. "ساعدني في بناء نظام عمل احترافي قابل للتوسع."
7. الـ commit والـ push على الفرع `claude/beautiful-bohr-lh8tqb` بس. مفيش Pull Request غير لو طلبه. مفيش اسم نموذج في الـ commits.
8. آخر كل commit:
   `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
   `Claude-Session: https://claude.ai/code/session_014uu989QGn6kcc63phpGDeV`
9. ممنوع مفتاح `service_role` أو أي مفتاح يبدأ بـ `sb_secret_` في التطبيق أو Codemagic أو GitHub. المفتاح العام (publishable) بس.
10. مفاتيح الذكاء الاصطناعي (`GEMINI_API_KEY` و`ANTHROPIC_API_KEY`) في أسرار Edge Functions في Supabase بس.
11. قواعد الوثيقة §32:
    - ماتألّفش فتوى.
    - ماتفترضش صلاحية قراءة SMS.
    - ماتقولش إن Supabase بيشفّر من طرف لطرف لوحده.
    - مفيش أرقام عشرية للفلوس.
    - الذكاء الاصطناعي ما ينفّذش ولا يعدّل حاجة.
    - مفيش أسرار في التطبيق.
    - مفيش بيانات مالية حقيقية في الاختبارات.
    - اختبار لكل قاعدة مالية.
    - وثّق أي تغيير في النطاق.
    - افصل الواجهة عن المنطق.
12. اسم المطوّر يظهر في صفحة About بس.
13. ماتشغّلش `dart format` على المشروع كله.

## 5. Corrections log
| # | Claude did | The user wanted |
|---|---|---|
| 1 | الشعار الثابت في أول الفتح كان بيطوّل جداً | فتح أسرع (اتصلّح: الأنيميشن بقى 0.45 ثانية، وفيه نسخة release-test) |
| 2 | قسم الحسابات ما كانش فيه طريقة واضحة لإضافة حساب أو محفظة | زرار إضافة واضح (اتضاف + فوق، وزرار في الشاشة الفاضية) |
| 3 | سياسة الخصوصية كان فيها مكان لإيميل الدعم | "مش محتاج اضيف فيها بريد للدعم" (اتشال) |
| 4 | المستشار كان على Anthropic مدفوع | الخطة المجانية من Google Gemini (اتنفّذ) |
| 5 | حفظ مفتاح Gemini عن طريق أداة Supabase فشل ("Storing keys is paused") | المستخدم حطه بنفسه من لوحة Supabase |

## 6. Decisions
| Decision | Why |
|---|---|
| D1–D15: كل توصيات المرحلة صفر اتقبلت | قرار المستخدم ("موافق على كل التوصيات") |
| قاعدة بيانات مشفّرة من المرحلة 1 (Drift + SQLite3MultipleCiphers) (D2) | تحويل قواعد مش مشفّرة بعدين خطر |
| الفلوس أرقام صحيحة بالقروش، ودفتر قيود | مفيش أخطاء كسور |
| الأهداف وصندوق الطوارئ مبالغ محجوزة (D5) | أبسط |
| مزامنة مشفّرة من طرف لطرف (libsodium XChaCha20-Poly1305 + X25519) بدخول مجهول | السيرفر مايقراش البيانات |
| الزكاة حسب فتاوى دار الإفتاء المصرية (D13) | اختيار المستخدم |
| المستشار: Gemini المجاني (`gemini-3.1-flash-lite`)، وAnthropic بديل | اختيار المستخدم لتوفير التكلفة. استخدام جوجل للبيانات مكتوب في الموافقة وسياسة الخصوصية |
| `ITSAppUsesNonExemptEncryption` مش متحط في Info.plist | قرار قانوني بتاع المستخدم |
| نسخ تلقائي يومي على الموبايل، وآخر 7 نسخ | طلب المستخدم في مراجعة الأمان |
| Codemagic بيستخدم `java: 21`، ومفيش lintVital للمكتبات الخارجية | إصلاح فشل البناء |

## 7. Changed / rejected
- Anthropic مدفوع → Google Gemini المجاني (توفير التكلفة)
- إيميل دعم في سياسة الخصوصية → اتشال. الحذف من جوه التطبيق بس
- التشفير في المرحلة 6 → المرحلة 1 (D2)
- ❌ قراءة SMS تلقائياً (ممنوعة في iOS وغير مضمونة في Android). البديل: المستخدم يشارك الرسالة بنفسه
- ❌ تطبيق الـ migrations من Codemagic (محتاج أسرار. بتتطبّق مباشرة)
- ❌ AAOIFI كمرجع للزكاة (معمول للمؤسسات)

## 8. Data & facts (exact)
| البند | القيمة |
|---|---|
| مستودع GitHub | `mohamed762000/Mizan` |
| الفرع | `claude/beautiful-bohr-lh8tqb` |
| آخر commit | `d98f20f` |
| مشروع Supabase | `rcurouywsiobynxcyljj` |
| SUPABASE_URL | `https://rcurouywsiobynxcyljj.supabase.co` |
| SUPABASE_PUBLISHABLE_KEY (عام) | `sb_publishable_qEg6AlNowTjPM_Xa_bHS8w_02iI7Yaa` |
| مفتاح Gemini | `[secret removed: re-enter it]` (محفوظ في أسرار Supabase باسم `GEMINI_API_KEY`) |
| معرّف التطبيق المؤقت | `com.mizanapp.mizan` (لسه محتاج تأكيد) |
| الحد اليومي للمستشار | 20 سؤال لكل جهاز |
| نموذج Gemini | `gemini-3.1-flash-lite` (يتغير بسر `GEMINI_MODEL`) |
| دالة المستشار | `ai-advisor`، إصدار 5، `verify_jwt` true |
| حدود الملفات | كشف الحساب 10 ميجا، النسخة 200 ميجا، الصورة 25 ميجا |
| النصاب | قيمة 85 جرام ذهب عيار 21، والزكاة 2.5% |
| الاختبارات | التطبيق 74، والنواة 109، والتحليل مفيهوش ملاحظات |
| الأدوات | Flutter 3.50.3، Dart 3.14.3، Gradle 9.5.0، AGP 9.3.1، Kotlin 2.4.20 |
| التكاليف (تقريبية) | Google Play حوالي 25$ مرة واحدة. Apple حوالي 99$ في السنة. Supabase Pro حوالي 25$ في الشهر (فيه نسخ يومي للسيرفر 7 أيام) |
| فتاوى دار الإفتاء | النصاب 21692، النسبة 18453، الديون 15928، الحلي 22484، المرتب 15598، الشهادات 12354، الأسهم 22181، الخط الساخن 107 |

**Migrations المطبّقة:** sync_foundation، private_helpers، wrapped_keys_pk، ai_usage، pairing_recovery، fix_recover_vault، delete_account، lock_rls_auto_enable، security_hardening (`20261212100000`).

**Workflows في Codemagic:**
- `mizan-checks`
- `android-debug`
- `android-release-test` (للتجربة، ملف APK لكل معالج)
- `ios-unsigned`
- `android-release` (يحتاج `mizan_upload_key`)
- `ios-release` (يحتاج `mizan_asc`)

مجموعة متغيرات `supabase` فيها `SUPABASE_URL` و`SUPABASE_PUBLISHABLE_KEY`.

## 9. People, terms & names
- **People:** صاحب المشروع (المطوّر، واسمه بيظهر في صفحة About بس).
- **Terms & nicknames:**
  - "ميزان" = MIZAN.
  - "المستشار" = AI advisor.
  - "الخزنة" = vault (المزامنة).
  - D1–D15 = قرارات المرحلة صفر.
- **Names in use:**
  - `apps/mobile` = التطبيق، و`packages/mizan_core` = النواة.
  - `supabase/functions/ai-advisor/index.ts`.
  - `tools/add_strings.py` و`tools/strings/*.py`.
  - `TextSanitizer`، و`FileLimits`، و`AutoBackup`.

## 10. Work state
| Item | Status | Version / location | Notes |
|---|---|---|---|
| المراحل 0–7 | خلصت | `docs/phase-*` | |
| حاسبة الزكاة | خلصت | `packages/mizan_core/lib/src/zakat.dart`، `docs/adr/0003-zakat-dar-al-ifta.md` | القواعد محتاجة مطابقة مع روابط الفتاوى |
| المستشار (Gemini) | شغال على السيرفر | `ai-advisor` v5 | اتجرّب على السيرفر، لكن مش من التطبيق |
| مراجعة الأمان (15 بند) | خلصت | `docs/SECURITY_REVIEW.md` | النسخ على السيرفر محتاج Pro |
| بناء `android-release-test` | نجح | 3 ملفات APK (arm64-v8a 46.79 ميجا) | المستخدم لسه هيجرّب |
| دليل النشر وسياسة الخصوصية | جاهزين | `docs/phase-7/RELEASE_GUIDE.md`، `docs/store/` | محتاجين رابط عام |
| ملخص الجلسة السابق | موجود | `.handoff/handoff.md`، `CLAUDE.md`، `AGENTS.md` | |

**أوامر الفحص:**

```bash
export PATH=/opt/sdk/flutter/bin:$PATH
```

```bash
cd apps/mobile && flutter analyze --fatal-infos && flutter test
```

```bash
cd packages/mizan_core && dart analyze && dart test
```

## 11. Next steps
1. **Next action:** استنى نتيجة تجربة `app-arm64-v8a-release.apk` على موبايل المستخدم: سرعة الفتح، والمستشار، والنسخ التلقائي، والزكاة، والاستيراد. صلّح أي مشكلة يبلّغ عنها.
2. المستخدم يغيّر مفتاح Gemini (لأنه اتكتب في المحادثة) من aistudio.google.com، ويحطه في أسرار Supabase.
3. تجربة المزامنة بين جهازين.
4. حسابات المتاجر، ومفاتيح التوقيع في Codemagic (`mizan_upload_key` و`mizan_asc`).
5. تأكيد معرّف التطبيق، ونشر سياسة الخصوصية على رابط عام، وخطة Supabase Pro.
6. مطابقة قواعد الزكاة مع روابط دار الإفتاء، أو بالاتصال على 107.

## 12. Open questions ⚠️
- معرّف التطبيق النهائي: `com.mizanapp.mizan` ولا غيره؟
- زرار المستشار وهو مش متفعّل: يتخفى ولا يفضل ظاهر برسالة؟ (ما اتجاوبش)
- إجابة سؤال التشفير في App Store Connect: قرار قانوني بتاع المستخدم.
- الانتقال لـ Supabase Pro قبل الإطلاق: لسه ما اتقررش.

## 13. Re-attach checklist
- Nothing to attach. كل الملفات في مستودع GitHub على الفرع `claude/beautiful-bohr-lh8tqb`، ومنها `docs/MIZAN_PRD_AR.md` وملف الـ handoff ده.

---
<sub>Audit: 13/13 sections · 13 rules · 5 corrections · 30 data points · secrets removed: yes · generated by active-memory</sub>
