# Supabase – خادم المزامنة "الأعمى"

الخادم بيخزّن **نصوص مشفّرة بس**. التشفير بيحصل جوه التطبيق قبل الرفع (E2EE)، وSupabase نفسه مش بيوفّر ده تلقائياً.

| Migration | المحتوى |
|---|---|
| `20261211120000_sync_foundation.sql` | الجداول: `vaults` و`vault_members` و`wrapped_keys` و`sync_ops`، وسياسات RLS، ودالة `create_vault` |
| `20261211121000_private_helpers.sql` | نقل `is_active_member` لـ schema خاصة علشان ما تتعرضش كـ API |
| `20261211122000_wrapped_keys_pk.sql` | مفتاح أساسي لجدول `wrapped_keys` |
| `20261211130000_ai_usage.sql` | حد يومي لأسئلة المستشار الذكي (20 لكل جهاز) |
| `20261211140000_pairing_recovery.sql` | ربط الأجهزة، والاسترداد، وإزالة جهاز وتغيير المفتاح، والحذف |
| `20261211150000_delete_account.sql` | "حذف بياناتي من السحابة" بيمسح كمان الحسابات المجهولة للأجهزة |
| `20261211160000_lock_rls_auto_enable.sql` | قفل `rls_auto_enable()` عن الـ API (الحماية التلقائية لسه شغالة) |

ودالة `functions/ai-advisor`: مفتاحها `GEMINI_API_KEY` (أو `ANTHROPIC_API_KEY` كبديل) في أسرار Edge Functions بس.

اتطبّقوا على مشروع التطوير بتاريخ 2026-12-11. اختبار RLS عمل محاكاة لجهازين جوه معاملة اترجعت (rollback)، والنتيجة:
- الجهاز العضو بيشوف عملياته.
- الجهاز الغريب مش بيشوف حاجة، وممنوع يكتب.
- الزائر غير المسجّل ممنوع.

**مطلوب:** تفعيل Anonymous Sign-ins من لوحة Supabase (Authentication → Sign In / Providers)، علشان المزامنة والمستشار يشتغلوا.
