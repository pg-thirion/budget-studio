// Run explicitly: flutter test tool/capture_store_test.dart
// Renders the production widgets with fictional data; never connects to a server.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:budget_studio/budget_home.dart';
import 'package:budget_studio/theme.dart';
import 'package:budget_studio/workspace.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Workspace demoWorkspace() {
  final today = ledgerToday();
  final months = <String, dynamic>{};
  for (var month = 1; month <= today.month; month++) {
    final key = monthKey(DateTime(today.year, month));
    months[key] = {
      'groups': [
        {
          'id': 'income',
          'name': 'Income',
          'items': [
            {'id': 'salary', 'name': 'Salary (Post Tax)', 'amount': 32000},
            {'id': 'freelance', 'name': 'Freelance work', 'amount': 2000},
          ],
        },
        {
          'id': 'essentials',
          'name': 'Everyday essentials',
          'classification': 'need',
          'icon': 'home',
          'items': [
            {'id': 'rent', 'name': 'Rent', 'amount': 8500},
            {'id': 'groceries', 'name': 'Groceries', 'amount': 3500},
            {'id': 'transport', 'name': 'Transport', 'amount': 1800},
            {'id': 'utilities', 'name': 'Electricity & water', 'amount': 1200},
          ],
        },
        {
          'id': 'lifestyle',
          'name': 'Life & leisure',
          'classification': 'want',
          'icon': 'coffee',
          'items': [
            {'id': 'dining', 'name': 'Dining out', 'amount': 1400},
            {'id': 'hobbies', 'name': 'Hobbies', 'amount': 1100},
            {'id': 'subscriptions', 'name': 'Subscriptions', 'amount': 500},
          ],
        },
        {
          'id': 'saving',
          'name': 'Future plans',
          'classification': 'saving',
          'icon': 'piggy',
          'items': [
            {'id': 'emergency', 'name': 'Emergency fund', 'amount': 3000},
            {'id': 'holiday', 'name': 'Holiday fund', 'amount': 1500},
            {'id': 'retirement', 'name': 'Retirement', 'amount': 2000},
          ],
        },
        {
          'id': 'giving',
          'name': 'Giving',
          'classification': 'giving',
          'icon': 'gift',
          'items': [
            {'id': 'donation', 'name': 'Community support', 'amount': 500},
          ],
        },
      ],
      'tx': [
        for (final row in <(int, String, String, num)>[
          (1, 'salary', 'Monthly salary', 32000),
          (1, 'rent', 'Monthly rent', 8500),
          (2, 'retirement', 'Retirement contribution', 2000),
          (3, 'groceries', 'Weekly groceries', 820 + month * 5),
          (4, 'utilities', 'Electricity & water', 1080),
          (5, 'transport', 'Fuel & transport', 950),
          (6, 'subscriptions', 'Monthly subscriptions', 449),
          (7, 'donation', 'Community support', 500),
          (8, 'emergency', 'Emergency fund contribution', 500),
          (9, 'holiday', 'Holiday savings', 200),
          (10, 'dining', 'Lunch with friends', 360),
          (11, 'groceries', 'Fresh produce & pantry', 680),
          (12, 'freelance', 'Freelance project', 2000),
          (13, 'hobbies', 'Weekend activities', 620),
          (15, 'groceries', 'Weekly groceries', 740),
          (18, 'transport', 'Fuel top-up', 620),
          (20, 'groceries', 'Household essentials', 580),
        ])
          {
            'id': '$key-${row.$2}-${row.$1}',
            'date': '$key-${row.$1.toString().padLeft(2, '0')}',
            'item': row.$2,
            'desc': row.$3,
            'amount': row.$4,
          },
      ],
    };
  }
  return Workspace.parse({
    'onboardingComplete': true,
    'months': months,
    'goals': [
      {
        'id': 'goal-emergency',
        'item': 'emergency',
        'name': 'Emergency fund',
        'target': 30000,
        'opening': 12500,
        'date': '${today.year + 1}-06-30',
      },
      {
        'id': 'goal-holiday',
        'item': 'holiday',
        'name': 'A coastal getaway',
        'target': 12000,
        'opening': 3500,
        'date': '${today.year + 1}-12-01',
      },
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('capture store assets from production screens', (tester) async {
    final originalShadows = debugDisableShadows;
    addTearDown(() => debugDisableShadows = originalShadows);
    debugDisableShadows = false;
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot == null) {
      throw StateError('Set FLUTTER_ROOT to the Flutter SDK.');
    }
    final fonts = '$flutterRoot/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      final roboto = FontLoader('Roboto');
      for (final weight in ['regular', 'medium', 'bold']) {
        roboto.addFont(
          File(
            '$fonts/roboto-$weight.ttf',
          ).readAsBytes().then(ByteData.sublistView),
        );
      }
      await roboto.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          File(
            '$fonts/materialicons-regular.otf',
          ).readAsBytes().then(ByteData.sublistView),
        );
      await icons.load();
    });
    final root = Directory('../play-store');
    final fixture = File('${root.path}/source/demo-workspace.json');
    await tester.runAsync(() async {
      await fixture.parent.create(recursive: true);
      await fixture.writeAsString(
        const JsonEncoder.withIndent('  ').convert(demoWorkspace().data),
      );
    });
    for (final device in [
      ('phone', const Size(432, 768), 2.5),
      ('tablet-7-inch', const Size(720, 1280), 2.0),
      ('tablet-10-inch', const Size(1280, 720), 1.5),
    ]) {
      for (final shot in [
        ('01-overview', 'Overview', false),
        ('02-budget', 'Budget', false),
        ('03-transactions', 'Activity', false),
        ('04-savings-goals', 'Goals', false),
        ('05-annual-report', 'Annual', false),
        ('06-dark-mode', 'Overview', true),
        ('07-allocation-chart', 'Chart', false),
      ]) {
        tester.view.devicePixelRatio = device.$3;
        tester.view.physicalSize = device.$2 * device.$3;
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              key: UniqueKey(),
              debugShowCheckedModeBanner: false,
              theme: ledgerTheme(shot.$3 ? Brightness.dark : Brightness.light),
              home: BudgetHome(
                workspace: demoWorkspace(),
                status: 'Saved to cloud',
                onChanged: () {},
                onSave: () {},
                onReload: () {},
                onSignOut: () {},
                onTheme: (_) {},
                onReplace: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (shot.$2 != 'Overview' && shot.$2 != 'Chart') {
          final nav = find.byType(
            device.$2.width >= 840 ? NavigationRail : NavigationBar,
          );
          await tester.tap(
            find.descendant(
              of: nav,
              matching: find.text(shot.$2 == 'Annual' ? 'More' : shot.$2),
            ),
          );
          await tester.pumpAndSettle();
        }
        if (shot.$2 == 'Annual') {
          await tester.tap(find.text('Annual'));
          await tester.pumpAndSettle();
        }
        if (shot.$2 == 'Chart') {
          await tester.ensureVisible(find.text('Where your money goes'));
          await tester.pumpAndSettle();
        }
        expect(
          tester.takeException(),
          isNull,
          reason: '${device.$1}/${shot.$1} must render without overflow',
        );
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final rendered = await boundary.toImage(pixelRatio: device.$3);
          final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
          expect(rendered.width, (device.$2.width * device.$3).round());
          expect(rendered.height, (device.$2.height * device.$3).round());
          final file = File(
            '${root.path}/screenshots/${device.$1}/${shot.$1}.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(png!.buffer.asUint8List());
          rendered.dispose();
        });
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    await tester.pumpAndSettle();
  });
}
