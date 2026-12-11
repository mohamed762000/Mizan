/// Built-in categories (PRD §6). Fixed ids so two devices that both seed
/// them end up with the same rows after sync.
class SeedCategory {
  const SeedCategory(this.key, this.kind, this.ar, this.en, this.icon, [this.parent]);
  final String key;
  final String kind;
  final String ar;
  final String en;
  final String icon;
  final String? parent;

  String get id => 'sys.$key';
}

const seedCategories = <SeedCategory>[
  // Expenses
  SeedCategory('food', 'expense', 'طعام وشراب', 'Food & drinks', 'restaurant'),
  SeedCategory('groceries', 'expense', 'بقالة وسوبر ماركت', 'Groceries', 'shopping_basket', 'food'),
  SeedCategory('dining', 'expense', 'مطاعم وكافيهات', 'Restaurants & cafés', 'local_cafe', 'food'),
  SeedCategory('transport', 'expense', 'مواصلات', 'Transport', 'directions_car'),
  SeedCategory('fuel', 'expense', 'بنزين', 'Fuel', 'local_gas_station', 'transport'),
  SeedCategory('housing', 'expense', 'سكن', 'Housing', 'home'),
  SeedCategory('bills', 'expense', 'فواتير واشتراكات', 'Bills & subscriptions', 'receipt'),
  SeedCategory('health', 'expense', 'صحة وعلاج', 'Health', 'medical_services'),
  SeedCategory('education', 'expense', 'تعليم', 'Education', 'school'),
  SeedCategory('shopping', 'expense', 'تسوق وملابس', 'Shopping & clothes', 'shopping_bag'),
  SeedCategory('entertainment', 'expense', 'ترفيه', 'Entertainment', 'movie'),
  SeedCategory('family', 'expense', 'أسرة وأطفال', 'Family & kids', 'family_restroom'),
  SeedCategory('charity', 'expense', 'صدقات وتبرعات', 'Charity', 'volunteer_activism'),
  SeedCategory('personal', 'expense', 'عناية شخصية', 'Personal care', 'spa'),
  SeedCategory('tips', 'expense', 'إكراميات', 'Tips', 'redeem'),
  SeedCategory('debt_payments', 'expense', 'سداد ديون وأقساط', 'Debt & installment payments', 'payments'),
  SeedCategory('other_expense', 'expense', 'مصروفات أخرى', 'Other expenses', 'more_horiz'),
  // Income
  SeedCategory('salary', 'income', 'الراتب', 'Salary', 'work'),
  SeedCategory('freelance', 'income', 'العمل الحر', 'Freelance', 'laptop'),
  SeedCategory('projects', 'income', 'أرباح مشاريع شخصية', 'Personal project profits', 'storefront'),
  SeedCategory('gifts', 'income', 'هدايا', 'Gifts', 'card_giftcard'),
  SeedCategory('extra', 'income', 'دخل إضافي', 'Extra income', 'add_card'),
  SeedCategory('debt_collections', 'income', 'تحصيل ديون', 'Debt collections', 'savings'),
  SeedCategory('other_income', 'income', 'دخل آخر', 'Other income', 'more_horiz'),
];

String seedId(String key) => 'sys.$key';
