# MIZAN – ميزان

تطبيق لإدارة الأموال الشخصية على Android وiOS. بيشتغل من غير إنترنت، وبياناته مشفّرة على الجهاز.

## الهيكل
```
apps/mobile/            تطبيق Flutter (الواجهة + قاعدة البيانات المحلية المشفّرة)
packages/mizan_core/    النواة المالية: Dart خالص، ومن غير Flutter، وعليها اختبارات
supabase/migrations/    خادم المزامنة المشفّرة (الجداول + RLS)
docs/                   الـ PRD، والمرحلة صفر، وسجل القرارات (ADR)
tools/                  أدوات مساعدة (توليد الأيقونة)
codemagic.yaml          البناء على Codemagic
```

## التشغيل محلياً
محتاج Flutter 3.50 أو أحدث (Dart 3.14).

```bash
flutter pub get
```

```bash
cd packages/mizan_core && dart test
```

```bash
cd apps/mobile && flutter test
```

```bash
cd apps/mobile && flutter run
```

بعد أي تعديل على جداول قاعدة البيانات:

```bash
cd apps/mobile && dart run build_runner build
```

## الحالة
- ✅ المرحلة صفر: [`docs/phase-0/PHASE_0_ANALYSIS.md`](docs/phase-0/PHASE_0_ANALYSIS.md)
- ✅ المرحلة 1: الأساس والتصميم ([`docs/phase-1/PHASE_1_REPORT.md`](docs/phase-1/PHASE_1_REPORT.md))
- ⏳ المرحلة 2: المحرك المالي، في انتظار الموافقة
