import 'package:budget_studio/budget_home.dart';
import 'package:budget_studio/theme.dart';
import 'package:budget_studio/workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'appearance preserves existing preferences and follows the system by default',
    () {
      for (final appearance in AppAppearance.values) {
        expect(AppAppearance.fromPreference(appearance.name), appearance);
      }
      expect(AppAppearance.fromPreference(null), AppAppearance.system);
      expect(AppAppearance.fromPreference('unknown'), AppAppearance.system);
      expect(AppAppearance.system.themeMode, ThemeMode.system);
      expect(AppAppearance.amoled.themeMode, ThemeMode.dark);
    },
  );

  test('AMOLED uses black surfaces and readable foreground colours', () {
    final theme = ledgerTheme(Brightness.dark, amoled: true);
    expect(theme.scaffoldBackgroundColor, Colors.black);
    expect(theme.colorScheme.surface, Colors.black);
    expect(theme.colorScheme.surfaceContainer, Colors.black);
    expect(theme.colorScheme.surfaceDim, Colors.black);
    expect(theme.colorScheme.surfaceBright, Colors.black);
    expect(theme.cardTheme.color, Colors.black);
    expect(theme.navigationBarTheme.backgroundColor, Colors.black);
    final contrast =
        (theme.colorScheme.onSurface.computeLuminance() + .05) / .05;
    expect(contrast, greaterThanOrEqualTo(4.5));
  });

  for (final appearance in [
    AppAppearance.light,
    AppAppearance.dark,
    AppAppearance.amoled,
  ]) {
    testWidgets(
      '${appearance.name} menus have spaced touch targets and a working picker',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final workspace = Workspace.empty(monthKey(ledgerToday()));
        workspace.data['onboardingComplete'] = true;
        AppAppearance? selected;
        await tester.pumpWidget(
          MaterialApp(
            theme: ledgerTheme(
              appearance == AppAppearance.light
                  ? Brightness.light
                  : Brightness.dark,
              amoled: appearance == AppAppearance.amoled,
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.5)),
              child: child!,
            ),
            home: BudgetHome(
              workspace: workspace,
              status: 'Saved to cloud',
              appearance: appearance,
              onTheme: (value) => selected = value,
              onChanged: () {},
              onSave: () {},
              onReload: () {},
              onSignOut: () {},
            ),
          ),
        );
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        final picker = find.byType(DropdownButtonFormField<AppAppearance>);
        await tester.ensureVisible(picker);
        await tester.tap(picker);
        await tester.pumpAndSettle();
        await tester.tap(find.text('AMOLED').last);
        await tester.pumpAndSettle();
        expect(selected, AppAppearance.amoled);
        final save = find.widgetWithText(ListTile, 'Save now');
        await tester.ensureVisible(save);
        expect(tester.getSize(save).height, greaterThanOrEqualTo(64));
        final reload = find.widgetWithText(ListTile, 'Reload cloud budget');
        await tester.ensureVisible(reload);
        expect(
          tester.getRect(reload).top - tester.getRect(save).top,
          greaterThanOrEqualTo(64),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
