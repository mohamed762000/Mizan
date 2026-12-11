import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/mizan_logo.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../accounts/account_type_ui.dart';
import '../lock/pin_pad.dart';

enum _Step { intro, language, currency, account, appearance, lock }

/// PRD screens 2–7: onboarding, language, base currency, first account,
/// appearance and lock setup. Nothing is saved until the last step, so
/// quitting halfway never leaves a duplicate account behind.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.intro;
  Currency _currency = Currencies.egp;
  AccountType _accountType = AccountType.cash;
  final _accountForm = GlobalKey<FormState>();
  final _accountName = TextEditingController();
  final _openingBalance = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _accountName.dispose();
    _openingBalance.dispose();
    super.dispose();
  }

  void _go(_Step step) => setState(() => _step = step);

  void _next() {
    if (_step == _Step.account && !(_accountForm.currentState?.validate() ?? false)) return;
    _go(_Step.values[_step.index + 1]);
  }

  void _back() => _go(_Step.values[_step.index - 1]);

  Future<void> _finish({String? pin, int? pinLength, bool biometrics = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final settings = ref.read(settingsProvider.notifier);
    final services = ref.read(servicesProvider);
    try {
      await settings.setBaseCurrency(_currency);
      final opening = _openingBalance.text.trim();
      await services.accounts.create(
        name: _accountName.text,
        type: _accountType,
        openingBalance: opening.isEmpty ? Money.zero(_currency) : Money.parse(opening, _currency),
      );
      if (pin != null) {
        await services.settings.write('security.pin_length', '$pinLength');
        await settings.setPin(pin, biometrics: biometrics);
      }
      ref.read(lockProvider.notifier).unlock();
      await settings.completeOnboarding();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_step == _Step.intro) {
      return _IntroPager(onDone: () => _go(_Step.language));
    }
    final l = AppLocalizations.of(context);
    final stepCount = _Step.values.length - 1;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _saving ? null : _back),
        title: Text(switch (_step) {
          _Step.language => l.setupLanguageTitle,
          _Step.currency => l.setupCurrencyTitle,
          _Step.account => l.setupAccountTitle,
          _Step.appearance => l.setupAppearanceTitle,
          _Step.lock => l.setupLockTitle,
          _Step.intro => '',
        }),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _step.index / stepCount),
        ),
      ),
      body: SafeArea(
        child: ReadableWidth(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(key: ValueKey(_step), child: _body(l)),
          ),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l) {
    final settings = ref.watch(settingsProvider);
    switch (_step) {
      case _Step.intro:
        return const SizedBox.shrink();
      case _Step.language:
        return _StepLayout(
          onNext: _next,
          nextLabel: l.commonNext,
          children: [
            for (final (code, label) in [('ar', l.languageArabic), ('en', l.languageEnglish)])
              _ChoiceTile(
                label: label,
                selected: settings.languageCode == code,
                onTap: () => ref.read(settingsProvider.notifier).setLanguage(code),
              ),
          ],
        );
      case _Step.currency:
        final arabic = settings.languageCode == 'ar';
        return _StepLayout(
          onNext: _next,
          nextLabel: l.commonNext,
          description: l.setupCurrencyBody,
          children: [
            for (final currency in Currencies.all)
              _ChoiceTile(
                label: '${arabic ? currency.nameAr : currency.nameEn} (${currency.code})',
                selected: _currency == currency,
                onTap: () => setState(() => _currency = currency),
              ),
          ],
        );
      case _Step.account:
        return Form(
          key: _accountForm,
          child: _StepLayout(
            onNext: _next,
            nextLabel: l.commonNext,
            description: l.setupAccountBody,
            children: [
              TextFormField(
                key: const ValueKey('account-name'),
                controller: _accountName,
                decoration: InputDecoration(labelText: l.accountName, hintText: l.accountNameHint),
                textInputAction: TextInputAction.next,
                maxLength: 60,
                validator: (v) => (v == null || v.trim().isEmpty) ? l.commonRequired : null,
              ),
              const SizedBox(height: Space.md),
              Text(l.accountType, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final type in AccountType.values)
                    ChoiceChip(
                      avatar: Icon(type.icon, size: 18),
                      label: Text(type.label(l)),
                      selected: _accountType == type,
                      onSelected: (_) => setState(() => _accountType = type),
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              TextFormField(
                key: const ValueKey('opening-balance'),
                controller: _openingBalance,
                decoration: InputDecoration(labelText: l.openingBalance, suffixText: _currency.code),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textDirection: TextDirection.ltr,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  try {
                    Money.parse(v, _currency);
                    return null;
                  } on InvalidAmountException {
                    return l.commonInvalidAmount;
                  }
                },
              ),
            ],
          ),
        );
      case _Step.appearance:
        return _StepLayout(
          onNext: _next,
          nextLabel: l.commonNext,
          children: [
            for (final (mode, label) in [
              (ThemeMode.system, l.themeSystem),
              (ThemeMode.light, l.themeLight),
              (ThemeMode.dark, l.themeDark),
            ])
              _ChoiceTile(
                label: label,
                selected: settings.themeMode == mode,
                onTap: () => ref.read(settingsProvider.notifier).setThemeMode(mode),
              ),
          ],
        );
      case _Step.lock:
        return _LockSetup(saving: _saving, onDone: _finish);
    }
  }
}

