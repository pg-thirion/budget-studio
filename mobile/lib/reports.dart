import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'workspace.dart';

final _currency = NumberFormat.currency(
  locale: 'en_ZA',
  name: 'ZAR',
  symbol: 'R',
);
String zar(int value) => _currency.format(value / 100);
String monthName(String key) {
  final date = DateTime.tryParse('$key-01');
  return date == null ? key : DateFormat('MMMM yyyy').format(date);
}

String dayName(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? value : DateFormat('d MMM yyyy').format(date);
}

const _palette = [
  Color(0xff6180b3),
  Color(0xff37a392),
  Color(0xffbf985e),
  Color(0xff7665b1),
  Color(0xffd68c7e),
  Color(0xff8593a5),
];

class LedgerCard extends StatelessWidget {
  const LedgerCard({
    super.key,
    required this.title,
    required this.children,
    this.action,
  });

  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {super.key});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              zar(amount),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: amount < 0 ? Theme.of(context).colorScheme.error : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.value,
    required this.label,
    this.color,
  });

  final double value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 7,
        borderRadius: BorderRadius.circular(8),
        color: color,
        semanticsLabel: label,
      ),
    );
  }
}

class OutgoingsBreakdown extends StatelessWidget {
  const OutgoingsBreakdown({super.key, required this.totals});
  final MonthTotals totals;

