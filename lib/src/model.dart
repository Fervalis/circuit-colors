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

/// A breaker the user saved: its first circuit, its poles and its label,
/// plus the wire and torque data written for it. The poles take [first],
/// first + 2, first + 4 (same side of the panel).
class Breaker {
  const Breaker(
    this.first,
    this.poles,
    this.label, {
    this.amps,
    this.gauge,
    this.aluminum = false,
    this.torque,
    this.torquedAt,
    this.necReviewed = false,
    this.notes = '',
    this.photos = const [],
  });
  final int first;
  final int poles;
  final String label;

  /// Breaker rating in amperes.
  final int? amps;

  /// Wire size as written: '14'…'4/0' (AWG) or '250'… (kcmil).
  final String? gauge;

  /// Aluminum wire instead of copper.
  final bool aluminum;

  /// Torque from the manufacturer, always in lb-in (shown in N·m on request).
  final double? torque;

  /// When it was tightened with a torque tool; null if not yet.
  final DateTime? torquedAt;

  /// The NEC wire-size notice was checked: an exception applies (motor, A/C…).
  final bool necReviewed;

  /// Free notes ("shares a neutral with 14").
  final String notes;

  /// File names of the photos taken for this breaker (see photoFile).
  final List<String> photos;

  List<int> get circuits => [for (var i = 0; i < poles; i++) first + 2 * i];
  bool contains(int n) => n >= first && n <= first + 2 * (poles - 1) && (n - first).isEven;

  bool get torqued => torquedAt != null;
  bool get hasWireData => amps != null || gauge != null || torque != null || torqued;

  /// Nothing worth saving: a 1-pole breaker with no label and no data.
  bool get isEmpty => poles == 1 && label.isEmpty && !hasWireData && notes.isEmpty && photos.isEmpty;

  /// The NEC limit this breaker goes over, if any (and not reviewed).
  int? get necLimitExceeded {
    if (amps == null || gauge == null || necReviewed) return null;
    final max = breakerMax(gauge!, aluminum: aluminum);
    return max != null && amps! > max ? max : null;
  }

  Breaker copyWith({
    int? first,
    int? poles,
    String? label,
    int? Function()? amps,
    String? Function()? gauge,
    bool? aluminum,
    double? Function()? torque,
    DateTime? Function()? torquedAt,
    bool? necReviewed,
    String? notes,
    List<String>? photos,
  }) => Breaker(
    first ?? this.first,
    poles ?? this.poles,
    label ?? this.label,
    amps: amps == null ? this.amps : amps(),
    gauge: gauge == null ? this.gauge : gauge(),
    aluminum: aluminum ?? this.aluminum,
    torque: torque == null ? this.torque : torque(),
    torquedAt: torquedAt == null ? this.torquedAt : torquedAt(),
    necReviewed: necReviewed ?? this.necReviewed,
    notes: notes ?? this.notes,
    photos: photos ?? this.photos,
  );

  Map<String, dynamic> toJson() => {
    'first': first,
    'poles': poles,
    'label': label,
    if (amps != null) 'amps': amps,
    if (gauge != null) 'gauge': gauge,
    if (aluminum) 'al': true,
    if (torque != null) 'torque': torque,
    if (torquedAt != null) 'torquedAt': torquedAt!.toIso8601String(),
    if (necReviewed) 'necReviewed': true,
    if (notes.isNotEmpty) 'notes': notes,
    if (photos.isNotEmpty) 'photos': photos,
  };

  factory Breaker.fromJson(Map<String, dynamic> j) => Breaker(
    j['first'] as int,
    (j['poles'] as int).clamp(1, 3),
    (j['label'] as String?) ?? '',
    amps: j['amps'] as int?,
    gauge: j['gauge'] as String?,
    aluminum: j['al'] == true,
    torque: (j['torque'] as num?)?.toDouble(),
    torquedAt: DateTime.tryParse((j['torquedAt'] as String?) ?? ''),
    necReviewed: j['necReviewed'] == true,
    notes: (j['notes'] as String?) ?? '',
    photos: [for (final p in (j['photos'] as List?) ?? const []) p as String],
  );
}

