import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/insights_providers.dart';
import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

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
      ],
    );
  }
}
