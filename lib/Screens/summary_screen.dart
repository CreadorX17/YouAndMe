import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/pet_switcher.dart';
import '../Widgets/charts.dart';
import '../Widgets/mood_calendar.dart';
import '../l10n/l10n_x.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});
  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  int days = 7; // 7, 30 o 0 = todo (se usa 90 para las series)

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final pet = app.focusPet;
    final unit = context.unit;
    if (pet == null) return Scaffold(appBar: AppBar(title: Text(l.summaryTitle)), body: Center(child: Text(l.homeNoPets)));

    final span = days == 0 ? 90 : days;
    final since = days == 0 ? null : DateTime.now().subtract(Duration(days: days));
    final bal = app.balanceSeries(pet.id, span);
    final comp = app.complianceSeries(pet.id, span > 14 ? 14 : span);
    final cats = app.earnedByCategory(pet.id, since: since);
    final colors = [
      context.scheme.primary,
      context.tones.mint.fg,
      context.tones.pink.fg,
      context.tones.peach.fg,
      context.tones.yellow.fg,
      context.scheme.tertiary,
      context.scheme.secondary,
      context.scheme.outline,
    ];
    final catEntries = cats.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final offered = app.extrasOffered(pet.id, span);

    Widget kpi(String label, String value) => Expanded(
          child: Card(
            margin: const EdgeInsets.all(4),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: context.text.labelMedium),
                const SizedBox(height: 4),
                FittedBox(child: Text(value, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
              ]),
            ),
          ),
        );

    final today = DateTime.now();
    final labels = [
      for (var i = comp.length - 1; i >= 0; i--) weekdayLetter(l, today.subtract(Duration(days: i)).weekday),
    ];

    final wide = pageWidth(context) >= 1000;
    final balanceCard =
        _ChartCard(
          title: l.chartBalance,
          child: bal.every((v) => v == 0)
              ? Text(l.summaryNoData)
              : LineChart(values: bal, semanticsLabel: l.semBalanceChart(pet.display, bal.first, bal.last)),
        );
    final complianceCard =
        _ChartCard(
          title: l.chartCompliance,
          child: comp.every((v) => v == null)
              ? Text(l.summaryNoData)
              : BarChart(values: comp, labels: labels, semanticsLabel: l.semBarsChart),
        );
    final moodCard =
        _ChartCard(title: l.chartMoodCalendar, child: MoodCalendar(memberId: pet.id));
    final categoriesCard =
        _ChartCard(
          title: l.chartCategories,
          child: catEntries.isEmpty
              ? Text(l.summaryNoData)
              : Row(children: [
                  DonutChart(
                    semanticsLabel: l.semDonutChart,
                    slices: [for (var i = 0; i < catEntries.length; i++) DonutSlice(catEntries[i].value.toDouble(), colors[i % colors.length])],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (var i = 0; i < catEntries.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[i % colors.length], shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(categoryLabel(l, catEntries[i].key))),
                            Text('${catEntries[i].value}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ]),
                        ),
                    ]),
                  ),
                ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.summaryWho(pet.display)), actions: const [PetSwitcher()]),
      body: ListView(padding: pagePad(context, h: 12, bottom: 24, max: pageWide), children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 7, label: Text(l.periodWeek)),
              ButtonSegment(value: 30, label: Text(l.periodMonth)),
              ButtonSegment(value: 0, label: Text(l.periodAll)),
            ],
            selected: {days},
            onSelectionChanged: (s) => setState(() => days = s.first),
          ),
        ),
        if (wide) ...[
          Row(children: [
            kpi(l.kpiBalance, l.ptsAmount(app.balance(pet.id), unit)),
            kpi(l.kpiEarned, l.ptsAmount(app.earned(pet.id, since: since), unit)),
            kpi(l.kpiPenalized, l.ptsAmount(app.penalized(pet.id, since: since), unit)),
            kpi(l.kpiExtras, l.kpiExtrasValue(app.extrasDone(pet.id, since: since), offered)),
          ]),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: balanceCard),
            Expanded(child: complianceCard),
          ]),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: moodCard),
            Expanded(child: categoriesCard),
          ]),
        ] else ...[
          Row(children: [
          kpi(l.kpiBalance, l.ptsAmount(app.balance(pet.id), unit)),
          kpi(l.kpiEarned, l.ptsAmount(app.earned(pet.id, since: since), unit)),
        ]),
          Row(children: [
          kpi(l.kpiPenalized, l.ptsAmount(app.penalized(pet.id, since: since), unit)),
          kpi(l.kpiExtras, l.kpiExtrasValue(app.extrasDone(pet.id, since: since), offered)),
        ]),
          balanceCard,
          complianceCard,
          moodCard,
          categoriesCard,
        ],
      ]),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            child,
          ]),
        ),
      );
}
