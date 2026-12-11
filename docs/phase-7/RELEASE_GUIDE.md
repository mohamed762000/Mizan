# دليل النشر — من الكود لحد المتجر

الدليل ده لصاحب المشروع. كل خطوة فيها **مين اللي يعملها** و**التكلفة**.
الأسعار تقريبية، وتأكد منها من المواقع الرسمية قبل ما تدفع.

---

## 0) قرارات لازم تتاخد قبل أول رفع (مش بتتغير بعد كده)

| القرار | الحالي | ليه مهم |
|---|---|---|
| معرّف التطبيق (Android applicationId / iOS Bundle ID) | `com.mizanapp.mizan` | بعد أول رفع على المتجر **مستحيل يتغير**. لو عايز معرّف تاني (مثلاً باسم دومين بتملكه) قولّي قبل الرفع. |
| اسم التطبيق في المتجر | MIZAN / ميزان | لازم يكون متاح في المتجرين. |
| رابط سياسة الخصوصية | لسه | المتجرين بيطلبوه إلزامياً. السياسة نفسها من غير إيميل (بقرارك)، لكن حساب المطوّر في Google Play وApple لسه بيطلب وسيلة تواصل في صفحة التطبيق. |
| الجهة الشرعية لمنهج الزكاة (D13) | دار الإفتاء المصرية ✅ | القواعد ومصادرها في `docs/adr/0003-zakat-dar-al-ifta.md`. |

---

## 1) Supabase (الخادم)

1. **تفعيل الدخول المجهول (Anonymous sign-ins)** — إلزامي للمزامنة والمستشار الذكي:
   لوحة Supabase ← **Authentication** ← **Sign In / Providers** ← فعّل **Allow anonymous sign-ins**.
   - يُفضّل تفعيل **CAPTCHA** (Turnstile) في نفس الصفحة علشان محدش يعمل حسابات وهمية كتير.
2. **مفتاح الذكاء الاصطناعي** (لو عايز المستشار الذكي يشتغل):
   لوحة Supabase ← **Edge Functions** ← **Secrets** ← أضف `GEMINI_API_KEY`.
   - المفتاح بيتعمل مجاناً من Google AI Studio (aistudio.google.com ← Get API key). التطبيق محدد **20 سؤال في اليوم لكل جهاز**.
   - في الخطة المجانية جوجل ممكن تستخدم الأسئلة في تحسين منتجاتها، والتطبيق بيقول ده للمستخدم قبل الإرسال.
   - بديل مدفوع: `ANTHROPIC_API_KEY` (بيتستخدم بس لو مفيش مفتاح Gemini).
   - المفتاح ده **ممنوع** يتحط في Codemagic أو في التطبيق.
3. **راجع الدالة `public.rls_auto_enable()`**: كانت موجودة قبلي، وSupabase بينبّه إن أي حد يقدر يشغّلها. لو مش بتستخدمها، احذفها.
4. **الخطة**: الخطة المجانية بتوقف المشروع بعد أسبوع من غير استخدام. قبل الإطلاق للناس انقل لخطة **Pro** (حوالي 25 دولار/شهر).

---

## 2) Codemagic — متغيرات Supabase (لو لسه ما عملتهاش)

**Team/App settings ← Environment variables** ← group اسمه `supabase` فيه:
- `SUPABASE_URL` = `https://rcurouywsiobynxcyljj.supabase.co`
- `SUPABASE_PUBLISHABLE_KEY` = `sb_publishable_qEg6AlNowTjPM_Xa_bHS8w_02iI7Yaa`

⚠️ ممنوع أي مفتاح `service_role` أو `sb_secret_`.

---

## 3) Android — Google Play

**التكلفة:** حساب Google Play Console حوالي **25 دولار مرة واحدة**.

### أ) مفتاح التوقيع (Upload key) — مرة واحدة بس
ده "ختم" التطبيق. **لو ضاع، مش هتقدر تحدّث التطبيق** إلا بإجراء طويل مع Google. احتفظ بيه وبكلمات السر في مكانين آمنين.

على أي كمبيوتر فيه Java، شغّل:

```bash
keytool -genkey -v -keystore mizan-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mizan
```

هيسألك عن كلمة سر واسمك. **ماترفعش الملف ده على GitHub أبداً.**

