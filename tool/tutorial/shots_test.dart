// ignore_for_file: invalid_use_of_visible_for_testing_member
// Renders the screens the tutorial shows, with sample data, and records where
// each part it points at is. Not part of `flutter test`: run it by hand when
// the UI changes (see tool/tutorial/README.md).
//
//   flutter test tool/tutorial/shots_test.dart
//
// Writes build/tutorial_shots/<lang>/<shot>.png (full screens) and
// lib/src/tutorial_targets.dart (each step's area, as fractions of the screen).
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

/// A recent phone: 393 × 852 logical pixels, with notch and home bar.
const _size = Size(393, 852);
const _out = 'build/tutorial_shots';

/// The step id → area of the screen, per language.
final _targets = <String, Map<String, Rect>>{};

void main() {
  for (final lang in ['en', 'es']) {
    testWidgets('tutorial shots $lang', (tester) async {
      await tester.runAsync(loadFonts);
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
        (m) async => const StandardMessageCodec().encodeMessage(<Object?>[null]),
      );
      SharedPreferences.setMockInitialValues(samplePrefs(lang));
      final store = AppStore(await SharedPreferences.getInstance());
      final t = lookupAppLocalizations(Locale(lang));
      tester.view.physicalSize = _size * 3;
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
      addTearDown(tester.view.reset);
      final root = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: root,
          child: CircuitColorsApp(store: store),
        ),
      );
      await tester.pumpAndSettle();
      final targets = _targets[lang] = {};

      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        final ro = root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final png = await tester.runAsync(() async {
          final img = await ro.toImage(pixelRatio: 2);
          return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        });
        File('$_out/$lang/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!);
      }

      Rect area(List<Finder> parts, {double pad = 6}) {
        Rect? r;
        for (final f in parts) {
          for (final e in f.evaluate()) {
            final x = tester.getRect(find.byElementPredicate((y) => y == e));
            r = r == null ? x : r.expandToInclude(x);
          }
        }
        return r!.inflate(pad).intersect(Offset.zero & _size);
      }

      void target(String step, List<Finder> parts, {double pad = 6}) {
        final r = area(parts, pad: pad);
        targets[step] = Rect.fromLTRB(
          r.left / _size.width,
          r.top / _size.height,
          r.right / _size.width,
          r.bottom / _size.height,
        );
      }

      Finder circuit(int n) =>
          find.bySemanticsLabel(RegExp('^${RegExp.escape(t.circuitSemantics(n, 'X', 'Y').split(',').first)},'));
      final sem = tester.ensureSemantics();

      // The panel.
      await shot('panel');
      target('panel', [circuit(1), circuit(6)]);
      target('voltage', [find.byType(Segmented).first], pad: 4);
      target('size', [find.bySemanticsLabel(t.resizePanel)], pad: 5);
      target('directory', [find.bySemanticsLabel(t.panelDirectory)], pad: 5);
      target('settings', [find.bySemanticsLabel(t.settings)], pad: 5);
      target('panels', [find.bySemanticsLabel(RegExp(RegExp.escape(t.switchPanel(t.mainPanel))))], pad: 6);

      // A circuit chosen: its card at the bottom.
      await tester.tap(circuit(7));
      await shot('circuit');
      target('circuit', [circuit(7)], pad: 5);
      target('breaker', [find.widgetWithText(PrimaryButton, t.breaker)], pad: 6);

      // The breaker sheet, scrolled to each part.
      await tester.tap(find.widgetWithText(PrimaryButton, t.breaker));
      await tester.pumpAndSettle();
      await shot('sheet-label');
      final label = find.byType(TextField).first;
      target('label', [find.text(t.labelOptional.toUpperCase()), label, find.text(t.labelAutosave)]);

      Future<void> scrollTo(Finder f, double top) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        final dy = tester.getTopLeft(f).dy - top;
        await tester.drag(find.byType(Scrollable).last, Offset(0, -dy));
        await tester.pumpAndSettle();
      }

      final poles = find.text(t.breaker.toUpperCase()).last;
      await scrollTo(poles, 140);
      await shot('sheet-poles');
      final rows = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_NeighborRow');
      target('poles', [poles, rows]);

      final notes = find.text(t.notes.toUpperCase());
      await scrollTo(notes, 140);
      await shot('sheet-notes');
      target('photos', [notes, find.text(t.photosHelp)]);

      final amps = find.text(t.amps.toUpperCase());
      await scrollTo(amps, 120);
      await shot('sheet-wire');
      target('wire', [amps, find.text(t.torqued)]);

      // Search and Colors tabs.
      Navigator.of(tester.element(find.byType(TextField).first)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.tabSearch));
      await tester.pumpAndSettle();
      final keypad = find.descendant(of: find.byType(LookupScreen), matching: find.text('1'));
      await tester.tap(keypad.last);
      await tester.tap(find.descendant(of: find.byType(LookupScreen), matching: find.text('7')).last);
      await shot('search');
      Finder tab(String name) => find.ancestor(of: find.text(name).last, matching: find.byType(Tap)).first;
      target('search', [tab(t.tabSearch), tab(t.tabColors)], pad: 2);

      sem.dispose();
    });
  }

  tearDownAll(() {
    String r(Rect x) =>
        'Rect.fromLTRB(${[x.left, x.top, x.right, x.bottom].map((v) => v.toStringAsFixed(4)).join(', ')})';
    final b = StringBuffer()
      ..writeln('// GENERATED by tool/tutorial/shots_test.dart: do not edit by hand.')
      ..writeln('// Where each tutorial step points, as fractions of the screenshot.')
      ..writeln("import 'dart:ui';")
      ..writeln()
      ..writeln('const tutorialTargets = <String, Map<String, Rect>>{');
    for (final lang in _targets.keys) {
      b.writeln("  '$lang': {");
      for (final e in _targets[lang]!.entries) {
        b.writeln("    '${e.key}': ${r(e.value)},");
      }
      b.writeln('  },');
    }
    b.writeln('};');
    File('lib/src/tutorial_targets.dart').writeAsStringSync(b.toString());
  });
}
