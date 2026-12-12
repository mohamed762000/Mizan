import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/planning_providers.dart';
import '../../app/providers.dart';
import '../../data/export/report_export.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../data/repositories/reports_repository.dart';
import '../../design/filters.dart';
import '../../design/formats.dart';
import '../../design/money_text.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../transactions/tx_ui.dart';

/// Everything one report screen shows, computed from local data only.
class ReportData {
  const ReportData({
    required this.current,
    required this.previous,
    required this.buckets,
    required this.trend,
    required this.lines,
  });
  final PeriodReport current;
  final PeriodReport previous;
  final List<Bucket> buckets;
  final List<(DateTime, Money)> trend;
  final List<ReportLine> lines;
}

typedef ReportQuery = ({DateRange range, ReportFilter filter});

final reportRangeProvider = NotifierProvider<_RangeController, (ReportRange, DateRange)>(_RangeController.new);

class _RangeController extends Notifier<(ReportRange, DateRange)> {
  @override
  (ReportRange, DateRange) build() {
    final start = ref.watch(settingsProvider.select((s) => s.monthStartDay));
    return (ReportRange.month, DateRange.of(ReportRange.month, DateTime.now(), monthStartDay: start));
  }

  void preset(ReportRange r) {
    final start = ref.read(settingsProvider).monthStartDay;
    state = (r, DateRange.of(r, DateTime.now(), monthStartDay: start));
  }

  void custom(DateRange range) => state = (ReportRange.custom, range);

  void shift(int direction) {
    final (kind, range) = state;
    if (direction < 0) {
      state = (kind, range.previous());
    } else {
      final start = ref.read(settingsProvider).monthStartDay;
      state = (
        kind,
        kind == ReportRange.custom
            ? DateRange(range.end, range.end.add(Duration(days: range.days)))
            : DateRange.of(kind, range.end, monthStartDay: start),
      );
    }
  }
}

final reportFilterProvider = NotifierProvider<_FilterController, ReportFilter>(_FilterController.new);

class _FilterController extends Notifier<ReportFilter> {
  @override
  ReportFilter build() => const ReportFilter();
  void set(ReportFilter f) => state = f;
}

final reportDataProvider = FutureProvider.autoDispose<ReportData>((ref) async {
  final services = ref.watch(servicesProvider);
  final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
  final (_, range) = ref.watch(reportRangeProvider);
  final filter = ref.watch(reportFilterProvider);
  // Recompute when transactions change.
  ref.watch(txListProvider);
  final prev = range.previous();
  final lines = await services.reports.lines(DateRange(prev.start, range.end), base, filter: filter);
  final (opening, daily) = await services.reports.balanceDeltas(range, base, accountIds: filter.accountIds);
  return ReportData(
    current: PeriodReport(range, lines, base),
    previous: PeriodReport(prev, lines, base),
    buckets: bucketize(range, lines, base, monthly: range.days > 62),
    trend: balanceTrend(range, opening, daily),
    lines: [for (final l in lines) if (!l.date.isBefore(range.start)) l],
  );
});

