// ignore_for_file: invalid_use_of_visible_for_testing_member
// App Store screenshots: the real app with the sample panels, at the size the
// store asks for (iPhone 6.9", 1320 × 2868). Not part of `flutter test`:
//
//   flutter test tool/store/screenshots_test.dart
//
// Writes build/store_shots/<lang>/NN-name.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:circuit_colors/l10n/app_localizations.dart';
import 'package:circuit_colors/main.dart';
import 'package:circuit_colors/src/screens/lookup_screen.dart';
import 'package:circuit_colors/src/store.dart';
import 'package:circuit_colors/src/ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../sample_data.dart';

const _size = Size(440, 956);

void main() {
  for (final lang in ['en', 'es']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('store screenshots $lang $theme', (tester) async {
        await tester.runAsync(loadFonts);
        tester.binding.defaultBinaryMessenger.setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
          (m) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
        );
        SharedPreferences.setMockInitialValues(samplePrefs(lang, theme: theme));
        final store = AppStore(await SharedPreferences.getInstance());
        final t = lookupAppLocalizations(Locale(lang));
        tester.view.physicalSize = _size * 3;
        tester.view.devicePixelRatio = 3;
        tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
        addTearDown(tester.view.reset);
        final root = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: root,
            child: CircuitColorsApp(store: store),
          ),
        );
        await tester.pumpAndSettle();
        final sem = tester.ensureSemantics();

        Future<void> shot(String name) async {
          await tester.pumpAndSettle();
          final ro = root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final png = await tester.runAsync(() async {
            final img = await ro.toImage(pixelRatio: 3);
            return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/store_shots/$lang/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!);
        }

        Finder circuit(int n) =>
            find.bySemanticsLabel(RegExp('^${RegExp.escape(t.circuitSemantics(n, 'X', 'Y').split(',').first)},'));

        if (theme == 'dark') {
          // One dark screen is enough to show the theme.
          await shot('06-dark');
          sem.dispose();
          return;
        }
        await shot('01-panel');
        await tester.tap(circuit(7));
        await shot('02-circuit');
        await tester.tap(find.widgetWithText(PrimaryButton, t.breaker));
        await shot('03-breaker');
        final amps = find.text(t.amps.toUpperCase());
        await tester.ensureVisible(amps);
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Scrollable).last, Offset(0, 140 - tester.getTopLeft(amps).dy));
        await shot('04-wire');
        Navigator.of(tester.element(find.byType(TextField).first)).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(t.panelDirectory));
        await shot('05-directory');
        Navigator.of(tester.element(find.text(t.panelDirectory).first)).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.tabSearch));
        await tester.pumpAndSettle();
        for (final d in ['2', '3']) {
          await tester.tap(find.descendant(of: find.byType(LookupScreen), matching: find.text(d)).last);
        }
        await shot('07-search');
        sem.dispose();
      });
    }
  }
}
