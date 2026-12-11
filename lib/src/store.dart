import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'model.dart';

enum Voltage { low, high }

/// App state, saved to shared preferences on every change.
class AppStore extends ChangeNotifier {
  AppStore(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  int _count = defaultCircuits;
  Voltage _voltage = Voltage.low;
  List<PhaseScheme> _custom = [...sampleCustomSchemes];
  String _lowId = lowDefault.id;
  String _highId = highDefault.id;
  Map<int, String> _labels = {};
  String? _language;
  bool _keepScreenOn = true;
  int? selected;

  /// Language chosen in Settings ('en', 'es'), or null to follow the phone.
  String? get language => _language;

  /// Keep the screen on while the app is open (on by default).
  bool get keepScreenOn => _keepScreenOn;

  int get count => _count;
  Voltage get voltage => _voltage;
  List<PhaseScheme> get customSchemes => List.unmodifiable(_custom);
  List<PhaseScheme> get allSchemes => [lowDefault, highDefault, ..._custom];
  PhaseScheme get lowScheme => _byId(_lowId) ?? lowDefault;
  PhaseScheme get highScheme => _byId(_highId) ?? highDefault;
  PhaseScheme get scheme => _voltage == Voltage.low ? lowScheme : highScheme;

  PhaseScheme? _byId(String id) {
    for (final s in allSchemes) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Which selector buttons ("Bajo"/"Alto") use [s].
  bool usedAsLow(PhaseScheme s) => lowScheme.id == s.id;
  bool usedAsHigh(PhaseScheme s) => highScheme.id == s.id;

  String? labelOf(int n) => _labels[n];

  void _load() {
    _count = normalizeCount(_prefs.getInt('count') ?? defaultCircuits);
    _voltage = _prefs.getString('voltage') == 'high' ? Voltage.high : Voltage.low;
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
    final labels = _prefs.getString('labels');
    if (labels != null) {
      try {
        _labels = (jsonDecode(labels) as Map<String, dynamic>).map(
          (k, v) => MapEntry(int.parse(k), v as String),
        );
      } catch (_) {
        _labels = {};
      }
    }
  }

  /// 1.0.0 saved the sample schemes with fixed Spanish names; from 1.1.0
  /// an empty name means "translate it".
  static PhaseScheme _migrate(PhaseScheme s) {
    const old = {'sample-orange': 'Alto · variante naranja', 'sample-res': 'Residencial'};
    return old[s.id] == s.name ? s.copyWith(name: '') : s;
  }

  void _save() {
    _prefs
      ..setInt('count', _count)
      ..setString('voltage', _voltage.name)
      ..setString('customSchemes', jsonEncode(_custom.map((s) => s.toJson()).toList()))
      ..setString('lowId', _lowId)
      ..setString('highId', _highId)
      ..setString('labels', jsonEncode(_labels.map((k, v) => MapEntry('$k', v))))
      ..setBool('keepScreenOn', _keepScreenOn);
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

  void setCount(int n) {
    _count = normalizeCount(n);
    if (selected != null && selected! > _count) selected = null;
    _save();
  }

  void setVoltage(Voltage v) {
    _voltage = v;
    _save();
  }

  void toggleVoltage() => setVoltage(_voltage == Voltage.low ? Voltage.high : Voltage.low);

  void select(int? n) {
    selected = n;
    notifyListeners();
  }

  void setLabel(int n, String text) {
    final t = text.trim();
    if (t.isEmpty) {
      _labels.remove(n);
    } else {
      _labels[n] = t;
    }
    _save();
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

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  static AppStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