### ب) ضيفه في Codemagic
**Team settings ← codemagic.yaml settings ← Code signing identities ← Android keystores ← Add**:
- الملف: `mizan-upload.jks`
- Keystore password و Key alias (`mizan`) و Key password
- **Reference name:** `mizan_upload_key` (بالظبط كده)

### ج) البناء
شغّل workflow **`android-release`** في Codemagic. هيطلع ملف `.aab` في Artifacts.

### د) الرفع على Google Play (أول مرة يدوي)
1. Play Console ← **Create app**.
2. فعّل **Play App Signing** (موصى بيه: Google بتحتفظ بمفتاح التوزيع، وإنت بتحتفظ بمفتاح الرفع).
3. ارفع الـ `.aab` على **Internal testing** الأول وجرّبه.
4. املا:
   - **Store listing** — النصوص جاهزة في `docs/store/STORE_LISTING.md`.
   - **Data safety** — الإجابات جاهزة في `docs/store/DATA_SAFETY.md`.
   - **Privacy policy URL** — لازم رابط عام (شوف القسم 5).
   - **App content**: Ads = لا. Target audience = 18+. فئة: Finance.
   - **Financial features declaration**: التطبيق **مش** بيقدّم قروض ولا بيحرّك فلوس؛ ده متتبّع مصاريف شخصي.
5. حسابات المطوّرين الشخصية الجديدة على Google Play محتاجة **اختبار مغلق مع 12 مختبر لمدة 14 يوم** قبل النشر العام (تأكد من الشرط الحالي في Play Console).

---

## 4) iOS — App Store

**التكلفة:** Apple Developer Program حوالي **99 دولار في السنة**. مش محتاج Mac، لأن Codemagic بيبني على Mac عنده.

1. اشترك في Apple Developer Program.
2. **App Store Connect ← Users and Access ← Integrations ← App Store Connect API** ← اعمل مفتاح بصلاحية **App Manager** ونزّل ملف `.p8`.
3. في Codemagic: **Team settings ← Team integrations ← Developer Portal ← Manage keys ← Add key**. اسم المفتاح لازم يكون **`mizan_asc`** بالظبط.
4. في App Store Connect: **My Apps ← + New App** بالـ Bundle ID `com.mizanapp.mizan`.
5. شغّل workflow **`ios-release`**. Codemagic هيعمل الشهادات لوحده ويرفع على **TestFlight**.
6. **Export compliance**: التطبيق بيستخدم تشفير قياسي (XChaCha20-Poly1305 وX25519 وArgon2id من libsodium) لحماية بيانات المستخدم. أول مرة App Store Connect هيسألك "Does your app use encryption?". **الإجابة قرار قانوني بتاعك**. الغالب إنه يندرج تحت إعفاء "standard encryption algorithms"، لكن راجعها. أنا ما حطّيتش إجابة جاهزة في التطبيق علشان القرار ده بتاعك.
7. املا **App Privacy** من `docs/store/DATA_SAFETY.md` والنصوص من `STORE_LISTING.md`، وابعت للمراجعة.

---

## 5) رابط سياسة الخصوصية

النص جاهز: `docs/store/PRIVACY_POLICY_AR.md` و`PRIVACY_POLICY_EN.md`.
لازم يبقى على رابط عام. اختيارات:
- **GitHub Pages** (مجاني): محتاج مستودع عام أو خطة GitHub مدفوعة.
- **Google Sites / Notion عام** (مجاني).
- دومين خاص بيك (حوالي 10-15 دولار/سنة) — شكله أحترف.

سياسة الخصوصية مفيهاش إيميل (بقرارك). طلبات الحذف بتتم من جوه التطبيق.

---

## 6) Checklist قبل الضغط على Publish

- [ ] شغّلت `mizan-checks` ونجح.
- [ ] جرّبت نسخة `android-release-test` على موبايل حقيقي: إضافة حساب، عملية، تحويل، ميزانية، نسخة احتياطية واسترجاعها.
- [ ] جرّبت المزامنة بين جهازين (بعد تفعيل Anonymous sign-ins).
- [ ] حفظت مفتاح الاسترداد ومفتاح التوقيع في مكان آمن.
- [ ] نقلت Supabase لخطة Pro.
- [ ] رابط سياسة الخصوصية شغال.
- [ ] (موصى بيه) مراجعة أمنية خارجية للتشفير والمزامنة قبل ما ناس كتير تستخدمه.