const templatesKey = 'reports.templates';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (kind, range) = ref.watch(reportRangeProvider);
    final filter = ref.watch(reportFilterProvider);
    final data = ref.watch(reportDataProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.reportsTitle),
        actions: [
          IconButton(
            key: const ValueKey('report-filters'),
            tooltip: l.reportFilters,
            icon: Badge(isLabelVisible: !filter.isEmpty, child: const Icon(Icons.tune_rounded)),
            onPressed: () => showReportBuilder(context, ref),
          ),
          IconButton(
            key: const ValueKey('report-export'),
            tooltip: l.exportTitle,
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: data.value == null ? null : () => _export(context, ref, data.value!),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 96),
        children: [
          FilterPill<ReportRange>(
            key: const ValueKey('report-range'),
            icon: Icons.date_range_rounded,
            label: switch (kind) {
              ReportRange.day => l.rangeDay,
              ReportRange.week => l.rangeWeek,
              ReportRange.month => l.rangeMonth,
              ReportRange.year => l.rangeYear,
              ReportRange.custom => l.rangeCustom,
            },
            active: true,
            tooltip: l.txPeriod,
            options: [
              (ReportRange.day, l.rangeDay),
              (ReportRange.week, l.rangeWeek),
              (ReportRange.month, l.rangeMonth),
              (ReportRange.year, l.rangeYear),
              (ReportRange.custom, l.rangeCustom),
            ],
            selected: kind,
            onSelected: (r) async {
              if (r != ReportRange.custom) return ref.read(reportRangeProvider.notifier).preset(r);
              final now = DateTime.now();
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(now.year - 20),
                lastDate: DateTime(now.year + 5),
                initialDateRange: DateTimeRange(start: range.start, end: range.end.subtract(const Duration(days: 1))),
              );
              if (picked != null) {
                ref.read(reportRangeProvider.notifier).custom(
                      DateRange(picked.start, DateTime(picked.end.year, picked.end.month, picked.end.day + 1)),
                    );
              }
            },
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => ref.read(reportRangeProvider.notifier).shift(Directionality.of(context) == TextDirection.rtl ? 1 : -1),
              ),
              Expanded(
                child: Text(
                  '${formatDate(context, range.start)} – ${formatDate(context, range.end.subtract(const Duration(days: 1)))}',
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => ref.read(reportRangeProvider.notifier).shift(Directionality.of(context) == TextDirection.rtl ? -1 : 1),
              ),
            ],
          ),
          if (!filter.isEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: InputChip(
                label: Text(l.reportFiltered),
                onDeleted: () => ref.read(reportFilterProvider.notifier).set(const ReportFilter()),
              ),
            ),
          const SizedBox(height: Space.sm),
          data.when(
            loading: () => const Padding(padding: EdgeInsets.all(Space.xl), child: Center(child: CircularProgressIndicator())),
            error: (_, _) => EmptyHint(l.commonError),
            data: (d) => _ReportBody(data: d),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref, ReportData d) async {
    final l = AppLocalizations.of(context);
    final format = await showModalBottomSheet<ExportFormat>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(padding: const EdgeInsets.all(Space.md), child: EmptyHint(l.exportHint)),
            ListTile(leading: const Icon(Icons.picture_as_pdf_rounded), title: Text(l.exportPdf), onTap: () => Navigator.pop(sheet, ExportFormat.pdf)),
            ListTile(leading: const Icon(Icons.grid_on_rounded), title: Text(l.exportExcel), onTap: () => Navigator.pop(sheet, ExportFormat.xlsx)),
            ListTile(leading: const Icon(Icons.description_rounded), title: Text(l.exportCsv), onTap: () => Navigator.pop(sheet, ExportFormat.csv)),
          ],
        )),
      ),
    );
    if (format == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final doc = buildReportDocument(context, ref, d);
      final bytes = await ReportExporter.bytes(doc, format);
      final r = d.current.range;
      await ReportExporter.share(bytes, 'mizan-report-${r.start.year}-${r.start.month}-${r.start.day}', format);
    } catch (e) {
      debugPrint('MIZAN export: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.exportFailed)));
    }
  }
}

