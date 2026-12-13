# إجابات نماذج الخصوصية في المتاجر

مبنية على الكود الحالي. لو أضفنا ميزة جديدة بتبعت بيانات، الملف ده لازم يتحدّث.

## Google Play — Data safety

| السؤال | الإجابة |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes**، بسبب المزامنة بس (اختيارية). |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (HTTPS، والمزامنة مشفّرة من طرف لطرف كمان). |
| Do you provide a way for users to request that their data is deleted? | **Yes**: داخل التطبيق ("حذف بياناتي من السحابة"). |

**أنواع البيانات:**

| النوع في Play | Collected? | Shared? | Optional? | الغرض | ملاحظة |
|---|---|---|---|---|---|
| Financial info → Other financial info | Yes | No | Yes | App functionality | بيانات المزامنة مشفّرة من طرف لطرف (Google بتسمح بعدم الإفصاح عن بيانات E2EE، لكن الإفصاح أأمن). |
| Device or other IDs | Yes | No | Yes | App functionality, Fraud prevention | معرّف مجهول لكل جهاز + المفتاح العام للجهاز. |
| Audio | **No** | — | — | — | الصوت بيتحوّل لنص بواسطة خدمة نظام التشغيل، مش بيوصلنا. |
| Photos | **No** | — | — | — | قراءة الإيصال على الجهاز. |
| Location, Contacts, Messages, Personal info (name/email/phone) | **No** | — | — | — | — |

- Ads: **Yes** (Google AdMob banners). Analytics/crash SDKs: **لا يوجد**.
- بسبب AdMob لازم تعلن في Google Play Data safety (راجعها على صفحة جوجل الرسمية لإفصاحات AdMob قبل التقديم):
  - **Device or other IDs** (معرّف الإعلانات): بيتجمع ويتشارك مع جوجل، للإعلانات.
  - **Approximate location** (من الـ IP): بيتجمع، للإعلانات.
  - **App interactions / diagnostics** المتعلقة بالإعلان: بيتجمع، للإعلانات ومنع الاحتيال.
- في App Store (App Privacy): Identifiers + Usage data + Coarse location، مستخدمة في Third-Party Advertising.
- في Play Console: جاوب **Yes** على "Does your app contain ads?".

## Apple — App Privacy

- **Data Used to Track You:** None.
- **Data Linked to You:** None (الهوية مجهولة، ومفيش اسم ولا إيميل).
- **Data Not Linked to You:**
  - **Financial Info** — App Functionality (المزامنة المشفّرة، اختيارية).
  - **Identifiers → Device ID** — App Functionality.

## ملاحظات iOS
- **Privacy manifest:** مكتبات Flutter الحالية بتشحن ملفات `PrivacyInfo.xcprivacy` بتاعتها. لو App Store Connect بعت تحذير "ITMS-91053" عن API معيّن، ابعتلي الرسالة وأضيف manifest للتطبيق.
- **Export compliance:** راجع القسم 4 في `docs/phase-7/RELEASE_GUIDE.md`.
