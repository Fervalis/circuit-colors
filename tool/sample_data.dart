// Shared by the screenshot generators in tool/tutorial and tool/store.
import 'dart:convert';

import 'package:flutter/services.dart';

/// Sample panels for screenshots: what an electrician would have entered.
Map<String, Object> samplePrefs(String lang, {String theme = 'light'}) {
  final es = lang == 'es';
  Map<String, Object> b(
    int first,
    int poles,
    String label,
    int amps,
    String gauge, {
    double? torque,
    bool done = false,
  }) => {
    'first': first,
    'poles': poles,
    'label': label,
    'amps': amps,
    'gauge': gauge,
    'torque': ?torque,
    if (done) 'torquedAt': '2026-12-10T09:00:00.000',
  };
  final breakers = [
    b(1, 1, es ? 'Luces del pasillo' : 'Hallway lights', 15, '14', torque: 20, done: true),
    b(2, 3, es ? 'Aire acondicionado' : 'Air conditioner', 40, '8', done: true),
    b(3, 1, es ? 'Enchufes oficina' : 'Office outlets', 20, '12', done: true),
    b(7, 2, es ? 'Calentador de agua' : 'Water heater', 30, '10', torque: 35),
    b(8, 1, es ? 'Cocina' : 'Kitchen', 20, '12', done: true),
    b(10, 1, es ? 'Refrigerador' : 'Refrigerator', 20, '12'),
    b(13, 3, es ? 'Ascensor' : 'Elevator', 60, '6'),
    b(14, 1, es ? 'Lavadora' : 'Washer', 20, '12'),
  ];
  final panels = [
    {
      'id': 'main',
      'name': '',
      'count': 42,
      'voltage': 'low',
      'brand': 'Square D QO',
      'breakers': breakers,
      'torques': {'small': 25.0, 'medium': 40.0},
    },
    {'id': 'p2', 'name': es ? 'Panel azotea' : 'Roof panel', 'count': 30, 'voltage': 'high', 'breakers': <Object>[]},
  ];
  return {'tutorialSeen': true, 'panels': jsonEncode(panels), 'currentPanel': 'main', 'language': lang, 'theme': theme};
}

/// The app font, which tests otherwise draw as boxes.
Future<void> loadFonts() async {
  final lato = FontLoader('Lato');
  for (final w in ['Regular', 'Bold', 'Black']) {
    lato.addFont(rootBundle.load('assets/fonts/Lato-$w.ttf'));
  }
  await lato.load();
}
