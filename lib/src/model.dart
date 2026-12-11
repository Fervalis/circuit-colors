import 'package:material_ui/material_ui.dart';

/// A wire insulation color from the palette.
class WireColor {
  const WireColor(this.id, this.color, {this.reserved});

  /// Stable id; also the key of its translated name (`wireColor`).
  final String id;
  final Color color;

  /// Why the color can't be a phase ('neutral' or 'ground'), or null.
  final String? reserved;

  /// Text color readable on top of [color].
  Color get onColor => color.computeLuminance() > 0.35 ? const Color(0xFF15233F) : Colors.white;
}

const List<WireColor> wirePalette = [
  WireColor('black', Color(0xFF1B1B1F)),
  WireColor('red', Color(0xFFD32F2F)),
  WireColor('blue', Color(0xFF1F5BD6)),
  WireColor('brown', Color(0xFF7B4A2B)),
  WireColor('orange', Color(0xFFEF7D16)),
  WireColor('yellow', Color(0xFFF5C400)),
  WireColor('purple', Color(0xFF7B3FA6)),
  WireColor('pink', Color(0xFFE86AA6)),
  WireColor('tan', Color(0xFFC9A57A)),
  WireColor('white', Color(0xFFFFFFFF), reserved: 'neutral'),
  WireColor('gray', Color(0xFF9AA1AD), reserved: 'neutral'),
  WireColor('green', Color(0xFF2E8B4E), reserved: 'ground'),
];

WireColor wireById(String id) => wirePalette.firstWhere((c) => c.id == id, orElse: () => wirePalette.first);

const phaseLetters = ['A', 'B', 'C'];

/// A named set of phase colors (2 or 3 phases).
class PhaseScheme {
  const PhaseScheme({
    required this.id,
    required this.name,
    required this.voltage,
    required this.colorIds,
    this.builtIn = false,
  });

  final String id;

  /// User-given name; empty for built-in and sample schemes, whose name is
  /// translated from [id] (see `schemeName` in ui.dart).
  final String name;

  /// Display voltage such as "120/208 V".
  final String voltage;
  final List<String> colorIds;
  final bool builtIn;

  int get phases => colorIds.length;
  List<WireColor> get colors => colorIds.map(wireById).toList();

  PhaseScheme copyWith({String? name, String? voltage, List<String>? colorIds}) => PhaseScheme(
    id: id,
    name: name ?? this.name,
    voltage: voltage ?? this.voltage,
    colorIds: colorIds ?? this.colorIds,
    builtIn: builtIn,
  );

  Map<String, Object> toJson() => {'id': id, 'name': name, 'voltage': voltage, 'colors': colorIds};

  static PhaseScheme fromJson(Map<String, dynamic> j) => PhaseScheme(
    id: j['id'] as String,
    name: j['name'] as String,
    voltage: j['voltage'] as String,
    colorIds: (j['colors'] as List).cast<String>(),
  );
}

const lowDefault = PhaseScheme(
  id: 'std-low',
  name: '',
  voltage: '120/208 V',
  colorIds: ['black', 'red', 'blue'],
  builtIn: true,
);

const highDefault = PhaseScheme(
  id: 'std-high',
  name: '',
  voltage: '277/480 V',
  colorIds: ['brown', 'yellow', 'purple'],
  builtIn: true,
);

/// Custom schemes created on first launch as examples.
const sampleCustomSchemes = [
  PhaseScheme(id: 'sample-orange', name: '', voltage: '277/480 V', colorIds: ['brown', 'orange', 'yellow']),
  PhaseScheme(id: 'sample-res', name: '', voltage: '120/240 V', colorIds: ['black', 'red']),
];

/// Position of a circuit in a standard US panel: odd numbers on the left,
/// even on the right, both numbers of a row on the same phase, and phases
/// repeating every [phases] rows.
class CircuitInfo {
  CircuitInfo(this.number, this.scheme)
    : row = (number + 1) ~/ 2,
      phaseIndex = (((number + 1) ~/ 2) - 1) % scheme.phases;

  final int number;
  final PhaseScheme scheme;
  final int row;
  final int phaseIndex;

  bool get isLeft => number.isOdd;
  String get phase => phaseLetters[phaseIndex];
  String get line => 'L${phaseIndex + 1}';
  WireColor get wire => scheme.colors[phaseIndex];
  int get rowPartner => isLeft ? number + 1 : number - 1;
}

/// Circuits taken by a breaker of [poles] poles placed at [start]: same side,
/// stepping by 2. Shifted down when it would run past [count].
List<int> breakerCircuits(int start, int poles, int count) {
  var first = start;
  while (first + 2 * (poles - 1) > count && first - 2 >= 1) {
    first -= 2;
  }
  return [for (var i = 0; i < poles; i++) first + 2 * i].where((n) => n >= 1 && n <= count).toList();
}

/// "120/208 V" -> ("120", "208"): line-to-neutral and line-to-line volts.
(String, String)? parseVoltage(String voltage) {
  final m = RegExp(r'^\s*(\d+)\s*/\s*(\d+)').firstMatch(voltage);
  return m == null ? null : (m[1]!, m[2]!);
}

/// Rounds a circuit count up to a full row and clamps it.
int normalizeCount(int n) {
  final c = n.clamp(2, maxCircuits);
  return c.isOdd ? c + 1 : c;
}

const maxCircuits = 998;
const defaultCircuits = 48;
