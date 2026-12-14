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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count poles', one: '1 pole');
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
  String get schemesSubtitle => 'Choose which ones the panel\'s voltage selector shows.';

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
  String get reservedNote => 'White, gray and green are locked: they\'re reserved for neutral and ground.';

  @override
  String reservedColor(String color, String use) {
    String _temp0 = intl.Intl.selectLogic(use, {'neutral': 'neutral', 'other': 'ground'});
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
  String get keepScreenOnHelp => 'While the app is open, so it doesn\'t turn off in front of the panel.';

  @override
  String get about => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get freeSoftware => 'Free software under the GNU GPL v3 license. Free of charge, no ads.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get copied => 'Link copied';

  @override
  String get licenses => 'Licenses';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get clearLabel => 'Clear label';

  @override
  String get labelAutosave => 'Saved automatically with the breaker\'s poles.';

  @override
  String directoryTitle(int count) {
    return 'Panel directory · $count circuits';
  }

  @override
  String get feedback => 'Suggestions';

  @override
  String get feedbackHelp => 'Ideas, a color code your area uses, or something that doesn\'t work: we read everything.';

  @override
  String get sendSuggestion => 'Send a suggestion by email';

  @override
  String get reportIssue => 'Report a problem on GitHub';

  @override
  String suggestionSubject(String version) {
    return 'Circuit Colors $version: suggestion';
  }

  @override
  String get emailCopied => 'Address copied';

  @override
  String get panels => 'Panels';

  @override
  String get mainPanel => 'Main panel';

  @override
  String get newPanel => 'New panel';

  @override
  String defaultPanelName(int number) {
    return 'Panel $number';
  }

  @override
  String get panelName => 'Panel name';

  @override
  String get panelNameHint => 'e.g. LP-1 · 2nd floor';

  @override
  String get create => 'Create';

  @override
  String get openBadge => 'Open';

  @override
  String labelsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
      zero: 'no labels',
    );
    return '$_temp0';
  }

  @override
  String panelActions(String name) {
    return 'Options for $name';
  }

  @override
  String get rename => 'Rename';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deletePanel => 'Delete panel';

  @override
  String deletePanelTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deletePanelBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The panel and its $count labels will be deleted. This can\'t be undone.',
      one: 'The panel and its label will be deleted. This can\'t be undone.',
      zero: 'The panel will be deleted. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get lastPanelNote => 'This is your only panel: create another one to delete it.';

  @override
  String switchPanel(String name) {
    return 'Panel $name, tap to change';
  }

  @override
  String get panelsHelp => 'Each panel keeps its own size, voltage and breaker labels. Color schemes are shared.';

  @override
  String get amps => 'Amperage';

  @override
  String ampsValue(int amps) {
    return '$amps A';
  }

  @override
  String get other => 'Other';

  @override
  String get otherAmpsTitle => 'Breaker rating (A)';

  @override
  String get wire => 'Wire';

  @override
  String get more => 'More';

  @override
  String get moreGaugesTitle => 'Wire size';

  @override
  String get copper => 'Copper';

  @override
  String get aluminum => 'Aluminum';

  @override
  String necOk(String gauge, String material, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminum', 'other': 'copper'});
    return '$gauge $_temp0 allows up to $max A (NEC 240.4(D))';
  }

  @override
  String necWarn(String gauge, String material, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminum', 'other': 'copper'});
    return '$gauge $_temp0: NEC 240.4(D) allows up to $max A. Check it, unless an exception applies (motor, A/C, tap…).';
  }

  @override
  String get necMarkReviewed => 'An exception applies';

  @override
  String get necReviewed => 'Checked: an NEC exception applies.';

  @override
  String get undo => 'Undo';

  @override
  String get torque => 'Torque';

  @override
  String get torqueHint => 'Use the value printed on the breaker.';

  @override
  String torqueFromPanel(String value) {
    return 'Panel default: $value';
  }

  @override
  String get torqued => 'Tightened with a torque tool';

  @override
  String get viewColors => 'Phases';

  @override
  String get viewWires => 'Wires & torque';

  @override
  String get noData => 'No data';

  @override
  String necShort(String gauge, int max) {
    return '$gauge: max. $max A';
  }

  @override
  String get panelDirectory => 'Panel directory';

  @override
  String torquedProgress(int done, int total) {
    return '$done of $total tightened';
  }

  @override
  String filterAll(int count) {
    return 'All · $count';
  }

  @override
  String filterNotTorqued(int count) {
    return 'Not tightened · $count';
  }

  @override
  String filterWarnings(int count) {
    return 'Warnings · $count';
  }

  @override
  String get colCircuit => 'Ckt.';

  @override
  String get colBreaker => 'Breaker';

  @override
  String get colWire => 'Wire';

  @override
  String get directoryEmpty =>
      'No wire data yet. Open a circuit, tap Breaker and fill in its amperage, wire and torque.';

  @override
  String get panelValues => 'Panel values';

  @override
  String get panelValuesHelp => 'Breaker brand and default torque';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get brandSeries => 'Brand and series';

  @override
  String get brandHint => 'As on the panel label';

  @override
  String get defaultTorque => 'Default torque';

  @override
  String get rangeSmall => 'Wire 14–10 AWG';

  @override
  String get rangeMedium => 'Wire 8–4 AWG';

  @override
  String get rangeLarge => 'Wire 3 AWG and larger';

  @override
  String get defaultTorqueHelp =>
      'Used for each breaker without its own value. Copy it from the manufacturer\'s label.';

  @override
  String get wiresSection => 'Wires and torque';

  @override
  String get torqueUnit => 'Torque unit';

  @override
  String get necCheckTitle => 'NEC wire-size notice';

  @override
  String get necCheckHelp =>
      'Warns when a breaker is larger than its wire allows: 240.4(D) for 14–10 AWG, Table 310.16 at 75 °C for larger sizes. It doesn\'t apply derating for conduit fill or temperature. A reminder, not a code check.';

  @override
  String get csvHeader => 'Circuits,Poles,Amps,Wire,Material,Torque (lb-in),Torque (N·m),Tightened,Label,Notes';

  @override
  String markTorqued(String circuits) {
    return 'Tightened, circuit $circuits';
  }

  @override
  String tightenedOn(String date) {
    return 'Tightened on $date';
  }

  @override
  String get tutorialWelcomeTitle => 'Welcome to Circuit Colors';

  @override
  String get tutorialWelcomeBody =>
      'This app shows the wire color of every circuit in your electrical panel and helps you write down what each breaker powers. Everything stays on your phone.';

  @override
  String get tutorialTakeTour => 'Show me how';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialBack => 'Back';

  @override
  String get tutorialDone => 'Start';

  @override
  String tutorialPage(int page, int total) {
    return 'Step $page of $total';
  }

  @override
  String get seeTutorial => 'Take the tutorial again';

  @override
  String necOkAmpacity(String gauge, String material, int ampacity, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminum', 'other': 'copper'});
    return '$gauge $_temp0: $ampacity A at 75 °C (NEC 310.16), breaker up to $max A (240.4(B))';
  }

  @override
  String necWarnAmpacity(String gauge, String material, int ampacity, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminum', 'other': 'copper'});
    return '$gauge $_temp0: NEC 310.16 gives $ampacity A at 75 °C, so the breaker can be up to $max A (240.4(B)). Check it, unless an exception applies (motor, A/C, tap…).';
  }

  @override
  String get helpSection => 'Help';

  @override
  String get seeTutorialHelp => 'Where each feature is and how to use it, with screenshots';

  @override
  String get cardStyleSection => 'Circuit style';

  @override
  String get cardStyleClassic => 'Classic';

  @override
  String get cardStyleClassicHelp => 'A color pill on every circuit';

  @override
  String get cardStyleDot => 'Dot';

  @override
  String get cardStyleDotHelp => 'A small dot and the color name';

  @override
  String get cardStyleRow => 'By row';

  @override
  String get cardStyleRowHelp => 'Color once per row, in the middle column';

  @override
  String get cardStyleMirror => 'Balanced';

  @override
  String get cardStyleMirrorHelp => 'Mirrored cards, numbers toward the center';

  @override
  String get noLabel => 'No label';

  @override
  String get cardStyleStrip => 'Strip';

  @override
  String get cardStyleStripHelp => 'A color strip on the outer edge, like Wires & torque';

  @override
  String get poleTapHint => 'Tap the circuit above or below to join it to this breaker.';

  @override
  String get poleThis => 'This circuit';

  @override
  String get poleJoined => 'Joined · tap to release';

  @override
  String get poleTapToJoin => 'Tap to join';

  @override
  String get poleOtherBreaker => 'In another breaker · tap to join';

  @override
  String poleMax(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Up to $count poles');
    return '$_temp0';
  }

  @override
  String poleRowSemantics(int number, String color, String phase, String note) {
    return 'Circuit $number, $color, phase $phase. $note';
  }

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Ex.: shares a neutral with 14';

  @override
  String get notesHelp => 'Saved automatically. Shows in the directory and the CSV.';

  @override
  String get photos => 'Photos';

  @override
  String photosCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String get photosHelp => 'Camera or gallery. Tap a photo to see it full size.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get choosePhoto => 'Choose from the gallery';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get deletePhotoBody => 'The photo is removed from this breaker and from the phone.';

  @override
  String photoSemantics(int number) {
    return 'Photo $number';
  }

  @override
  String get hasNotes => 'Has notes';

  @override
  String get hasPhotos => 'Has photos';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Automatic (follow the phone)';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get tutPanelTitle => 'This is your panel';

  @override
  String get tutPanelBody =>
      'Each box is a circuit, with the same number as in your real panel. The colored stripe is the color of its wire.';

  @override
  String get tutVoltageTitle => 'Pick the voltage';

  @override
  String get tutVoltageBody =>
      'Look at the label inside your panel door. If it says 120/208 V, tap Low; if it says 277/480 V, tap High. The colors change by themselves.';

  @override
  String get tutSizeTitle => 'How many circuits?';

  @override
  String get tutSizeBody => 'If your panel has more or fewer circuits, tap this button and change the number.';

  @override
  String get tutCircuitTitle => 'Tap a circuit';

  @override
  String get tutCircuitBody => 'A card appears at the bottom with its wire color and its phase (A, B or C).';

  @override
  String get tutBreakerTitle => 'Open the breaker';

  @override
  String get tutBreakerBody => 'Tap Breaker to write down what that circuit powers.';

  @override
  String get tutLabelTitle => 'Write what it powers';

  @override
  String get tutLabelBody =>
      'For example \"Water heater\" or \"Kitchen\". It saves by itself: there is nothing else to press.';

  @override
  String get tutPolesTitle => 'Double or triple breakers';

  @override
  String get tutPolesBody =>
      'Some breakers take up 2 or 3 spaces. Tap the circuit above or below, the one with +, to join it to this breaker.';

  @override
  String get tutPhotosTitle => 'Notes and photos';

  @override
  String get tutPhotosBody =>
      'Write anything you want to remember and add up to 6 photos, from the camera or your gallery.';

  @override
  String get tutWireTitle => 'Amps, wire and torque';

  @override
  String get tutWireBody =>
      'Optional. If you know them, tap the numbers printed on the breaker and the wire. The app warns you if the wire is too thin for that breaker.';

  @override
  String get tutDirectoryTitle => 'The whole panel in a list';

  @override
  String get tutDirectoryBody =>
      'This button shows every breaker in a list. From there you can mark the ones you tightened, share the list or send it as a spreadsheet.';

  @override
  String get tutPanelsTitle => 'More than one panel?';

  @override
  String get tutPanelsBody =>
      'Tap the name to switch panels, add a new one or rename it. Each panel keeps its own data.';

  @override
  String get tutSearchTitle => 'Search and Colors';

  @override
  String get tutSearchBody =>
      'In Search, type a circuit number and see its color right away. In Colors you can use other wire colors if your job needs them.';

  @override
  String get tutSettingsTitle => 'Settings';

  @override
  String get tutSettingsBody =>
      'Change the language, dark mode and other options here. You can also watch this guide again.';
}
