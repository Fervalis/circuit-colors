import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'model.dart';

enum Voltage { low, high }

/// How the panel draws each circuit's wire color (Settings).
/// Light or dark colors; system follows the phone.
enum AppTheme { system, light, dark }

enum CardStyle { classic, dot, row, mirror, strip }

/// One saved panel: its name, size, selected voltage and breaker labels.
class PanelData {
  PanelData({
    required this.id,
    required this.name,
    this.count = defaultCircuits,
    this.voltage = Voltage.low,
    this.brand = '',
    Map<int, Breaker>? breakers,
    Map<GaugeRange, double>? defaultTorques,
  }) : breakers = breakers ?? {},
       defaultTorques = defaultTorques ?? {};

  final String id;

  /// Empty for the panel created from 1.3.0 data: shown as "Main panel".
  String name;
  int count;
  Voltage voltage;

  /// Brand and series of the panel's breakers, as on its label.
  String brand;

  /// Saved breakers, keyed by their first circuit.
  final Map<int, Breaker> breakers;

  /// Torque (lb-in) for breakers without their own, by wire size range.
  final Map<GaugeRange, double> defaultTorques;

  int get labelCount => breakers.values.where((b) => b.label.isNotEmpty && b.first <= count).length;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'count': count,
    'voltage': voltage.name,
    if (brand.isNotEmpty) 'brand': brand,
    'breakers': breakers.values.map((b) => b.toJson()).toList(),
    if (defaultTorques.isNotEmpty) 'torques': {for (final e in defaultTorques.entries) e.key.name: e.value},
  };

  factory PanelData.fromJson(Map<String, dynamic> j) => PanelData(
    id: j['id'] as String,
    name: (j['name'] as String?) ?? '',
    count: normalizeCount((j['count'] as int?) ?? defaultCircuits),
    voltage: j['voltage'] == 'high' ? Voltage.high : Voltage.low,
    brand: (j['brand'] as String?) ?? '',
    defaultTorques: {
      for (final e in ((j['torques'] as Map<String, dynamic>?) ?? const {}).entries)
        for (final r in GaugeRange.values)
          if (r.name == e.key) r: (e.value as num).toDouble(),
    },
    breakers: {
      for (final e in (j['breakers'] as List?) ?? const [])
        for (final b in [Breaker.fromJson(e as Map<String, dynamic>)]) b.first: b,
    },
  );
}

