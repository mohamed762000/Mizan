# mizan_core

النواة المالية لتطبيق ميزان، مكتوبة بـ Dart خالص ومن غير أي اعتماد على Flutter.

- `Money`: المبالغ بالوحدة الصغرى (قروش)، من غير floating-point.
- `Currency`: العملات ومنازلها العشرية.
- `allocateProportionally`: توزيع مبلغ على أجزاء من غير ما قرش يضيع.
- `Hlc`: ساعة منطقية هجينة للمزامنة.
- `newId()`: معرّفات UUIDv7.

```bash
dart test
```
