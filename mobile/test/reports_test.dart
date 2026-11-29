import 'package:budget_studio/reports.dart';
import 'package:budget_studio/theme.dart';
import 'package:budget_studio/workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Json sampleMonth() => {
  'groups': <Json>[
    {
      'id': 'income',
      'name': 'Income',
      'items': <Json>[
        {'id': 'salary', 'name': 'Salary', 'amount': 10000},
      ],
    },
    {
      'id': 'needs',
      'name': 'Home',
      'classification': 'need',
      'items': <Json>[
        {'id': 'rent', 'name': 'Rent', 'amount': 2000},
      ],
    },
    {
      'id': 'saving',
      'name': 'Savings',
      'classification': 'saving',
      'items': <Json>[
        {'id': 'save', 'name': 'Emergency fund', 'amount': 500},
      ],
    },
  ],
  'tx': <Json>[
    {
      'id': '1',
      'item': 'salary',
      'date': '2026-01-01',
      'amount': 10000,
      'desc': '',
    },
    {
      'id': '2',
      'item': 'rent',
      'date': '2026-01-02',
      'amount': 1200.25,
      'desc': '',
    },
    {
      'id': '3',
      'item': 'rent',
      'date': '2026-01-02',
      'amount': 99.75,
      'desc': '',
    },
    {
      'id': '4',
      'item': 'save',
      'date': '2026-01-31',
      'amount': 300,
      'desc': '',
    },
  ],
  'goals': <Json>[],
};

void main() {
  test(
    'daily outgoings count cents, same-day spending and savings, not income',
    () {
      final values = dailyOutgoings(sampleMonth(), '2026-01');
      expect(values, hasLength(31));
      expect(values.first, 0);
      expect(values[1], 130000);
      expect(values[29], 130000);
      expect(values.last, 160000);
      final leapMonth = Workspace.empty('2028-02').month('2028-02');
      expect(dailyOutgoings(leapMonth, '2028-02'), List.filled(29, 0));
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('charts fit a narrow phone at text scale $scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final month = sampleMonth();
      final workspace = Workspace.parse({
        'months': {'2026-01': month},
      });
      String? opened;
      await tester.pumpWidget(
        MaterialApp(
          theme: ledgerTheme(
            scale == 2 ? Brightness.dark : Brightness.light,
            amoled: scale == 2,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    OutgoingsBreakdown(totals: MonthTotals(month)),
                    SpendingTimeline(
                      month: month,
                      monthKey: '2026-01',
                      totals: MonthTotals(month),
                    ),
                    AnnualCashFlow(
                      workspace: workspace,
                      year: 2026,
                      onMonth: (key) => opened = key,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Jan'));
      await tester.tap(find.text('Jan'));
      expect(opened, '2026-01');
      expect(workspace.months.keys, ['2026-01']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty charts explain the next step without invented data', (
    tester,
  ) async {
    final workspace = Workspace.empty('2026-01');
    final month = workspace.month('2026-01');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              OutgoingsBreakdown(totals: MonthTotals(month)),
              SpendingTimeline(
                month: month,
                monthKey: '2026-01',
                totals: MonthTotals(month),
              ),
              AnnualCashFlow(workspace: workspace, year: 2026, onMonth: (_) {}),
            ],
          ),
        ),
      ),
    );
    expect(
      find.text('Plan a category in Budget to see your allocation.'),
      findsOneWidget,
    );
    expect(
      find.text('Record an outgoing to start your spending curve.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
