// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Circuit Colors';

  @override
  String get tabPanel => 'Panel';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabColors => 'Colors';

  @override
  String get panelThreePhase => 'Three-phase panel';

  @override
  String get panelTwoPhase => 'Split-phase panel';

  @override
  String circuitsCount(int count) {
    return '$count circuits';
  }

  @override
  String lowButton(String voltage) {
    return 'Low · $voltage';
  }

  @override
  String highButton(String voltage) {
    return 'High · $voltage';
  }

  @override
  String get oddsLeft => 'Odd (left)';

  @override
  String get evensRight => 'Even (right)';

  @override
  String get phaseColumn => 'Phase';

  @override
  String get resizePanel => 'Change panel size';

  @override
  String get colorSchemes => 'Color schemes';

  @override
  String circuitSemantics(int number, String phase, String color) {
    return 'Circuit $number, phase $phase, $color';
  }

  @override
  String circuitTitle(int number, String color) {
    return 'Circuit $number · $color';
  }

  @override
  String circuitSubtitle(String phase, String side, int row) {
    return 'Phase $phase · $side · row $row';
  }

  @override
  String get sideLeft => 'left';

  @override
  String get sideRight => 'right';

  @override
  String get sideLeftCap => 'Left';

  @override
  String get sideRightCap => 'Right';

  @override
  String get breaker => 'Breaker';

  @override
  String phaseLabel(String phase) {
    return 'Phase $phase';
  }

  @override
  String detailPosition(String side, int row, String line) {
    return '$side · row $row · $line';
  }

  @override
  String voltageDetail(String lineToNeutral, String lineToLine) {
    return '$lineToNeutral V to neutral · $lineToLine V phase to phase';
  }

  @override
  String poles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poles',
      one: '1 pole',
    );
    return '$_temp0';
  }

  @override
  String get polesGroup => 'Number of poles';

  @override
  String summaryOnePole(int number) {
    return 'A 1-pole breaker takes only circuit $number.';
  }

  @override
  String summaryTwoPoles(String numbers, String first, String second) {
    return 'A 2-pole breaker takes $numbers and uses phases $first and $second.';
  }

  @override
  String summaryThreePoles(String numbers) {
    return 'A 3-pole breaker takes $numbers and uses all three phases.';
  }

  @override
  String get labelOptional => 'Label (optional)';

  @override
  String get labelHint => 'e.g. RTU-2 · roof';

  @override
  String get share => 'Share';

  @override
  String get done => 'Done';

  @override
  String shareCircuit(int number, String phase, String line, String color) {
    return 'Circuit $number: phase $phase ($line) · $color';
  }

  @override
  String shareLabel(String label) {
    return 'Label: $label';
  }

  @override
  String get searchTitle => 'Find circuit';

  @override
  String voltageChipSemantics(String voltage) {
    return 'Voltage $voltage, tap to change';
  }

  @override
  String get numberShort => 'No.';

  @override
  String ofCount(int count) {
    return 'of $count';
  }

  @override
  String get typeNumber => 'Type a circuit number';

  @override
  String panelHas(int count) {
    return 'The panel has $count circuits';
  }

  @override
  String outOfPanel(int number) {
    return 'Circuit $number is outside it. You can extend the panel up to that number.';
  }

  @override
  String extendTo(int count) {
    return 'Extend to $count';
  }

  @override
  String sharesRow(int number) {
    return 'Shares the row with $number';
  }

  @override
  String get lastCircuitOfPanel => 'Last circuit of the panel';

  @override
  String get clear => 'Clear';

  @override
  String get clearAll => 'Clear all';

  @override
  String get deleteDigit => 'Delete one digit';

  @override
  String get back => 'Back';

  @override
  String get sizeTitle => 'Panel size';

  @override
  String get circuitCountLabel => 'Number of circuits';

  @override
  String get removeRow => 'Remove a row (2 circuits)';

  @override
  String get addRow => 'Add a row (2 circuits)';

  @override
  String get sizeHelp =>
      'The buttons add or remove one row. If you type an odd number, the row is completed up to the next even number.';

  @override
  String get commonSizes => 'Common sizes';

  @override
  String get preview => 'Preview';

  @override
  String get rows => 'Rows';

  @override
  String get lastCircuit => 'Last circuit';

  @override
  String get reset => 'Reset';

  @override
  String applyCount(int count) {
    return 'Apply $count circuits';
  }

  @override
  String get schemesSubtitle =>
      'Choose which ones the panel\'s voltage selector shows.';

  @override
  String get standard => 'Standard';

  @override
  String get custom => 'Custom';

  @override
  String get newScheme => 'New scheme';

  @override
  String phasesCount(int count) {
    return '$count phases';
  }

  @override
  String get inUseLow => 'In use · Low';

  @override
  String get inUseHigh => 'In use · High';

  @override
  String get inUseBoth => 'In use · Low & High';

  @override
  String get notEditable => 'can\'t be edited';

  @override
  String get useAsLow => 'Use for the Low button';

  @override
  String get useAsHigh => 'Use for the High button';

  @override
  String get duplicateEdit => 'Duplicate and edit';

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String get editScheme => 'Edit scheme';

  @override
  String get save => 'Save';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'e.g. Building B';

  @override
  String get voltage => 'Voltage';

  @override
  String get phases => 'Phases';

  @override
  String get useAs => 'Use as';

  @override
  String get lowShort => 'Low';

  @override
  String get highShort => 'High';

  @override
  String get tapPhase => 'Tap a phase and pick its color';

  @override
  String colorForPhase(String phase) {
    return 'Color for phase $phase';
  }

  @override
  String get reservedNote =>
      'White, gray and green are locked: they\'re reserved for neutral and ground.';

  @override
  String reservedColor(String color, String use) {
    String _temp0 = intl.Intl.selectLogic(use, {
      'neutral': 'neutral',
      'other': 'ground',
    });
    return '$color ($_temp0)';
  }

  @override
  String get deleteScheme => 'Delete scheme';

  @override
  String get deleteConfirmTitle => 'Delete scheme?';

  @override
  String deleteConfirmBody(String name) {
    return '“$name” will be removed from this phone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get needName => 'Give the scheme a name.';

  @override
  String get distinctColors => 'Each phase needs a different color.';

  @override
  String schemeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'std_low': 'Low voltage',
      'std_high': 'High voltage',
      'sample_orange': 'High · orange variant',
      'sample_res': 'Residential',
      'other': 'Scheme',
    });
    return '$_temp0';
  }

  @override
  String wireColor(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'black': 'Black',
      'red': 'Red',
      'blue': 'Blue',
      'brown': 'Brown',
      'orange': 'Orange',
      'yellow': 'Yellow',
      'purple': 'Purple',
      'pink': 'Pink',
      'tan': 'Tan',
      'white': 'White',
      'gray': 'Gray',
      'green': 'Green',
      'other': 'Color',
    });
    return '$_temp0';
  }

  @override
  String sideRow(String side, int row) {
    return '$side · row $row';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageAuto => 'Automatic (phone language)';

  @override
  String get screen => 'Screen';

  @override
  String get keepScreenOn => 'Keep the screen on';

  @override
  String get keepScreenOnHelp =>
      'While the app is open, so it doesn\'t turn off in front of the panel.';

  @override
  String get about => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get freeSoftware =>
      'Free software under the GNU GPL v3 license. Free of charge, no ads.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get copied => 'Link copied';

  @override
  String get licenses => 'Licenses';
}