/// Breaker ratings offered as buttons; "Other" takes any value.
const commonAmps = [15, 20, 30, 40, 50, 60];

/// Wire sizes offered as buttons, then the rest under "More".
const commonGauges = ['14', '12', '10', '8', '6', '4'];
const moreGauges = ['3', '2', '1', '1/0', '2/0', '3/0', '4/0', '250', '300', '350', '400', '500', '600', '750'];

/// kcmil sizes are written as plain numbers of 250 and up.
bool isKcmil(String gauge) => (int.tryParse(gauge) ?? 0) >= 250;

/// "12 AWG", "1/0 AWG", "250 kcmil".
String gaugeLong(String gauge) => isKcmil(gauge) ? '$gauge kcmil' : '$gauge AWG';

/// "#12", "#1/0", "250 kcmil": how it is written on the job.
String gaugeShort(String gauge) => isKcmil(gauge) ? '$gauge kcmil' : '#$gauge';

/// NEC 240.4(D), small conductors: the largest breaker that may protect
/// 14–10 AWG wire unless 240.4(E) or (G) allows more (motors, A/C, taps…).
/// Null when the rule doesn't cover that size.
int? smallConductorMax(String gauge, {required bool aluminum}) =>
    aluminum ? const {'12': 15, '10': 25}[gauge] : const {'14': 15, '12': 20, '10': 30}[gauge];

/// NEC Table 310.16, 75 °C column (the usual rating of breaker terminals,
/// 110.14(C)): ampacity of not more than three current-carrying conductors
/// at 30 °C, before any adjustment or correction.
const _ampacityCu = {
  '8': 50, '6': 65, '4': 85, '3': 100, '2': 115, '1': 130, '1/0': 150, '2/0': 175, '3/0': 200, '4/0': 230, //
  '250': 255, '300': 285, '350': 310, '400': 335, '500': 380, '600': 420, '750': 475,
};
const _ampacityAl = {
  '8': 40, '6': 50, '4': 65, '3': 75, '2': 90, '1': 100, '1/0': 120, '2/0': 135, '3/0': 155, '4/0': 180, //
  '250': 205, '300': 230, '350': 250, '400': 270, '500': 310, '600': 340, '750': 385,
};

/// Ampacity of 8 AWG and larger wire, from Table 310.16 at 75 °C.
int? wireAmpacity(String gauge, {required bool aluminum}) => (aluminum ? _ampacityAl : _ampacityCu)[gauge];

/// Standard breaker ratings up to 800 A, NEC 240.6(A).
const standardAmps = [
  10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 110, 125, 150, 175, 200, //
  225, 250, 300, 350, 400, 450, 500, 600, 700, 800,
];

/// The largest breaker NEC allows on [gauge] wire, without exceptions:
/// 240.4(D) for 14–10 AWG; for larger wire, the 310.16 ampacity at 75 °C,
/// rounded up to the next standard rating as 240.4(B) permits.
/// Null for sizes the app has no rule for (such as 14 AWG aluminum).
int? breakerMax(String gauge, {required bool aluminum}) {
  final small = smallConductorMax(gauge, aluminum: aluminum);
  if (small != null) return small;
  final ampacity = wireAmpacity(gauge, aluminum: aluminum);
  if (ampacity == null) return null;
  return standardAmps.firstWhere((a) => a >= ampacity);
}

/// Wire size ranges that share a default torque in a panel.
enum GaugeRange { small, medium, large }

/// 14–10 AWG, 8–4 AWG, 3 AWG and larger.
GaugeRange gaugeRange(String gauge) => switch (gauge) {
  '14' || '12' || '10' => GaugeRange.small,
  '8' || '6' || '4' => GaugeRange.medium,
  _ => GaugeRange.large,
};

/// lb-in to N·m.
const newtonMetersPerPoundInch = 0.112985;

/// "36", "4.1": at most one decimal, no trailing zero.
String formatNumber(double v) {
  final r = (v * 10).round() / 10;
  return r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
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
