import 'package:budget_studio/budget_home.dart';
import 'package:budget_studio/theme.dart';
import 'package:budget_studio/workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens the policy from More and scrolls with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final workspace = Workspace.empty(monthKey(ledgerToday()));
    workspace.data['onboardingComplete'] = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: ledgerTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: BudgetHome(
          workspace: workspace,
          status: 'Saved to cloud',
          onChanged: () {},
          onSave: () {},
          onReload: () {},
          onSignOut: () {},
          onTheme: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('Ledger by BuildMyApp'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('gawiethirion0812@gmail.com'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('gawiethirion0812@gmail.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
