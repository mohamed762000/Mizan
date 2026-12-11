import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/insights_providers.dart';
import '../../app/providers.dart';
import '../../data/cloud/cloud.dart';
import '../../data/models.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

const aiEnabledKey = 'ai.enabled';

String _ymd(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
String _amt(Money m) => m.toFixedString();

/// The minimum, aggregated facts sent with a question (PRD §11): totals and
/// category names only. No account names, card digits, receipts or SMS.
Map<String, Object?> advisorFacts(
  Insights i,
  String Function(String id) categoryName,
) => {
  'currency': i.base.code,
  'current_period': {
    'from': _ymd(i.period.start),
    'to': _ymd(i.period.end.subtract(const Duration(days: 1))),
    'spent_so_far': _amt(i.monthEnd.spentSoFar),
    'expected_spending_by_end_estimate': _amt(i.monthEnd.expected),
    'spending_by_category': {
      for (final e in i.currentByCategory.entries)
        categoryName(e.key): _amt(Money(e.value, i.base)),
    },
  },
  'past_months': [
    for (final m in i.history)
      {
        'month_start': _ymd(m.start),
        'income': _amt(Money(m.income, i.base)),
        'expenses': _amt(Money(m.expenses, i.base)),
      },
  ],
  'liquid_balance_base_currency': _amt(i.liquid),
  if (i.health != null)
    'health_score': {
      'score': i.health!.score,
      'factors': {
        for (final f in i.health!.factors)
          f.key: {'points': f.points, 'max': f.max, 'value': f.value},
      },
    },
  if (i.scenarios != null)
    'monthly_net_estimates': {
      'optimistic': _amt(i.scenarios!.monthlyOptimistic),
      'middle': _amt(i.scenarios!.monthlyMiddle),
      'conservative': _amt(i.scenarios!.monthlyConservative),
    },
  'categories_above_usual': [
    for (final s in i.spikes)
      {
        'category': categoryName(s.$1),
        'this_period': _amt(s.$2),
        'usual': _amt(s.$3),
      },
  ],
};

class AdvisorScreen extends ConsumerWidget {
  const AdvisorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(insightsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.advisorTitle)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: EmptyHint(l.commonError)),
        data: (i) => _Body(i),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.i);
  final Insights i;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    String cat(String id) => findCategory(categories, id)?.name(lang) ?? id;
    String m(Money v) => moneyLabel(context, v, hidden: hidden);
    final h = i.health;

    String factorText(HealthFactor f) => switch (f.key) {
      'savings' => l.healthFactorSavings(f.value),
      'emergency' => l.healthFactorEmergency((f.value / 10).toStringAsFixed(1)),
      'debt' => l.healthFactorDebt(f.value),
      _ => l.healthFactorBudget(f.value),
    };
    String tip(String key) => switch (key) {
      'savings' => l.healthTipSavings,
      'emergency' => l.healthTipEmergency,
      'debt' => l.healthTipDebt,
      _ => l.healthTipBudget,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
      children: [
        EmptyHint(l.advisorLocalNote),
        const SizedBox(height: Space.sm),
        SectionCard(
          icon: Icons.favorite_rounded,
          title: l.healthTitle,
          child: h == null
              ? EmptyHint(l.advisorNeedData(minMonthsForForecast))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.healthOutOf(h.score),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (i.previousHealth != null)
                      Text(l.healthVsLast(i.previousHealth!.score)),
                    const SizedBox(height: Space.sm),
                    for (final f in h.factors) ...[
                      Text(factorText(f)),
                      LinearProgressIndicator(value: f.points / f.max),
                      Text(
                        l.healthPoints(f.points, f.max),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: Space.xs),
                    ],
                    if (h.weakest != null)
                      Text(
                        tip(h.weakest!.key),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(l.healthFormula),
                      children: [Text(l.healthFormulaText)],
                    ),
                  ],
                ),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.calendar_month_rounded,
          title: l.forecastMonthEnd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '≈ ${m(i.monthEnd.expected)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(l.forecastSoFar(m(i.monthEnd.spentSoFar))),
              EmptyHint(
                i.monthEnd.basis == 'history'
                    ? l.forecastBasisHistory
                    : l.forecastBasisPace,
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.timeline_rounded,
          title: l.forecastScenarios,
          child: i.scenarios == null
              ? EmptyHint(l.advisorNeedData(minMonthsForForecast))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.forecastMonthly(m(i.scenarios!.monthlyMiddle))),
                    const SizedBox(height: Space.xs),
                    Table(
                      columnWidths: const {0: IntrinsicColumnWidth()},
                      children: [
                        TableRow(
                          children: [
                            const SizedBox(),
                            for (final t in [
                              l.forecastConservative,
                              l.forecastMiddle,
                              l.forecastOptimistic,
                            ])
                              Text(
                                t,
                                style: Theme.of(context).textTheme.labelSmall,
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                        for (final p in i.scenarios!.points)
                          TableRow(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Text(l.forecastMonths(p.months)),
                              ),
                              for (final v in [
                                p.conservative,
                                p.middle,
                                p.optimistic,
                              ])
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    m(v),
                                    textDirection: TextDirection.ltr,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    EmptyHint(l.forecastAssumptions(i.scenarios!.monthsOfData)),
                  ],
                ),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.battery_alert_rounded,
          title: l.depletionTitle,
          child: i.depletion.isEmpty
              ? EmptyHint(l.depletionNone)
              : Column(
                  children: [
                    for (final (a, days) in i.depletion)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(a.name),
                        subtitle: Text(l.depletionDays(days)),
                      ),
                  ],
                ),
        ),
        if (i.spikes.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          SectionCard(
            icon: Icons.trending_up_rounded,
            title: l.spikesTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in i.spikes)
                  Text(l.spikesLine(cat(s.$1), m(s.$2), m(s.$3))),
              ],
            ),
          ),
        ],
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.rule_rounded,
          title: l.reviewTitle,
          child: i.review.isEmpty
              ? EmptyHint(l.reviewNothing)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final f in i.review)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(switch (f.kind) {
                          'duplicate' => Icons.copy_all_rounded,
                          'unusual' => Icons.priority_high_rounded,
                          _ => Icons.label_off_rounded,
                        }),
                        title: Text(switch (f.kind) {
                          'duplicate' => l.reviewDuplicate,
                          'unusual' => l.reviewUnusual,
                          _ => l.reviewUncategorized(
                            f.lines.map((x) => x.txId).toSet().length,
                          ),
                        }),
                        subtitle: f.kind == 'uncategorized'
                            ? null
                            : Text(
                                '${formatDate(context, f.lines.first.date)} · ${m(f.lines.first.base)}${f.lines.first.payee == null ? '' : ' · ${f.lines.first.payee}'}',
                              ),
                        onTap: () => context.push('/tx/${f.lines.first.txId}'),
                      ),
                    EmptyHint(l.reviewHint),
                  ],
                ),
        ),
        const SizedBox(height: Space.md),
        _AskAi(facts: advisorFacts(i, cat)),
      ],
    );
  }
}