/// App state, saved to shared preferences on every change.
class AppStore extends ChangeNotifier {
  AppStore(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  List<PanelData> _panels = [];
  String _currentId = '';
  List<PhaseScheme> _custom = [...sampleCustomSchemes];
  String _lowId = lowDefault.id;
  String _highId = highDefault.id;
  String? _language;
  bool _keepScreenOn = true;
  bool _tutorialSeen = false;
  bool _newtonMeters = false;
  bool _necCheck = true;
  bool _wiresView = false;
  CardStyle _cardStyle = CardStyle.strip;
  AppTheme _theme = AppTheme.system;
  int? selected;

  /// Language chosen in Settings ('en', 'es'), or null to follow the phone.
  String? get language => _language;

  /// Keep the screen on while the app is open (on by default).
  bool get keepScreenOn => _keepScreenOn;

  /// The first-run tutorial was finished or skipped.
  bool get tutorialSeen => _tutorialSeen;

  /// Show torque in N·m instead of lb-in (values are kept in lb-in).
  bool get newtonMeters => _newtonMeters;

  /// Warn when a breaker is larger than NEC allows for its wire.
  bool get necCheck => _necCheck;

  /// The panel shows wire and torque data instead of phase colors.
  bool get wiresView => _wiresView;

  /// How the panel draws the wire colors.
  CardStyle get cardStyle => _cardStyle;

  /// Light, dark or following the phone.
  AppTheme get theme => _theme;

  /// Saved panels, in the order they were created.
  List<PanelData> get panels => List.unmodifiable(_panels);

  /// Photo files used by any breaker of any panel.
  Set<String> get usedPhotos => {
    for (final p in _panels)
      for (final b in p.breakers.values) ...b.photos,
  };

  /// The open panel: everything below (count, voltage, breakers) is its.
  PanelData get panel => _panels.firstWhere((p) => p.id == _currentId, orElse: () => _panels.first);

  int get count => panel.count;
  Voltage get voltage => panel.voltage;
  Map<int, Breaker> get _breakers => panel.breakers;
  List<PhaseScheme> get customSchemes => List.unmodifiable(_custom);
  List<PhaseScheme> get allSchemes => [lowDefault, highDefault, ..._custom];
  PhaseScheme get lowScheme => _byId(_lowId) ?? lowDefault;
  PhaseScheme get highScheme => _byId(_highId) ?? highDefault;
  PhaseScheme get scheme => voltage == Voltage.low ? lowScheme : highScheme;

  PhaseScheme? _byId(String id) {
    for (final s in allSchemes) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Which selector buttons ("Bajo"/"Alto") use [s].
  bool usedAsLow(PhaseScheme s) => lowScheme.id == s.id;
  bool usedAsHigh(PhaseScheme s) => highScheme.id == s.id;

  /// The saved breaker that takes circuit [n], if any.
  Breaker? breakerOf(int n) {
    for (final b in _breakers.values) {
      if (b.contains(n)) return b;
    }
    return null;
  }

  /// Label of the breaker that takes circuit [n], or null.
  String? labelOf(int n) {
    final l = breakerOf(n)?.label;
    return l == null || l.isEmpty ? null : l;
  }

  /// Saved breakers inside the panel, in circuit order.
  List<Breaker> get savedBreakers =>
      (_breakers.values.where((b) => b.first <= count).toList()..sort((a, b) => a.first.compareTo(b.first)));

  /// Breakers with wire or torque data: the panel directory.
  List<Breaker> get wiredBreakers => savedBreakers.where((b) => b.hasWireData).toList();

  /// The breaker's own torque, or the panel's default for its wire size.
  double? torqueOf(Breaker b) => b.torque ?? (b.gauge == null ? null : panel.defaultTorques[gaugeRange(b.gauge!)]);

  /// The NEC limit [b] goes over, if the notice is on.
  int? necWarning(Breaker b) => _necCheck ? b.necLimitExceeded : null;

  /// "36 lb-in" or "4.1 N·m", in the unit chosen in Settings.
  String torqueText(double lbIn) =>
      _newtonMeters ? '${formatNumber(lbIn * newtonMetersPerPoundInch)} N·m' : '${formatNumber(lbIn)} lb-in';

  /// Labeled breakers inside the panel, in circuit order.
  List<Breaker> get labeledBreakers =>
      (_breakers.values.where((b) => b.label.isNotEmpty && b.first <= count).toList()
        ..sort((a, b) => a.first.compareTo(b.first)));

  void _load() {
    final custom = _prefs.getString('customSchemes');
    if (custom != null) {
      try {
        _custom = (jsonDecode(custom) as List)
            .map((e) => _migrate(PhaseScheme.fromJson(e as Map<String, dynamic>)))
            .toList();
      } catch (_) {
        _custom = [...sampleCustomSchemes];
      }
    }
    _lowId = _prefs.getString('lowId') ?? lowDefault.id;
    _highId = _prefs.getString('highId') ?? highDefault.id;
    _language = _prefs.getString('language');
    _keepScreenOn = _prefs.getBool('keepScreenOn') ?? true;
    _tutorialSeen = _prefs.getBool('tutorialSeen') ?? false;
    _newtonMeters = _prefs.getString('torqueUnit') == 'nm';
    _necCheck = _prefs.getBool('necCheck') ?? true;
    _wiresView = _prefs.getBool('wiresView') ?? false;
    _cardStyle = CardStyle.values.asNameMap()[_prefs.getString('cardStyle')] ?? CardStyle.strip;
    _theme = AppTheme.values.asNameMap()[_prefs.getString('theme')] ?? AppTheme.system;
    final panels = _prefs.getString('panels');
    try {
      if (panels != null) {
        _panels = [for (final e in jsonDecode(panels) as List) PanelData.fromJson(e as Map<String, dynamic>)];
      }
    } catch (_) {
      _panels = [];
    }
    if (_panels.isEmpty) _panels = [_legacyPanel()];
    _currentId = _prefs.getString('currentPanel') ?? _panels.first.id;
  }

  /// Up to 1.3.0 there was one panel, saved in loose keys: it becomes the
  /// first panel, with its size, voltage and labels.
  PanelData _legacyPanel() {
    final p = PanelData(
      id: 'main',
      name: '',
      count: normalizeCount(_prefs.getInt('count') ?? defaultCircuits),
      voltage: _prefs.getString('voltage') == 'high' ? Voltage.high : Voltage.low,
    );
    try {
      final breakers = _prefs.getString('breakers');
      if (breakers != null) {
        for (final e in jsonDecode(breakers) as List) {
          final b = Breaker.fromJson(e as Map<String, dynamic>);
          p.breakers[b.first] = b;
        }
      } else {
        // Up to 1.2.0 labels were saved per circuit: each one becomes a 1-pole breaker.
        final labels = _prefs.getString('labels');
        if (labels != null) {
          (jsonDecode(labels) as Map<String, dynamic>).forEach((k, v) {
            final n = int.parse(k);
            p.breakers[n] = Breaker(n, 1, v as String);
          });
        }
      }
    } catch (_) {
      p.breakers.clear();
    }
    return p;
  }

  /// 1.0.0 saved the sample schemes with fixed Spanish names; from 1.1.0
  /// an empty name means "translate it".
  static PhaseScheme _migrate(PhaseScheme s) {
    const old = {'sample-orange': 'Alto · variante naranja', 'sample-res': 'Residencial'};
    return old[s.id] == s.name ? s.copyWith(name: '') : s;
  }

  void _save() {
    _prefs
      ..setString('panels', jsonEncode(_panels.map((p) => p.toJson()).toList()))
      ..setString('currentPanel', panel.id)
      ..setString('customSchemes', jsonEncode(_custom.map((s) => s.toJson()).toList()))
      ..setString('lowId', _lowId)
      ..setString('highId', _highId)
      ..setBool('keepScreenOn', _keepScreenOn)
      ..setBool('tutorialSeen', _tutorialSeen)
      ..setString('torqueUnit', _newtonMeters ? 'nm' : 'lbin')
      ..setBool('necCheck', _necCheck)
      ..setBool('wiresView', _wiresView)
      ..setString('cardStyle', _cardStyle.name)
      ..setString('theme', _theme.name);
    for (final legacy in const ['count', 'voltage', 'breakers', 'labels']) {
      _prefs.remove(legacy);
    }
    if (_language == null) {
      _prefs.remove('language');
    } else {
      _prefs.setString('language', _language!);
    }
    notifyListeners();
  }

  void setLanguage(String? code) {
    _language = code;
    _save();
  }

  void setKeepScreenOn(bool on) {
    _keepScreenOn = on;
    _save();
  }

  void setTutorialSeen() {
    if (_tutorialSeen) return;
    _tutorialSeen = true;
    _save();
  }

  void setNewtonMeters(bool on) {
    _newtonMeters = on;
    _save();
  }

  void setWiresView(bool on) {
    _wiresView = on;
    _save();
  }

  void setTheme(AppTheme theme) {
    _theme = theme;
    _save();
  }

  void setCardStyle(CardStyle style) {
    _cardStyle = style;
    _save();
  }

  void setNecCheck(bool on) {
    _necCheck = on;
    _save();
  }

  void setPanelBrand(String brand) {
    panel.brand = brand.trim();
    _save();
  }

  /// Sets (or clears, with null) the open panel's default torque, in lb-in.
  void setDefaultTorque(GaugeRange range, double? lbIn) {
    if (lbIn == null || lbIn <= 0) {
      panel.defaultTorques.remove(range);
    } else {
      panel.defaultTorques[range] = lbIn;
    }
    _save();
  }

  void setCount(int n) {
    panel.count = normalizeCount(n);
    if (selected != null && selected! > count) selected = null;
    _save();
  }

  void setVoltage(Voltage v) {
    panel.voltage = v;
    _save();
  }

  void toggleVoltage() => setVoltage(voltage == Voltage.low ? Voltage.high : Voltage.low);

  static String _newId() => 'p${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  /// Opens the panel [id].
  void openPanel(String id) {
    if (id == panel.id || !_panels.any((p) => p.id == id)) return;
    _currentId = id;
    selected = null;
    _save();
  }

  /// Creates an empty panel (48 circuits, low voltage) and opens it.
  void addPanel(String name) {
    final p = PanelData(id: _newId(), name: name.trim());
    _panels.add(p);
    openPanel(p.id);
  }

  /// Copies [source] (size, voltage and labels) as [name] and opens it.
  void duplicatePanel(PanelData source, String name) {
    final p = PanelData(
      id: _newId(),
      name: name.trim(),
      count: source.count,
      voltage: source.voltage,
      brand: source.brand,
      breakers: Map.of(source.breakers),
      defaultTorques: Map.of(source.defaultTorques),
    );
    _panels.insert(_panels.indexOf(source) + 1, p);
    openPanel(p.id);
  }

  void renamePanel(PanelData p, String name) {
    p.name = name.trim();
    _save();
  }

  /// Deletes [p] with its labels. The last panel can't be deleted.
  void deletePanel(PanelData p) {
    if (_panels.length < 2) return;
    final i = _panels.indexOf(p);
    _panels.remove(p);
    if (_currentId == p.id) {
      _currentId = _panels[i.clamp(0, _panels.length - 1)].id;
      selected = null;
    }
    _save();
  }

  void select(int? n) {
    selected = n;
    notifyListeners();
  }

  /// Saves [b] in the open panel. Any saved breaker sharing one of its
  /// circuits is replaced; an empty one (1 pole, no label, no data) is
  /// just removed.
  void putBreaker(Breaker b) {
    _breakers.removeWhere((_, old) => b.circuits.any(old.contains));
    if (!b.isEmpty) _breakers[b.first] = b;
    _save();
  }

  /// Saves the breaker on [circuits] (same side, step 2) with [label],
  /// keeping the wire data of the breaker that had its first circuit.
  void saveBreaker(List<int> circuits, String label) {
    if (circuits.isEmpty) return;
    final old = breakerOf(circuits.first);
    final base = old ?? Breaker(circuits.first, 1, '');
    putBreaker(base.copyWith(first: circuits.first, poles: circuits.length, label: label.trim()));
  }

  /// Marks [b] as tightened now, or not tightened.
  void setTorqued(Breaker b, bool done) => putBreaker(b.copyWith(torquedAt: () => done ? DateTime.now() : null));

  /// Deletes every label of the open panel; poles and wire data stay.
  void clearLabels() {
    for (final b in [..._breakers.values]) {
      _putQuiet(b.copyWith(label: ''));
    }
    _save();
  }

  void _putQuiet(Breaker b) {
    _breakers.remove(b.first);
    if (!b.isEmpty) _breakers[b.first] = b;
  }

  void assign(PhaseScheme s, {required bool low}) {
    if (low) {
      _lowId = s.id;
    } else {
      _highId = s.id;
    }
    _save();
  }

  /// Saves [s] (new or edited) and sets which selector buttons use it.
  void saveScheme(PhaseScheme s, {required bool asLow, required bool asHigh}) {
    final i = _custom.indexWhere((c) => c.id == s.id);
    if (i >= 0) {
      _custom[i] = s;
    } else {
      _custom.add(s);
    }
    if (asLow) {
      _lowId = s.id;
    } else if (_lowId == s.id) {
      _lowId = lowDefault.id;
    }
    if (asHigh) {
      _highId = s.id;
    } else if (_highId == s.id) {
      _highId = highDefault.id;
    }
    _save();
  }

  void deleteScheme(PhaseScheme s) {
    _custom.removeWhere((c) => c.id == s.id);
    if (_lowId == s.id) _lowId = lowDefault.id;
    if (_highId == s.id) _highId = highDefault.id;
    _save();
  }
}

/// Gives the widget tree access to the [AppStore].
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child}) : super(notifier: store);

  static AppStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  static AppStore read(BuildContext context) => context.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
