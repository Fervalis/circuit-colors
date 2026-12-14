// ignore_for_file: invalid_use_of_visible_for_testing_member
// Website and Google Play screenshots: the real app with the sample panels on
// a 392 × 784 phone (1080 × 2160, the largest size Play accepts for a
// 1:2 phone). Not part of `flutter test`:
//
//   flutter test tool/web/shots_test.dart
//   python3 tool/web/encode.py
//
// Writes build/web_shots/<lang>/NN-name.png; encode.py turns them into the
// website's 540 × 1080 WebP files.
import 'dart:convert';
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

const _size = Size(392, 784);
const _ratio = 1080 / 392;

/// The sample panels, with a note on the water heater (circuit 7).
Map<String, Object> _prefs(String lang, String theme) {
  final prefs = samplePrefs(lang, theme: theme);
  final panels = jsonDecode(prefs['panels']! as String) as List;
  for (final b in (panels.first as Map)['breakers'] as List) {
    if ((b as Map)['first'] == 7) {
      b['notes'] = lang == 'es'
          ? 'Comparte neutro con el 9. Desconectar antes de cambiar el termostato.'
          : 'Shares a neutral with 9. Turn off before replacing the thermostat.';
    }
  }
  return {...prefs, 'panels': jsonEncode(panels)};
}

void main() {
  for (final lang in ['en', 'es']) {
    for (final theme in ['light', 'dark']) {
      testWidgets('web screenshots $lang $theme', (tester) async {
        await tester.runAsync(loadFonts);
        tester.binding.defaultBinaryMessenger.setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
          (m) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
        );
        SharedPreferences.setMockInitialValues(_prefs(lang, theme));
        final store = AppStore(await SharedPreferences.getInstance());
        final t = lookupAppLocalizations(Locale(lang));
        tester.view.physicalSize = _size * _ratio;
        tester.view.devicePixelRatio = _ratio;
        tester.view.padding = const FakeViewPadding(top: 24 * _ratio, bottom: 16 * _ratio);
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
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          final ro = root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final png = await tester.runAsync(() async {
            final img = await ro.toImage(pixelRatio: _ratio);
            return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
          });
          File('build/web_shots/$lang/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!);
        }

        Finder circuit(int n) =>
            find.bySemanticsLabel(RegExp('^${RegExp.escape(t.circuitSemantics(n, 'X', 'Y').split(',').first)},'));

        Future<void> scrollTo(String text) async {
          final f = find.text(text);
          await tester.ensureVisible(f);
          await tester.pumpAndSettle();
          await tester.drag(find.byType(Scrollable).last, Offset(0, 110 - tester.getTopLeft(f).dy));
        }

        if (theme == 'dark') {
          await tester.tap(circuit(7));
          await shot('08-dark');
          sem.dispose();
          return;
        }
        await shot('01-panel');
        await tester.tap(circuit(7));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(PrimaryButton, t.breaker));
        await shot('02-breaker');
        await scrollTo(t.notes.toUpperCase());
        await shot('03-notes');
        await scrollTo(t.amps.toUpperCase());
        await shot('04-wire');
        Navigator.of(tester.element(find.byType(TextField).first)).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.viewWires));
        await shot('05-wires');
        await tester.tap(find.text(t.viewColors));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(t.panelDirectory));
        await shot('06-directory');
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