class _StepLayout extends StatelessWidget {
  const _StepLayout({required this.children, required this.onNext, required this.nextLabel, this.description});

  final List<Widget> children;
  final VoidCallback onNext;
  final String nextLabel;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Space.xl),
            children: [
              if (description != null) ...[
                Text(description!, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: Space.xl),
              ],
              ...children,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
          child: FilledButton(onPressed: onNext, child: Text(nextLabel)),
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: ListTile(
        title: Text(label),
        selected: selected,
        tileColor: scheme.surface,
        selectedTileColor: scheme.primary.withValues(alpha: 0.08),
        trailing: Icon(
          selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _IntroPager extends StatefulWidget {
  const _IntroPager({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_IntroPager> createState() => _IntroPagerState();
}

class _IntroPagerState extends State<_IntroPager> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pages = [
      (Icons.account_balance_wallet_rounded, l.introTitle1, l.introBody1),
      (Icons.event_available_rounded, l.introTitle2, l.introBody2),
      (Icons.shield_rounded, l.introTitle3, l.introBody3),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: ReadableWidth(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: widget.onDone, child: Text(l.commonSkip)),
              ),
              const MizanLogo(size: 64),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) {
                    final (icon, title, body) = pages[i];
                    return Padding(
                      padding: const EdgeInsets.all(Space.xxl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 72, color: theme.colorScheme.primary),
                          const SizedBox(height: Space.xl),
                          Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                          const SizedBox(height: Space.md),
                          Text(
                            body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.all(Space.xs),
                      width: i == _page ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(Space.xl),
                child: FilledButton(
                  key: const ValueKey('intro-next'),
                  onPressed: last
                      ? widget.onDone
                      : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          ),
                  child: Text(last ? l.introStart : l.commonNext),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Choose PIN length, enter it twice, optionally enable biometrics.
class _LockSetup extends ConsumerStatefulWidget {
  const _LockSetup({required this.saving, required this.onDone});

  final bool saving;
  final Future<void> Function({String? pin, int? pinLength, bool biometrics}) onDone;

  @override
  ConsumerState<_LockSetup> createState() => _LockSetupState();
}

class _LockSetupState extends ConsumerState<_LockSetup> {
  final _pad = GlobalKey<PinPadState>();
  int _length = 6;
  String? _first;
  String? _error;
  bool _biometrics = false;
  bool _biometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    ref.read(servicesProvider).biometrics.isAvailable().then((available) {
      if (mounted) setState(() => _biometricsAvailable = available);
    });
  }

  void _onPin(String pin) {
    final l = AppLocalizations.of(context);
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      _pad.currentState?.clear();
      return;
    }
    if (_first != pin) {
      setState(() {
        _first = null;
        _error = l.pinMismatch;
      });
      _pad.currentState?.clear();
      return;
    }
    widget.onDone(pin: pin, pinLength: _length, biometrics: _biometrics);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(Space.xl),
      children: [
        Text(l.setupLockBody, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: Space.lg),
        Center(
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 4, label: Text(l.pinLength4)),
              ButtonSegment(value: 6, label: Text(l.pinLength6)),
            ],
            selected: {_length},
            onSelectionChanged: widget.saving
                ? null
                : (s) => setState(() {
                      _length = s.first;
                      _first = null;
                      _error = null;
                    }),
          ),
        ),
        if (_biometricsAvailable)
          SwitchListTile(
            value: _biometrics,
            onChanged: widget.saving ? null : (v) => setState(() => _biometrics = v),
            title: Text(l.useBiometrics),
          ),
        const SizedBox(height: Space.lg),
        Center(
          child: PinPad(
            key: _pad,
            length: _length,
            title: _first == null ? l.pinEnter : l.pinConfirm,
            errorText: _error,
            enabled: !widget.saving,
            onCompleted: _onPin,
          ),
        ),
        const SizedBox(height: Space.lg),
        TextButton(
          key: const ValueKey('lock-skip'),
          onPressed: widget.saving ? null : () => widget.onDone(),
          child: Text(l.setupLockSkip),
        ),
      ],
    );
  }
}
