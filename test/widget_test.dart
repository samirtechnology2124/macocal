import 'dart:io';
import 'dart:ui' as ui;

import 'package:macocalc/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macocalc/main.dart';
import 'package:macocalc/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('SHOTS')) {
    setUpAll(() async {
      final root = Platform.environment['FLUTTER_ROOT'];
      for (final family in ['Roboto', 'MaterialIcons']) {
        final loader = FontLoader(family);
        for (final face
            in family == 'Roboto'
                ? ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']
                : ['materialicons-regular.otf']) {
          final bytes = File('$root/bin/cache/artifacts/material_fonts/$face')
              .readAsBytesSync();
          loader.addFont(Future.value(ByteData.sublistView(bytes)));
        }
        await loader.load();
      }
    });
  }
  final rows = <List>[];
  setUp(() {
    rows.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(Store.channel, (call) async {
          switch (call.method) {
            case 'save':
              final m = call.arguments as Map;
              rows.insert(0, [
                rows.length + 1,
                m['expression'],
                m['result'],
                1765454400000,
                m['degrees'],
              ]);
              return null;
            case 'history':
              return rows;
            case 'clear':
              rows.clear();
              return 1;
            case 'delete':
              rows.removeWhere((e) => e.first == call.arguments);
              return 1;
            case 'update':
              return true;
            default:
              throw StateError('Unexpected method');
          }
        });
  });
  for (final size in const [
    Size(320, 568),
    Size(844, 390),
    Size(800, 1100),
    Size(412, 915),
  ]) {
    testWidgets('calculator $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      final key = GlobalKey();
      final store = Store();
      await t.pumpWidget(RepaintBoundary(key: key, child: MacoCalc(store)));
      Future<void> tap(String k) async {
        final f = k == 'sin' ? find.text(k).first : find.text(k).last;
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> shot(String name) async {
        if (size.width != 412 || !const bool.fromEnvironment('SHOTS')) return;
        await t.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('brand/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      for (final k in ['2', '0', '0', '+', '1', '0', '%', '=']) {
        await tap(k);
      }
      expect(find.text('220'), findsOneWidget);
      expect(rows.length, 1);
      await shot('standard');
      await tap('AC');
      await tap('Scientific');
      for (final k in ['sin', '3', '0', ')', '=']) {
        await tap(k);
      }
      expect(find.text('0.5'), findsOneWidget);
      store.update(theme: ThemeMode.dark);
      await t.pumpAndSettle();
      expect(
        Theme.of(t.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );
      await shot('scientific');
      await t.ensureVisible(find.byTooltip('History'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('History'));
      await t.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      await shot('history');
      await t.tap(find.byTooltip('Delete').first);
      await t.pumpAndSettle();
      expect(rows.length, 1);
      await tap('200+10%');
      expect(find.text('220'), findsOneWidget);
      await t.tap(find.byTooltip('Settings'));
      await t.pumpAndSettle();
      await tap('Dark');
      await tap('Light');
      expect(
        Theme.of(t.element(find.byType(Scaffold).last)).brightness,
        Brightness.light,
      );
      await tap('Clear history');
      await tap('Clear');
      expect(rows, isEmpty);
      await tap('Privacy policy');
      expect(
        find.textContaining('MacoCalc works entirely offline'),
        findsOneWidget,
      );
    });
  }
}
