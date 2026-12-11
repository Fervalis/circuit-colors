import 'package:circuit_colors/main.dart';
import 'package:circuit_colors/src/model.dart';
import 'package:circuit_colors/src/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

String ids(PhaseScheme s, int from, int to) =>
    [for (var n = from; n <= to; n++) CircuitInfo(n, s).wire.id].join(',');

Future<AppStore> pumpApp(WidgetTester tester, {Locale? locale, Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = AppStore(await SharedPreferences.getInstance());
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(CircuitColorsApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  group('CircuitInfo', () {
    test('rows share a phase and phases cycle every 3 rows', () {
      expect(ids(lowDefault, 1, 8), 'black,black,red,red,blue,blue,black,black');
      final c17 = CircuitInfo(17, lowDefault);
      expect((c17.row, c17.phase, c17.isLeft, c17.line), (9, 'C', true, 'L3'));
      expect(CircuitInfo(19, lowDefault).phase, 'A');
      expect(CircuitInfo(48, highDefault).wire.id, 'purple');
    });

    test('two-phase schemes alternate A/B', () {
      final res = sampleCustomSchemes[1];
      expect([for (var n = 1; n <= 6; n++) CircuitInfo(n, res).phase], ['A', 'A', 'B', 'B', 'A', 'A']);
    });
  });

  test('breakerCircuits steps by 2 and shifts at the end', () {
    expect(breakerCircuits(17, 3, 48), [17, 19, 21]);
    expect(breakerCircuits(47, 3, 48), [43, 45, 47]);
    expect(breakerCircuits(48, 2, 48), [46, 48]);
  });

  test('normalizeCount rounds odd up and clamps', () {
    expect(normalizeCount(47), 48);
    expect(normalizeCount(0), 2);
    expect(normalizeCount(5000), maxCircuits);
  });

  test('parseVoltage', () {
    expect(parseVoltage('120/208 V'), ('120', '208'));
    expect(parseVoltage('600 V'), isNull);
  });

  test('resolveLocale uses the phone language or falls back to English', () {
    const supported = [Locale('en'), Locale('es')];
    expect(resolveLocale([const Locale('es', 'MX')], supported), const Locale('es'));
    expect(resolveLocale([const Locale('fr', 'FR'), const Locale('es')], supported), const Locale('en'));
    expect(resolveLocale([const Locale('fr', 'FR')], supported), const Locale('en'));
    expect(resolveLocale(null, supported), const Locale('en'));
  });

  testWidgets('English by default: panel shows 48 circuits and switches voltage', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en', 'US'));

    expect(find.text('48 circuits'), findsOneWidget);
    expect(find.text('A Black'), findsOneWidget);

    await tester.tap(find.text('High · 277/480 V'));
    await tester.pumpAndSettle();
    expect(find.text('A Brown'), findsOneWidget);
    expect(store.voltage, Voltage.high);

    await tester.tap(find.bySemanticsLabel('Circuit 3, phase B, Yellow'));
    await tester.pumpAndSettle();
    expect(find.text('Circuit 3 · Yellow'), findsOneWidget);
  });

  testWidgets('Spanish phone gets Spanish', (tester) async {
    await pumpApp(tester, locale: const Locale('es', 'US'));
    expect(find.text('48 circuitos'), findsOneWidget);
    expect(find.text('A Negro'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });

  testWidgets('unsupported language falls back to English', (tester) async {
    await pumpApp(tester, locale: const Locale('de', 'DE'));
    expect(find.text('48 circuits'), findsOneWidget);
  });

  testWidgets('1.0.0 sample names are translated after upgrading', (tester) async {
    await pumpApp(
      tester,
      locale: const Locale('en'),
      prefs: {
        'customSchemes':
            '[{"id":"sample-res","name":"Residencial","voltage":"120/240 V","colors":["black","red"]},'
            '{"id":"c1","name":"Edificio B","voltage":"120/208 V","colors":["black","red","blue"]}]',
      },
    );
    await tester.tap(find.text('Colors'));
    await tester.pumpAndSettle();
    expect(find.text('Residential'), findsOneWidget);
    expect(find.text('Edificio B'), findsOneWidget);
  });

  testWidgets('Apply button follows the typed number live', (tester) async {
    await pumpApp(tester, locale: const Locale('en'));
    await tester.tap(find.bySemanticsLabel('Change panel size'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '101');
    await tester.pump();
    expect(find.text('Apply 102 circuits'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '6');
    await tester.pump();
    expect(find.text('Apply 6 circuits'), findsOneWidget);
  });

  testWidgets('language picked in Settings overrides the phone and persists', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en', 'US'));
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Español'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
    expect(store.language, 'es');

    await tester.tap(find.bySemanticsLabel('Automático (idioma del teléfono)'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(store.language, isNull);
  });

  testWidgets('keep-screen-on switch is on by default and can be turned off', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    expect(store.keepScreenOn, isTrue);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(store.keepScreenOn, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('keepScreenOn'), isFalse);
  });
}