/// Localized, formatted report for export.
ReportDocument buildReportDocument(BuildContext context, WidgetRef ref, ReportData d) {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final base = ref.read(settingsProvider).baseCurrency;
  final categories = ref.read(categoriesProvider).value ?? const <Category>[];
  String m(Money v) => moneyLabel(context, v);
  String cat(String? id) => id == null ? '' : findCategory(categories, id)?.name(lang) ?? id;
  final r = d.current;
  final sorted = [...d.lines]..sort((a, b) => a.date.compareTo(b.date));
  return ReportDocument(
    title: '${l.reportsTitle} · MIZAN',
    subtitle: '${formatDate(context, r.range.start)} – ${formatDate(context, r.range.end.subtract(const Duration(days: 1)))}',
    rtl: lang == 'ar',
    summary: [
      (l.reportIncome, m(r.income)),
      (l.reportExpenses, m(r.expenses)),
      (l.reportNet, m(r.net)),
      if (r.savingsRate != null) (l.reportSavingsRate(r.savingsRate!), ''),
    ],
    sections: [
      (l.reportTopCategories, [for (final x in r.topCategories.take(10)) ('${cat(x.key)} (${x.share}%)', m(x.amount))]),
      (l.reportTopPayees, [for (final x in r.topPayees.take(10)) ('${x.key} (${x.share}%)', m(x.amount))]),
    ],
    table: [
      [l.exportColDate, l.exportColType, l.exportColCategory, l.exportColDescription, l.exportColAmount(base.code)],
      for (final x in sorted)
        [
          '${x.date.year}-${'${x.date.month}'.padLeft(2, '0')}-${'${x.date.day}'.padLeft(2, '0')}',
          x.kind.label(l),
          cat(x.categoryId),
          x.payee ?? '',
          // Numbers stay numbers in Excel; exact from minor units.
          num.parse(x.base.toDecimal().toString()) * (x.kind == TxKind.income ? 1 : -1),
        ],
    ],
  );
}

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.data});
  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final base = ref.watch(settingsProvider.select((s) => s.baseCurrency));
    String m(Money v) => moneyLabel(context, v, hidden: hidden);
    final r = data.current;
    final change = percentChange(data.previous.expenses, r.expenses);
    final debts = ref.watch(debtsProvider).value ?? const <Debt>[];
    Money owe = Money.zero(base), owed = Money.zero(base);
    for (final d in debts) {
      if (d.closed || d.total.currency != base) continue;
      if (d.direction == DebtDirection.payable) {
        owe += d.remaining;
      } else {
        owed += d.remaining;
      }
    }
    Widget ranked(List<Ranked> items, String Function(String) name) => items.isEmpty
        ? EmptyHint(l.reportEmpty)
        : Column(
            children: [
              for (final x in items.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(name(x.key), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: Space.sm),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text('${m(x.amount)} · ${x.share}%', textDirection: TextDirection.ltr),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      LinearProgressIndicator(value: x.share / 100),
                    ],
                  ),
                ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _Figure(l.reportIncome, m(r.income), txColor(TxKind.income, theme))),
                    Expanded(child: _Figure(l.reportExpenses, m(r.expenses), txColor(TxKind.expense, theme))),
                    Expanded(child: _Figure(l.reportNet, m(r.net), theme.colorScheme.onSurface)),
                  ],
                ),
                const SizedBox(height: Space.sm),
                if (r.savingsRate != null) Text(l.reportSavingsRate(r.savingsRate!)),
                EmptyHint(change == null ? l.reportNoPrevious : l.reportVsPrevious(change > 0 ? '+$change' : '$change')),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.bar_chart_rounded,
          title: l.reportChart,
          child: SizedBox(height: 160, child: _Bars(buckets: data.buckets)),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.category_rounded,
          title: l.reportTopCategories,
          child: ranked(r.topCategories, (id) => findCategory(categories, id)?.name(lang) ?? id),
        ),
        const SizedBox(height: Space.md),
        SectionCard(icon: Icons.storefront_rounded, title: l.reportTopPayees, child: ranked(r.topPayees, (k) => k)),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.payments_rounded,
          title: l.reportIncomeSources,
          child: ranked(r.incomeCategories, (id) => findCategory(categories, id)?.name(lang) ?? id),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.show_chart_rounded,
          title: l.reportBalanceTrend,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 120, child: _Trend(points: data.trend)),
              if (data.trend.isNotEmpty) Text(m(data.trend.last.$2)),
              EmptyHint(l.reportBalanceHint),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        SectionCard(
          icon: Icons.handshake_rounded,
          title: l.reportCommitments,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.reportOwe(m(owe))),
              Text(l.reportOwed(m(owed))),
              Text(l.reportUpcoming(m(ref.watch(upcoming30Provider)))),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, textDirection: TextDirection.ltr, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      );
}

/// Income (green) and expense (red) bars per bucket.
class _Bars extends StatelessWidget {
  const _Bars({required this.buckets});
  final List<Bucket> buckets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var max = 1;
    for (final b in buckets) {
      if (b.income.minor > max) max = b.income.minor;
      if (b.expenses.minor > max) max = b.expenses.minor;
    }
    return Semantics(
      label: AppLocalizations.of(context).reportChart,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = buckets.isEmpty ? 0.0 : c.maxWidth / buckets.length;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            textDirection: TextDirection.ltr,
            children: [
              for (final b in buckets)
                SizedBox(
                  width: w,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (v, color) in [
                        (b.income.minor, txColor(TxKind.income, theme)),
                        (b.expenses.minor, txColor(TxKind.expense, theme)),
                      ])
                        Container(
                          width: (w / 2 - 1).clamp(1.0, 14.0),
                          height: (c.maxHeight * (v.clamp(0, max) / max)).clamp(0.0, c.maxHeight),
                          decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.points});
  final List<(DateTime, Money)> points;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _TrendPainter(points.map((p) => p.$2.minor).toList(), Theme.of(context).colorScheme.primary),
        size: Size.infinite,
      );
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.values, this.color);
  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1 : hi - lo;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - size.height * (values[i] - lo) / span;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.values != values || old.color != color;
}