  @override
  Widget build(BuildContext context) {
    final recorded = totals.actualOutgoings > 0;
    final total = recorded ? totals.actualOutgoings : totals.plannedOutgoings;
    final slices = [
      for (final (index, entry) in classifications.entries.skip(1).indexed)
        (
          label: entry.value,
          value: recorded
              ? totals.actualFor(entry.key)
              : totals.planFor(entry.key),
          color: _palette[index % _palette.length],
        ),
    ].where((slice) => slice.value > 0).toList();
    return LedgerCard(
      title: 'Where your money goes',
      children: [
        if (total == 0)
          const Text('Plan a category in Budget to see your allocation.')
        else ...[
          Text(
            recorded ? 'Recorded outgoings' : 'Planned allocation',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            zar(total),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox.square(
              dimension: 172,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _AllocationPainter([
                    for (final slice in slices)
                      (value: slice.value, color: slice.color),
                  ]),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (final slice in slices)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: slice.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(slice.label)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${zar(slice.value)} · ${(slice.value / total * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Includes savings and debt repayments.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _AllocationPainter extends CustomPainter {
  _AllocationPainter(this.slices);
  final List<({int value, Color color})> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold(0, (sum, slice) => sum + slice.value);
    if (total == 0) return;
    final rect = (Offset.zero & size).deflate(13);
    var angle = -pi / 2;
    for (final slice in slices) {
      final sweep = slice.value / total * 2 * pi;
      final gap = slices.length == 1 ? 0.0 : min(.035, sweep / 3);
      canvas.drawArc(
        rect,
        angle + gap / 2,
        sweep - gap,
        false,
        Paint()
          ..color = slice.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(_AllocationPainter oldDelegate) =>
      oldDelegate.slices != slices;
}

List<int> dailyOutgoings(Json month, String selectedMonth) {
  final date = DateTime.parse('$selectedMonth-01');
  final values = List.filled(DateTime(date.year, date.month + 1, 0).day, 0);
  final outgoingItems = {
    for (final group in groupsOf(month))
      if (classificationOf(group) != 'income')
        for (final item in itemsOf(group)) item['id'],
  };
  for (final tx in transactionsOf(month)) {
    if (outgoingItems.contains(tx['item'])) {
      final day = DateTime.parse(tx['date'] as String).day;
      values[day - 1] += cents(tx['amount'] as num);
    }
  }
  for (var index = 1; index < values.length; index++) {
    values[index] += values[index - 1];
  }
  return values;
}

class SpendingTimeline extends StatelessWidget {
  const SpendingTimeline({
    super.key,
    required this.month,
    required this.monthKey,
    required this.totals,
  });
  final Json month;
  final String monthKey;
  final MonthTotals totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = dailyOutgoings(month, monthKey);
    final maximum = max(1, max(values.last, totals.plannedOutgoings));
    final today = ledgerToday();
    final currentMonth = dateKey(today).substring(0, 7);
    var latestDay = 1;
    for (var day = 0; day < values.length; day++) {
      if (values[day] > (day == 0 ? 0 : values[day - 1])) latestDay = day + 1;
    }
    final visibleDays = monthKey == currentMonth
        ? max(today.day, latestDay)
        : monthKey.compareTo(currentMonth) > 0
        ? latestDay
        : values.length;
    return LedgerCard(
      title: 'Outgoings through the month',
      children: [
        if (totals.actualOutgoings == 0)
          const Text('Record an outgoing to start your spending curve.')
        else ...[
          AmountRow('Recorded', totals.actualOutgoings),
          AmountRow('Monthly plan', totals.plannedOutgoings),
          const SizedBox(height: 12),
          Text(zar(maximum), style: theme.textTheme.bodySmall),
          const SizedBox(height: 6),
          Semantics(
            label:
                'Cumulative recorded outgoings ${zar(totals.actualOutgoings)} against a monthly plan of ${zar(totals.plannedOutgoings)}',
            value: values
                .take(visibleDays)
                .indexed
                .map((entry) => 'Day ${entry.$1 + 1}: ${zar(entry.$2)}')
                .join('; '),
            child: SizedBox(
              height: 148,
              width: double.infinity,
              child: CustomPaint(
                painter: _SpendingPainter(
                  values,
                  totals.plannedOutgoings,
                  visibleDays,
                  theme.colorScheme.primary,
                  theme.colorScheme.outlineVariant,
                  theme.colorScheme.outline,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: Text('Day 1')),
              Expanded(
                child: Text('Day ${values.length}', textAlign: TextAlign.end),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ChartLegend(
            color: theme.colorScheme.primary,
            label: 'Recorded outgoings',
          ),
          _ChartLegend(
            color: theme.colorScheme.outline,
            label: 'Dashed line: monthly plan',
          ),
        ],
      ],
    );
  }
}

class _SpendingPainter extends CustomPainter {
  _SpendingPainter(
    this.values,
    this.budget,
    this.visibleDays,
    this.color,
    this.gridColor,
    this.budgetColor,
  );
  final List<int> values;
  final int budget, visibleDays;
  final Color color, gridColor, budgetColor;

  @override
  void paint(Canvas canvas, Size size) {
    final maximum = max(1, max(values.last, budget));
    double y(int value) =>
        size.height - 3 - value / maximum * (size.height - 6);
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var row = 0; row <= 3; row++) {
      final height = 3 + row / 3 * (size.height - 6);
      canvas.drawLine(Offset(0, height), Offset(size.width, height), grid);
    }
    final budgetLine = Paint()
      ..color = budgetColor
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, y(budget)),
        Offset(min(x + 5, size.width), y(budget)),
        budgetLine,
      );
    }
    final path = Path()..moveTo(0, y(values.first));
    final end = min(visibleDays, values.length) - 1;
    for (var index = 1; index <= end; index++) {
      path.lineTo(index / (values.length - 1) * size.width, y(values[index]));
    }
    final endX = end / (values.length - 1) * size.width;
    final fill = Path.from(path)
      ..lineTo(endX, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: .1));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(Offset(endX, y(values[end])), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SpendingPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.budget != budget ||
      oldDelegate.visibleDays != visibleDays ||
      oldDelegate.color != color ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.budgetColor != budgetColor;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Container(width: 14, height: 4, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ),
  );
}

class AnnualCashFlow extends StatelessWidget {
  const AnnualCashFlow({
    super.key,
    required this.workspace,
    required this.year,
    required this.onMonth,
  });
  final Workspace workspace;
  final int year;
  final ValueChanged<String> onMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final months = [
      for (var i = 1; i <= 12; i++)
        (
          key: monthKey(DateTime(year, i)),
          label: DateFormat('MMM').format(DateTime(year, i)),
          totals: workspace.months.containsKey(monthKey(DateTime(year, i)))
              ? MonthTotals(workspace.months[monthKey(DateTime(year, i))]!)
              : null,
        ),
    ];
    final maximum = months.fold(
      1,
      (value, month) => max(
        value,
        max(
          month.totals?.actualIncome ?? 0,
          month.totals?.actualOutgoings ?? 0,
        ),
      ),
    );
    return LedgerCard(
      title: 'Income & outgoings',
      children: [
        Text('$year · recorded transactions', style: theme.textTheme.bodySmall),
        if (maximum == 1 &&
            months.every(
              (month) =>
                  month.totals == null ||
                  (month.totals!.actualIncome == 0 &&
                      month.totals!.actualOutgoings == 0),
            ))
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Record transactions to compare your months.'),
          )
        else ...[
          const SizedBox(height: 12),
          Text(zar(maximum), style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: max(720, constraints.maxWidth),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final month in months)
                      Expanded(
                        child: Semantics(
                          label:
                              '${monthName(month.key)}: income ${zar(month.totals?.actualIncome ?? 0)}, outgoings ${zar(month.totals?.actualOutgoings ?? 0)}',
                          child: Tooltip(
                            message:
                                '${monthName(month.key)}\nIncome ${zar(month.totals?.actualIncome ?? 0)}\nOutgoings ${zar(month.totals?.actualOutgoings ?? 0)}',
                            child: InkWell(
                              onTap: month.totals == null
                                  ? null
                                  : () => onMonth(month.key),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 8,
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 140,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            width: 12,
                                            height:
                                                140 *
                                                (month.totals?.actualIncome ??
                                                    0) /
                                                maximum,
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.primary,
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(4),
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            width: 12,
                                            height:
                                                140 *
                                                (month
                                                        .totals
                                                        ?.actualOutgoings ??
                                                    0) /
                                                maximum,
                                            decoration: const BoxDecoration(
                                              color: Color(0xffbf985e),
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                    top: Radius.circular(4),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      month.label,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _ChartLegend(color: theme.colorScheme.primary, label: 'Income'),
          const _ChartLegend(
            color: Color(0xffbf985e),
            label: 'Outgoings, including savings',
          ),
          const Text('Swipe to explore · Tap a month to open it'),
        ],
      ],
    );
  }
}

List<Widget> overviewCards(
  BuildContext context,
  MonthTotals totals,
  ValueChanged<Json> openGroup,
  VoidCallback openBudget,
  Json month,
  String selectedMonth,
) {
  final theme = Theme.of(context);
  final expenses = totals.expenses.toList();
  final savePlan = totals.planFor('saving');
  final saved = totals.actualFor('saving');
  final remaining = totals.plannedIncome - totals.plannedOutgoings;
  final budgetRemaining = totals.plannedOutgoings - totals.actualOutgoings;
  final scale = expenses.fold(
    1,
    (value, group) => max(value, max(group.plan, group.actual)),
  );
  final allocationScale = max(
    1,
    max(totals.plannedIncome, totals.plannedOutgoings),
  );
  final score = totals.healthScore;
  final wants = totals.planFor('want');
  final excess =
      expenses
          .where((group) => group.kind != 'saving' && group.actual > group.plan)
          .toList()
        ..sort((a, b) => (b.actual - b.plan).compareTo(a.actual - a.plan));

  return [
    Container(
      padding: const EdgeInsets.fromLTRB(19, 19, 19, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Actual balance',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 5),
          Text(
            zar(totals.actualBalance),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: totals.actualBalance < 0
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: theme.colorScheme.outlineVariant),
          DefaultTextStyle.merge(
            style: TextStyle(color: theme.colorScheme.onSurface),
            child: Column(
              children: [
                AmountRow('Recorded income', totals.actualIncome),
                AmountRow('Actual outgoings', totals.actualOutgoings),
              ],
            ),
          ),
        ],
      ),
    ),
    OutgoingsBreakdown(totals: totals),
    SpendingTimeline(month: month, monthKey: selectedMonth, totals: totals),
    LedgerCard(
      title: 'Budget position',
      children: [
        AmountRow('Planned income', totals.plannedIncome),
        AmountRow('Planned outgoings', totals.plannedOutgoings),
        AmountRow('Unallocated income', remaining),
        AmountRow('Budget remaining', budgetRemaining),
        ProgressLine(
          value: totals.plannedOutgoings == 0
              ? 0
              : totals.actualOutgoings / totals.plannedOutgoings,
          label: 'Budget used',
          color: budgetRemaining < 0 ? theme.colorScheme.error : null,
        ),
      ],
    ),
    LedgerCard(
      title: 'Savings target',
      children: [
        AmountRow('Recorded contributions', saved),
        AmountRow('Monthly target', savePlan),
        ProgressLine(
          value: savePlan == 0 ? 0 : saved / savePlan,
          label: 'Savings target progress',
        ),
        Text(
          savePlan == 0
              ? 'Set a savings target in Budget.'
              : saved >= savePlan
              ? 'Target reached'
              : '${zar(savePlan - saved)} still to save',
        ),
      ],
    ),
    LedgerCard(
      title: 'Planned income allocation',
      children: [
        if (expenses.every((group) => group.plan == 0))
          const Text(
            'Add planned outgoings to see how you’ve allocated your income.',
          ),
        for (final (index, group) in expenses.indexed)
          if (group.plan > 0)
            InkWell(
              onTap: () => openGroup(group.group),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AmountRow(group.name, group.plan),
                  ProgressLine(
                    value: group.plan / allocationScale,
                    label: '${group.name} allocation',
                    color: _palette[index % _palette.length],
                  ),
                ],
              ),
            ),
        if (remaining > 0) AmountRow('Unallocated', remaining),
      ],
    ),
    LedgerCard(
      title: 'Planned vs actual',
      children: [
        if (expenses.isEmpty)
          const Text('Add an expense category in Budget to compare spending.'),
        for (final group in expenses)
          if (group.plan > 0 || group.actual > 0)
            InkWell(
              onTap: () => openGroup(group.group),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(group.name, style: theme.textTheme.titleSmall),
                    AmountRow('Planned', group.plan),
                    ProgressLine(
                      value: group.plan / scale,
                      label: '${group.name} planned',
                      color: _palette[0],
                    ),
                    AmountRow('Actual', group.actual),
                    ProgressLine(
                      value: group.actual / scale,
                      label: '${group.name} actual',
                      color: group.actual > group.plan && group.kind != 'saving'
                          ? theme.colorScheme.error
                          : _palette[1],
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
    LedgerCard(
      title: 'Budget insights',
      children: [
        if (totals.plannedIncome == 0)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Set your planned income'),
            subtitle: const Text(
              'Add expected income to compare your planned allocations.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: openBudget,
          )
        else if (remaining < 0)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Balance your budget'),
            subtitle: Text(
              'Planned outgoings exceed income by ${zar(-remaining)}.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: openBudget,
          )
        else
          Text(
            '${(savePlan / totals.plannedIncome * 100).round()}% of planned income is allocated to savings.',
          ),
        if (wants > 0)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Review your wants budget'),
            subtitle: Text(
              'A 20% reduction would free ${zar((wants * .2).round())} per month.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: openBudget,
          ),
        if (excess.isNotEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Review ${excess.first.name}'),
            subtitle: Text(
              'Recorded spending is ${zar(excess.first.actual - excess.first.plan)} over plan.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openGroup(excess.first.group),
          ),
      ],
    ),
    LedgerCard(
      title: 'Monthly financial health',
      children: [
        if (score == null)
          const Text('Record income to calculate your monthly score.')
        else ...[
          Text(
            '$score / 100 · ${score >= 80
                ? 'Strong'
                : score >= 60
                ? 'Room to improve'
                : 'Needs attention'}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          for (final factor in totals.healthFactors.entries) ...[
            Text('${factor.key} · ${factor.value.round()} / 25'),
            ProgressLine(value: factor.value / 25, label: factor.key),
          ],
          const SizedBox(height: 8),
          const Text(
            'A guide based on your budget and recorded transactions, with a 20% savings-rate benchmark.',
          ),
        ],
      ],
    ),
  ];
}

List<Widget> historyCards(Workspace workspace, ValueChanged<String> onMonth) {
  final months =
      workspace.months.entries
          .map((entry) => (key: entry.key, totals: MonthTotals(entry.value)))
          .toList()
        ..sort((a, b) => b.key.compareTo(a.key));
  final income = months.fold(
    0,
    (sum, month) => sum + month.totals.actualIncome,
  );
  final outgoings = months.fold(
    0,
    (sum, month) => sum + month.totals.actualOutgoings,
  );
  final scale = months
      .take(12)
      .fold(
        1,
        (maximum, month) => max(
          maximum,
          max(
            month.totals.actualBalance.abs(),
            (month.totals.plannedIncome - month.totals.plannedOutgoings).abs(),
          ),
        ),
      );
  return [
    LedgerCard(
      title: 'All months',
      children: [
        AmountRow('Actual income', income),
        AmountRow('Actual outgoings', outgoings),
        AmountRow('Total actual balance', income - outgoings),
      ],
    ),
    LedgerCard(
      title: 'Budget history',
      children: [
        for (final (index, month) in months.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(monthName(month.key)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (index < 12) ...[
                  AmountRow(
                    'Planned balance',
                    month.totals.plannedIncome - month.totals.plannedOutgoings,
                  ),
                  ProgressLine(
                    value:
                        (month.totals.plannedIncome -
                                month.totals.plannedOutgoings)
                            .abs() /
                        scale,
                    label: 'Planned balance',
                    color: _palette[0],
                  ),
                ],
                AmountRow('Actual balance', month.totals.actualBalance),
                if (index < 12)
                  ProgressLine(
                    value: month.totals.actualBalance.abs() / scale,
                    label: 'Actual balance',
                    color: _palette[1],
                  ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onMonth(month.key),
          ),
      ],
    ),
  ];
}

List<Widget> annualCards(
  Workspace workspace,
  int year,
  ValueChanged<String> onMonth,
) {
  final months = {
    for (var i = 1; i <= 12; i++)
      monthKey(DateTime(year, i)):
          workspace.months[monthKey(DateTime(year, i))],
  };
  final recorded = {
    for (final entry in months.entries)
      if (entry.value != null && transactionsOf(entry.value!).isNotEmpty)
        entry.key: MonthTotals(entry.value!),
  };
  final totals = recorded.values;
  int sum(int Function(MonthTotals) value) =>
      totals.fold(0, (total, month) => total + value(month));
  final income = sum((month) => month.actualIncome);
  final expense = sum((month) => month.actualOutgoings);
  final savings = sum((month) => month.actualFor('saving'));
  final plan = sum((month) => month.planFor('saving'));
  final scale = totals.fold(
    1,
    (maximum, month) =>
        max(maximum, max(month.actualIncome, month.actualOutgoings)),
  );
  final scores = totals
      .map((month) => month.healthScore)
      .whereType<int>()
      .toList();
  return [
    LedgerCard(
      title: 'Recorded in $year',
      children: [
        Text('${recorded.length} of 12 months have recorded transactions.'),
        const SizedBox(height: 8),
        AmountRow('Actual income', income),
        AmountRow('Actual outgoings', expense),
        AmountRow('Savings contributions', savings),
        AmountRow('Actual balance', income - expense),
      ],
    ),
    AnnualCashFlow(workspace: workspace, year: year, onMonth: onMonth),
    LedgerCard(
      title: 'Outgoings by classification',
      children: [
        if (expense == 0) const Text('No recorded outgoings.'),
        for (final entry in classifications.entries)
          if (entry.key != 'income' &&
              sum((month) => month.actualFor(entry.key)) > 0)
            AmountRow(entry.value, sum((month) => month.actualFor(entry.key))),
      ],
    ),
    LedgerCard(
      title: 'Savings and financial health',
      children: [
        AmountRow('Savings contributions', savings),
        AmountRow('Target for recorded months', plan),
        ProgressLine(
          value: plan == 0 ? 0 : savings / plan,
          label: 'Annual savings progress',
        ),
        AmountRow(
          'Average saved per recorded month',
          totals.isEmpty ? 0 : (savings / totals.length).round(),
        ),
        if (scores.isNotEmpty)
          Text(
            'Average financial health: ${(scores.reduce((a, b) => a + b) / scores.length).round()} / 100',
          ),
      ],
    ),
    LedgerCard(
      title: 'Month-by-month',
      children: [
        for (final key in months.keys)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(monthName(key)),
            subtitle: switch (recorded[key]) {
              final total? => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProgressLine(
                    value: total.actualIncome / scale,
                    label: 'Actual income',
                    color: _palette[0],
                  ),
                  ProgressLine(
                    value: total.actualOutgoings / scale,
                    label: 'Actual outgoings',
                    color: _palette[2],
                  ),
                  Text(
                    'Income ${zar(total.actualIncome)} · Outgoings ${zar(total.actualOutgoings)}',
                  ),
                  Text('Savings ${zar(total.actualFor('saving'))}'),
                ],
              ),
              null => const Text('No recorded transactions'),
            },
            trailing: months[key] == null
                ? null
                : const Icon(Icons.chevron_right),
            onTap: months[key] == null ? null : () => onMonth(key),
          ),
      ],
    ),
  ];
}