class _AskAi extends ConsumerStatefulWidget {
  const _AskAi({required this.facts});
  final Map<String, Object?> facts;

  @override
  ConsumerState<_AskAi> createState() => _AskAiState();
}

class _AskAiState extends ConsumerState<_AskAi> {
  final _q = TextEditingController();
  bool? _enabled;
  bool _busy = false;
  String? _answer;
  String? _error;
  int? _left;

  @override
  void initState() {
    super.initState();
    ref.read(servicesProvider).settings.readAll().then((s) {
      if (mounted) setState(() => _enabled = s[aiEnabledKey] == 'true');
    });
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _setEnabled(bool v) async {
    await ref
        .read(servicesProvider)
        .settings
        .write(aiEnabledKey, v ? 'true' : 'false');
    setState(() => _enabled = v);
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final question = _q.text.trim();
    if (question.isEmpty) return;
    final payload = const JsonEncoder.withIndent('  ')
        .convert({'question': question, 'facts': widget.facts});
    // The user sees exactly what will be sent, and approves it (PRD §11).
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (sheet, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(Space.lg),
          children: [
            Text(l.aiPreview, style: Theme.of(sheet).textTheme.titleLarge),
            EmptyHint(l.aiPrivacy),
            const SizedBox(height: Space.sm),
            SelectableText(
              payload,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            const SizedBox(height: Space.md),
            FilledButton(
              key: const ValueKey('ai-confirm-send'),
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(l.aiSend),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheet, false),
              child: Text(l.commonCancel),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _answer = null;
    });
    try {
      final r = await Cloud.instance.ask(
        question: question,
        facts: widget.facts,
        language: Localizations.localeOf(context).languageCode,
      );
      if (mounted) {
        setState(() {
          _answer = r.answer;
          _left = r.left;
        });
      }
    } on CloudException catch (e) {
      if (mounted) {
        setState(
          () => _error = switch (e.error) {
            CloudError.notConfigured => l.aiNotConfigured,
            CloudError.offline || CloudError.unauthorized => l.aiOffline,
            CloudError.dailyLimit => l.aiDailyLimit,
            CloudError.busy => l.aiBusy,
            CloudError.refused => l.aiRefused,
            CloudError.failed => l.aiFailed,
          },
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final enabled = _enabled ?? false;
    return SectionCard(
      icon: Icons.auto_awesome_rounded,
      title: l.aiTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            key: const ValueKey('ai-enable'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.aiEnable),
            value: enabled,
            onChanged: _enabled == null ? null : _setEnabled,
          ),
          EmptyHint(enabled ? l.aiPrivacy : l.aiOff),
          if (enabled) ...[
            const SizedBox(height: Space.sm),
            TextField(
              key: const ValueKey('ai-question'),
              controller: _q,
              maxLength: 600,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(hintText: l.aiQuestionHint),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _send,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.visibility_rounded),
              label: Text(l.aiPreview),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_answer != null) ...[
              const SizedBox(height: Space.sm),
              SelectableText(_answer!),
              const SizedBox(height: Space.xs),
              EmptyHint(l.aiAnswerNote),
            ],
            if (_left != null)
              Text(
                l.aiLeft(_left!),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ],
      ),
    );
  }
}