/// The report builder (PRD §14): accounts, categories, types, templates.
Future<void> showReportBuilder(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final services = ref.read(servicesProvider);
  final accounts = ref.read(allAccountsProvider).value ?? const <Account>[];
  final categories = (ref.read(categoriesProvider).value ?? const <Category>[]).where((c) => !c.archived).toList();
  var f = ref.read(reportFilterProvider);
  final raw = (await services.settings.readAll())[templatesKey];
  final templates = <String, ReportFilter>{
    if (raw != null && raw.isNotEmpty)
      for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries) e.key: ReportFilter.fromJson(e.value as Map<String, Object?>),
  };
  if (!context.mounted) return;
  Set<T> toggle<T>(Set<T> s, T v) => s.contains(v) ? ({...s}..remove(v)) : {...s, v};
  await showModalBottomSheet<void>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (sheet, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(Space.lg),
          children: [
            Text(l.reportFilters, style: Theme.of(sheet).textTheme.titleLarge),
            if (templates.isNotEmpty) ...[
              const SizedBox(height: Space.md),
              Text(l.reportTemplates, style: Theme.of(sheet).textTheme.titleSmall),
              Wrap(
                spacing: Space.xs,
                children: [
                  for (final e in templates.entries)
                    ActionChip(label: Text(e.key), onPressed: () => setState(() => f = e.value)),
                ],
              ),
            ],
            const SizedBox(height: Space.md),
            Text(l.reportKinds, style: Theme.of(sheet).textTheme.titleSmall),
            Wrap(
              spacing: Space.xs,
              children: [
                for (final k in const [TxKind.expense, TxKind.income, TxKind.refund])
                  FilterChip(label: Text(k.label(l)), selected: f.kinds.contains(k), onSelected: (_) => setState(() {
                    f = ReportFilter(accountIds: f.accountIds, categoryIds: f.categoryIds, kinds: toggle(f.kinds, k));
                  })),
              ],
            ),
            const SizedBox(height: Space.md),
            Text(l.reportAccounts, style: Theme.of(sheet).textTheme.titleSmall),
            Wrap(
              spacing: Space.xs,
              children: [
                for (final a in accounts)
                  FilterChip(label: Text(a.name), selected: f.accountIds.contains(a.id), onSelected: (_) => setState(() {
                    f = ReportFilter(accountIds: toggle(f.accountIds, a.id), categoryIds: f.categoryIds, kinds: f.kinds);
                  })),
              ],
            ),
            const SizedBox(height: Space.md),
            Text(l.reportCategories, style: Theme.of(sheet).textTheme.titleSmall),
            Wrap(
              spacing: Space.xs,
              children: [
                for (final c in categories)
                  FilterChip(label: Text(c.name(lang)), selected: f.categoryIds.contains(c.id), onSelected: (_) => setState(() {
                    f = ReportFilter(accountIds: f.accountIds, categoryIds: toggle(f.categoryIds, c.id), kinds: f.kinds);
                  })),
              ],
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              key: const ValueKey('report-apply'),
              onPressed: () {
                ref.read(reportFilterProvider.notifier).set(f);
                Navigator.pop(sheet);
              },
              child: Text(l.reportApply),
            ),
            TextButton(
              onPressed: () => setState(() => f = const ReportFilter()),
              child: Text(l.reportClear),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.bookmark_add_rounded),
              label: Text(l.reportSaveTemplate),
              onPressed: () async {
                final name = TextEditingController();
                final ok = await showDialog<bool>(
                  context: sheet,
                  builder: (d) => AlertDialog(
                    content: TextField(controller: name, autofocus: true, decoration: InputDecoration(labelText: l.reportTemplateName)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
                      FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.commonSave)),
                    ],
                  ),
                );
                if (ok != true || name.text.trim().isEmpty) return;
                templates[name.text.trim()] = f;
                await services.settings.write(templatesKey, jsonEncode({for (final e in templates.entries) e.key: e.value.toJson()}));
                setState(() {});
              },
            ),
          ],
        ),
      ),
    ),
  );
}
