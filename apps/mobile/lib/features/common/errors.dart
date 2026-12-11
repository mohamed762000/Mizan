import 'package:mizan_core/mizan_core.dart';

import '../../data/repositories/categories_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../l10n/gen/app_localizations.dart';

/// Turns a rule violation into a message the user can act on.
String errorText(Object error, AppLocalizations l) {
  if (error is LedgerException) {
    return switch (error.error) {
      LedgerError.nonPositiveAmount => l.errNonPositiveAmount,
      LedgerError.zeroAdjustment => l.errZeroAdjustment,
      LedgerError.noAccount || LedgerError.transferNeedsTwoLegs => l.errNoAccount,
      LedgerError.allocationMismatch => l.errAllocationMismatch,
      LedgerError.splitMismatch => l.errSplitMismatch,
      LedgerError.splitRequired => l.errSplitRequired,
      LedgerError.splitNotAllowed => l.errSplitMismatch,
      LedgerError.sameAccountTransfer => l.errSameAccountTransfer,
      LedgerError.missingRate || LedgerError.rateMismatch => l.errMissingRate,
      LedgerError.refundWithoutOriginal => l.errParentMissing,
      LedgerError.refundExceedsOriginal || LedgerError.refundCurrencyMismatch => l.errRefundExceeds,
      LedgerError.negativePart => l.errNegativePart,
    };
  }
  if (error is TxException) {
    return switch (error.error) {
      TxError.accountMissing => l.errNoAccount,
      TxError.accountArchived => l.errAccountArchived,
      TxError.parentMissing || TxError.parentInTrash => l.errParentMissing,
      TxError.periodClosed => l.errPeriodClosed,
      TxError.linkedToBillOrDebt => l.txLinkedHint,
      TxError.refundExceedsOriginal => l.errRefundExceeds,
    };
  }
  if (error is CategoryInUseException) return l.errCategoryInUse;
  if (error is InvalidAmountException) return l.commonInvalidAmount;
  return l.commonError;
}
