import 'package:circuit_colors/main.dart';
import 'package:circuit_colors/l10n/app_localizations.dart';
import 'package:circuit_colors/src/screens/panel_data_screen.dart';
import 'package:circuit_colors/src/ui.dart';
import 'package:circuit_colors/src/model.dart';
import 'package:circuit_colors/src/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

String ids(PhaseScheme s, int from, int to) => [for (var n = from; n <= to; n++) CircuitInfo(n, s).wire.id].join(',');

Future<AppStore> pumpApp(
  WidgetTester tester, {
  Locale? locale,
  Map<String, Object> prefs = const {},
  bool tutorial = false,
}) async {
  SharedPreferences.setMockInitialValues({if (!tutorial) 'tutorialSeen': true, ...prefs});
  final store = AppStore(await SharedPreferences.getInstance());
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  // A typical phone: 412 × 915 logical pixels.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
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

    expect(find.text('THREE-PHASE PANEL · 48 CIRCUITS'), findsOneWidget);
    expect(find.text('Main panel'), findsOneWidget);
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
    expect(find.text('PANEL TRIFÁSICO · 48 CIRCUITOS'), findsOneWidget);
    expect(find.text('Panel principal'), findsOneWidget);
    expect(find.text('A Negro'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });

  testWidgets('unsupported language falls back to English', (tester) async {
    await pumpApp(tester, locale: const Locale('de', 'DE'));
    expect(find.text('Main panel'), findsOneWidget);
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
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(store.keepScreenOn, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('keepScreenOn'), isFalse);
  });

  test('Breaker.contains only its own poles', () {
    const b = Breaker(17, 3, 'RTU-2');
    expect(b.circuits, [17, 19, 21]);
    expect([15, 17, 18, 19, 21, 23].map(b.contains), [false, true, false, true, true, false]);
  });

  testWidgets('1.2.0 per-circuit labels become 1-pole breakers', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'), prefs: {'labels': '{"5":"Lobby lights"}'});
    expect(store.labelOf(5), 'Lobby lights');
    expect(store.breakerOf(5)!.poles, 1);
    expect(find.text('Lobby lights'), findsOneWidget);
  });

  testWidgets('breaker label and poles are saved while typing and shown in the panel', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.select(17);
    await tester.pump();
    await tester.tap(find.text('Breaker'));
    await tester.pumpAndSettle();
    expect(find.text('1 pole'), findsOneWidget);
    // Tapping the circuit two below joins it and the one between.
    final join21 = find.bySemanticsLabel(RegExp(r'^Circuit 21, .*Tap to join'));
    await tester.ensureVisible(join21);
    await tester.pumpAndSettle();
    await tester.tap(join21);
    await tester.pumpAndSettle();
    expect(find.text('3 poles'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'RTU-2 roof');
    await tester.pump();
    // Saved before closing the sheet.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('panels'), contains('RTU-2 roof'));
    expect(store.breakerOf(21)!.first, 17);

    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('RTU-2 roof', skipOffstage: false), findsNWidgets(2)); // first pole and selection card
    expect(store.labelOf(19), 'RTU-2 roof');

    // Reopening from another pole shows the same breaker; clearing it as 1 pole removes it.
    store.select(19);
    await tester.pump();
    await tester.tap(find.text('Breaker'));
    await tester.pumpAndSettle();
    expect(find.text('RTU-2 roof'), findsWidgets);
    await tester.ensureVisible(find.byTooltip('Clear label'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear label'));
    await tester.pumpAndSettle();
    for (final n in [17, 21]) {
      final release = find.bySemanticsLabel(RegExp('^Circuit $n, .*tap to release'));
      await tester.ensureVisible(release);
      await tester.pumpAndSettle();
      await tester.tap(release);
      await tester.pumpAndSettle();
    }
    expect(find.text('1 pole'), findsOneWidget);
    expect(store.breakerOf(17), isNull);
    expect(store.breakerOf(19), isNull);
  });

  testWidgets('1.3.0 data becomes the first panel and loose keys are removed', (tester) async {
    final store = await pumpApp(
      tester,
      locale: const Locale('en'),
      prefs: {'count': 96, 'voltage': 'high', 'breakers': '[{"first":3,"poles":2,"label":"Pump"}]'},
    );
    expect(store.panels, hasLength(1));
    expect(store.count, 96);
    expect(store.voltage, Voltage.high);
    expect(store.labelOf(5), 'Pump');
    store.setLanguage('en'); // any change saves
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('count'), isFalse);
    expect(prefs.containsKey('breakers'), isFalse);
    expect(prefs.getString('panels'), contains('Pump'));
  });

  testWidgets('each panel keeps its own size, voltage and labels', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    final first = store.panel;
    store.saveBreaker([1], 'Lobby');
    store.setCount(60);

    store.addPanel('LP-2');
    expect(store.panel.name, 'LP-2');
    expect(store.count, 48);
    expect(store.labelOf(1), isNull);
    store.setVoltage(Voltage.high);
    store.saveBreaker([2, 4], 'Chiller');

    store.openPanel(first.id);
    expect(store.count, 60);
    expect(store.voltage, Voltage.low);
    expect(store.labelOf(1), 'Lobby');
    expect(store.labelOf(4), isNull);

    // Duplicating copies labels; the copy changes on its own.
    store.duplicatePanel(first, 'Copy');
    expect(store.labelOf(1), 'Lobby');
    store.clearLabels();
    store.openPanel(first.id);
    expect(store.labelOf(1), 'Lobby');

    // Survives a restart.
    final prefs = await SharedPreferences.getInstance();
    final reloaded = AppStore(prefs);
    expect(reloaded.panels.map((p) => p.name), ['', 'Copy', 'LP-2']);
    expect(reloaded.panel.id, first.id);

    // The last panel can't be deleted.
    for (final p in [...store.panels]) {
      store.deletePanel(p);
    }
    expect(store.panels, hasLength(1));
  });

  testWidgets('panels screen creates a panel and switches back', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    await tester.tap(find.bySemanticsLabel('Panel Main panel, tap to change'));
    await tester.pumpAndSettle();
    expect(find.text('Panels'), findsOneWidget);
    await tester.tap(find.text('New panel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'LP-2 · roof');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    // Back on the panel screen, with the new panel open.
    expect(find.text('LP-2 · roof'), findsOneWidget);
    expect(store.panels, hasLength(2));

    await tester.tap(find.bySemanticsLabel('Panel LP-2 · roof, tap to change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Main panel'));
    await tester.pumpAndSettle();
    expect(store.panel.name, '');
    expect(find.text('Main panel'), findsOneWidget);
  });

  testWidgets('multi-pole breakers are marked in the panel and long-press opens them', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.saveBreaker([1, 3, 5], ''); // 3 poles, no label
    await tester.pump();
    expect(find.text('3P'), findsNothing);
    expect(find.bySemanticsLabel('Circuit 3, phase B, Red, 3 poles'), findsOneWidget);

    await tester.longPress(find.bySemanticsLabel('Circuit 3, phase B, Red, 3 poles'));
    await tester.pumpAndSettle();
    expect(find.text('A 3-pole breaker takes 1 · 3 · 5 and uses all three phases.'), findsOneWidget);
  });

  test('NEC 240.4(D) limits and wire helpers', () {
    expect(smallConductorMax('14', aluminum: false), 15);
    expect(smallConductorMax('12', aluminum: false), 20);
    expect(smallConductorMax('10', aluminum: false), 30);
    expect(smallConductorMax('12', aluminum: true), 15);
    expect(smallConductorMax('10', aluminum: true), 25);
    expect(smallConductorMax('8', aluminum: false), isNull);
    // 8 AWG and larger: 310.16 at 75 °C, next standard size up (240.4(B)).
    expect(breakerMax('8', aluminum: false), 50);
    expect(breakerMax('6', aluminum: false), 70);
    expect(breakerMax('4', aluminum: true), 70);
    expect(breakerMax('2/0', aluminum: false), 175);
    expect(breakerMax('250', aluminum: false), 300);
    expect(breakerMax('14', aluminum: true), isNull);
    expect(const Breaker(1, 2, '', amps: 70, gauge: '8').necLimitExceeded, 50);
    expect(const Breaker(1, 2, '', amps: 50, gauge: '8').necLimitExceeded, isNull);
    expect(const Breaker(1, 1, '', amps: 30, gauge: '12').necLimitExceeded, 20);
    expect(const Breaker(1, 1, '', amps: 20, gauge: '12').necLimitExceeded, isNull);
    expect(const Breaker(1, 1, '', amps: 30, gauge: '12', necReviewed: true).necLimitExceeded, isNull);
    expect(gaugeShort('12'), '#12');
    expect(gaugeLong('250'), '250 kcmil');
    expect(gaugeRange('10'), GaugeRange.small);
    expect(gaugeRange('6'), GaugeRange.medium);
    expect(gaugeRange('2/0'), GaugeRange.large);
    expect(formatNumber(36), '36');
    expect(formatNumber(4.0674), '4.1');
  });

  test('Breaker wire data survives JSON', () {
    final b = Breaker(
      3,
      2,
      'Dryer',
      amps: 30,
      gauge: '10',
      aluminum: true,
      torque: 36,
      torquedAt: DateTime(2026, 12, 1),
      necReviewed: true,
    );
    final c = Breaker.fromJson(b.toJson());
    expect(
      [c.amps, c.gauge, c.aluminum, c.torque, c.torquedAt, c.necReviewed],
      [30, '10', true, 36, DateTime(2026, 12, 1), true],
    );
  });

  testWidgets('panel default torque, unit, NEC switch and clearing labels keep wire data', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.putBreaker(const Breaker(1, 1, 'Lights', amps: 30, gauge: '12'));
    final b = store.breakerOf(1)!;
    expect(store.torqueOf(b), isNull);
    store.setDefaultTorque(GaugeRange.small, 36);
    expect(store.torqueOf(b), 36);
    expect(store.torqueText(36), '36 lb-in');
    store.setNewtonMeters(true);
    expect(store.torqueText(36), '4.1 N·m');
    expect(store.necWarning(b), 20);
    store.setNecCheck(false);
    expect(store.necWarning(b), isNull);

    store.clearLabels();
    expect(store.breakerOf(1)!.label, '');
    expect(store.breakerOf(1)!.amps, 30);

    store.setTorqued(store.breakerOf(1)!, true);
    expect(store.breakerOf(1)!.torqued, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('panels'), contains('"torques"'));
  });

  testWidgets('breaker sheet records amps and wire and warns about NEC 240.4(D)', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.saveBreaker([7], 'Kitchen');
    await tester.pump();
    await tester.longPress(find.text('Kitchen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('30').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('30').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('12').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('12').last);
    await tester.pumpAndSettle();
    expect(store.breakerOf(7)!.amps, 30);
    expect(store.breakerOf(7)!.gauge, '12');
    expect(store.breakerOf(7)!.label, 'Kitchen');
    expect(find.textContaining('240.4(D)'), findsWidgets);
  });

  testWidgets('wires view and directory show the breaker data', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.putBreaker(const Breaker(1, 1, 'Lights', amps: 20, gauge: '12', torque: 25));
    await tester.pump();
    await tester.tap(find.text('Wires & torque'));
    await tester.pumpAndSettle();
    expect(store.wiresView, isTrue);
    expect(find.text('#12 Cu'), findsOneWidget);
    expect(find.text('25 lb-in'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Panel directory'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 tightened'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 tightened'), findsOneWidget);
    expect(store.breakerOf(1)!.torqued, isTrue);
  });

  testWidgets('first run shows the optional tutorial once', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'), tutorial: true);
    expect(find.text('Welcome to Circuit Colors'), findsOneWidget);
    await tester.tap(find.text('Show me how'));
    await tester.pumpAndSettle();
    expect(find.text('This is your panel'), findsOneWidget);
    expect(find.text('Step 1 of 13'), findsOneWidget);
    expect(find.image(const AssetImage('assets/tutorial/en/panel.webp')), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Step 13 of 13'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(store.tutorialSeen, isTrue);
    expect(find.text('Main panel'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('tutorialSeen'), isTrue);
  });

  testWidgets('tutorial can be skipped and opened again from Settings', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('es'), tutorial: true);
    await tester.tap(find.text('Saltar').last);
    await tester.pumpAndSettle();
    expect(store.tutorialSeen, isTrue);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver a hacer el tutorial'));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenido a Circuit Colors'), findsOneWidget);
  });

  testWidgets('circuit style is Strip by default and can be changed in Settings', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('es'));
    expect(store.cardStyle, CardStyle.strip);
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('ESTILO DE LOS CIRCUITOS'), findsOneWidget);
    for (final (name, style) in [
      ('Punto', CardStyle.dot),
      ('Por fila', CardStyle.row),
      ('Equilibrado', CardStyle.mirror),
      ('Clásico', CardStyle.classic),
      ('Franja', CardStyle.strip),
    ]) {
      await tester.scrollUntilVisible(
        find.text(name),
        150,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(store.cardStyle, style);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('cardStyle'), style.name);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Ajustes'));
      await tester.pumpAndSettle();
    }
    // Label shown in the new styles; empty circuits say so.
    store.putBreaker(const Breaker(3, 1, 'Cocina'));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.text('Cocina'), findsWidgets);
    expect(find.text('Sin etiqueta'), findsWidgets);
  });

  testWidgets('tapping outside the cards clears the selected circuit', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.select(5);
    await tester.pumpAndSettle();
    expect(store.selected, 5);
    await tester.tap(find.text('A').first);
    await tester.pumpAndSettle();
    expect(store.selected, isNull);
  });

  testWidgets('poles of another multi-pole breaker are not offered to join', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.saveBreaker([9, 11], 'Dryer');
    store.select(7);
    await tester.pump();
    await tester.tap(find.text('Breaker'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Circuit 5, .*Tap to join')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Circuit 3, .*Tap to join')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Circuit (9|11), .*\.')), findsNothing);
    expect(store.breakerOf(9)!.poles, 2);
  });

  testWidgets('breaker notes are saved while typing, marked in the panel and exported', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    store.select(5);
    await tester.pump();
    await tester.tap(find.text('Breaker'));
    await tester.pumpAndSettle();
    final notes = find.widgetWithText(TextField, 'Ex.: shares a neutral with 14');
    await tester.ensureVisible(notes);
    await tester.pumpAndSettle();
    await tester.enterText(notes, 'Shares neutral, "old" wire');
    await tester.pump();
    expect(store.breakerOf(5)!.notes, 'Shares neutral, "old" wire');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('panels'), contains('Shares neutral'));
    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Circuit 5, .*Has notes')), findsOneWidget);
    final csv = panelCsv(lookupAppLocalizations(const Locale('en')), store);
    expect(csv.split('\r\n').first, endsWith(',Notes'));
    expect(csv, contains('"Shares neutral, ""old"" wire"'));
  });

  testWidgets('dark theme is picked in Settings, persists and recolors the app', (tester) async {
    final store = await pumpApp(tester, locale: const Locale('en'));
    expect(store.theme, AppTheme.system);
    expect(C.dark, isFalse);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(store.theme, AppTheme.dark);
    expect(C.dark, isTrue);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(Theme.of(tester.element(find.byWidget(scaffold))).brightness, Brightness.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme'), 'dark');
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(C.dark, isFalse);
  });

  testWidgets('automatic theme follows the phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, locale: const Locale('en'));
    expect(C.dark, isTrue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(C.dark, isFalse);
  });

  // After a live switch no text may keep a color of the other palette (a
  // style cached in a static or top-level final would).
  for (final screen in ['Panel', 'Settings', 'Search', 'Colors', 'Breaker']) {
    testWidgets('switching theme live recolors every text on $screen', (tester) async {
      Set<Color> palette(bool dark) {
        final was = C.dark;
        C.dark = dark;
        final p = {
          C.ink, C.onInk, C.header, C.inkDeep, C.inkSoft, C.amberSoft, C.amberChip, C.bg, C.card, C.sheet, //
          C.line, C.lineStrong, C.muted, C.faint, C.noLabel, C.chip, C.chipStrong, C.rowAlt, C.badgeText, //
          C.warnBg, C.warnText, C.poleBorder, C.poleDivider,
        };
        C.dark = was;
        return p;
      }

      final light = palette(false), dark = palette(true);
      final store = await pumpApp(tester, locale: const Locale('en'), prefs: {'theme': 'dark'});
      switch (screen) {
        case 'Settings':
          await tester.tap(find.bySemanticsLabel('Settings'));
        case 'Search' || 'Colors':
          await tester.tap(find.text(screen).last);
        case 'Breaker':
          store.select(7);
          await tester.pump();
          await tester.tap(find.text('Breaker'));
      }
      await tester.pumpAndSettle();
      for (final toDark in [false, true]) {
        store.setTheme(toDark ? AppTheme.dark : AppTheme.light);
        await tester.pumpAndSettle();
        final wrong = toDark ? light.difference(dark) : dark.difference(light);
        final bad = <String>[];
        for (final e in find.byType(RichText, skipOffstage: false).evaluate()) {
          // Text on fixed-color surfaces (wire colors, amber, the header) is
          // the same in both themes.
          var fixed = false;
          Color? fill;
          e.visitAncestorElements((a) {
            final w = a.widget;
            if (fill == null && w is DecoratedBox && w.decoration is BoxDecoration) {
              fill = (w.decoration as BoxDecoration).color;
            }
            fixed = const {'WirePill', 'PrimaryButton', '_Header'}.contains(w.runtimeType.toString());
            return !fixed;
          });
          if (wirePalette.any((w) => w.color == fill)) fixed = true;
          if (fixed) continue;
          (e.widget as RichText).text.visitChildren((span) {
            final c = span.style?.color;
            if (span is TextSpan && span.text != null && wrong.contains(c)) bad.add('"${span.text}" $c');
            return true;
          });
        }
        expect(bad, isEmpty, reason: toDark ? 'light colors left in dark' : 'dark colors left in light');
      }
    });
  }
}
