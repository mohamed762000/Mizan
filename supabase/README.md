# Supabase – خادم المزامنة "الأعمى"

الخادم بيخزّن **نصوص مشفّرة بس**. التشفير بيحصل جوه التطبيق قبل الرفع (E2EE)، وSupabase نفسه مش بيوفّر ده تلقائياً.

| Migration | المحتوى |
|---|---|
| `20261211120000_sync_foundation.sql` | الجداول: `vaults` و`vault_members` و`wrapped_keys` و`sync_ops`، وسياسات RLS، ودالة `create_vault` |
| `20261211121000_private_helpers.sql` | نقل `is_active_member` لـ schema خاصة علشان ما تتعرضش كـ API |
| `20261211122000_wrapped_keys_pk.sql` | مفتاح أساسي لجدول `wrapped_keys` |

اتطبّقوا على مشروع التطوير بتاريخ 2026-12-11. اختبار RLS عمل محاكاة لجهازين جوه معاملة اترجعت (rollback)، والنتيجة:
- الجهاز العضو بيشوف عملياته.
- الجهاز الغريب مش بيشوف حاجة، وممنوع يكتب.
- الزائر غير المسجّل ممنوع.

**قبل المرحلة 6:** لازم تفعيل Anonymous Sign-ins من لوحة Supabase (Authentication → Sign In / Providers). التطبيق لسه مش بيتصل بالخادم.
