import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';

extension AccountTypeUi on AccountType {
  String label(AppLocalizations l) => switch (this) {
        AccountType.cash => l.accountTypeCash,
        AccountType.bank => l.accountTypeBank,
        AccountType.vodafoneCash => l.accountTypeVodafoneCash,
        AccountType.instapay => l.accountTypeInstapay,
        AccountType.card => l.accountTypeCard,
        AccountType.other => l.accountTypeOther,
      };

  IconData get icon => switch (this) {
        AccountType.cash => Icons.payments_rounded,
        AccountType.bank => Icons.account_balance_rounded,
        AccountType.vodafoneCash => Icons.phone_android_rounded,
        AccountType.instapay => Icons.bolt_rounded,
        AccountType.card => Icons.credit_card_rounded,
        AccountType.other => Icons.savings_rounded,
      };
}
