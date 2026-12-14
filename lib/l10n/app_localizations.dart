import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Circuit Colors'**
  String get appTitle;

  /// No description provided for @tabPanel.
  ///
  /// In en, this message translates to:
  /// **'Panel'**
  String get tabPanel;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @tabColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get tabColors;

  /// No description provided for @panelThreePhase.
  ///
  /// In en, this message translates to:
  /// **'Three-phase panel'**
  String get panelThreePhase;

  /// No description provided for @panelTwoPhase.
  ///
  /// In en, this message translates to:
  /// **'Split-phase panel'**
  String get panelTwoPhase;

  /// No description provided for @circuitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} circuits'**
  String circuitsCount(int count);

  /// No description provided for @lowButton.
  ///
  /// In en, this message translates to:
  /// **'Low · {voltage}'**
  String lowButton(String voltage);

  /// No description provided for @highButton.
  ///
  /// In en, this message translates to:
  /// **'High · {voltage}'**
  String highButton(String voltage);

  /// No description provided for @oddsLeft.
  ///
  /// In en, this message translates to:
  /// **'Odd (left)'**
  String get oddsLeft;

  /// No description provided for @evensRight.
  ///
  /// In en, this message translates to:
  /// **'Even (right)'**
  String get evensRight;

  /// No description provided for @phaseColumn.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get phaseColumn;

  /// No description provided for @resizePanel.
  ///
  /// In en, this message translates to:
  /// **'Change panel size'**
  String get resizePanel;

  /// No description provided for @colorSchemes.
  ///
  /// In en, this message translates to:
  /// **'Color schemes'**
  String get colorSchemes;

  /// No description provided for @circuitSemantics.
  ///
  /// In en, this message translates to:
  /// **'Circuit {number}, phase {phase}, {color}'**
  String circuitSemantics(int number, String phase, String color);

  /// No description provided for @circuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Circuit {number} · {color}'**
  String circuitTitle(int number, String color);

  /// No description provided for @circuitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase} · {side} · row {row}'**
  String circuitSubtitle(String phase, String side, int row);

  /// No description provided for @sideLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get sideLeft;

  /// No description provided for @sideRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get sideRight;

  /// No description provided for @sideLeftCap.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get sideLeftCap;

  /// No description provided for @sideRightCap.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get sideRightCap;

  /// No description provided for @breaker.
  ///
  /// In en, this message translates to:
  /// **'Breaker'**
  String get breaker;

  /// No description provided for @phaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase}'**
  String phaseLabel(String phase);

  /// No description provided for @detailPosition.
  ///
  /// In en, this message translates to:
  /// **'{side} · row {row} · {line}'**
  String detailPosition(String side, int row, String line);

  /// No description provided for @voltageDetail.
  ///
  /// In en, this message translates to:
  /// **'{lineToNeutral} V to neutral · {lineToLine} V phase to phase'**
  String voltageDetail(String lineToNeutral, String lineToLine);

  /// No description provided for @poles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pole} other{{count} poles}}'**
  String poles(int count);

  /// No description provided for @polesGroup.
  ///
  /// In en, this message translates to:
  /// **'Number of poles'**
  String get polesGroup;

  /// No description provided for @summaryOnePole.
  ///
  /// In en, this message translates to:
  /// **'A 1-pole breaker takes only circuit {number}.'**
  String summaryOnePole(int number);

  /// No description provided for @summaryTwoPoles.
  ///
  /// In en, this message translates to:
  /// **'A 2-pole breaker takes {numbers} and uses phases {first} and {second}.'**
  String summaryTwoPoles(String numbers, String first, String second);

  /// No description provided for @summaryThreePoles.
  ///
  /// In en, this message translates to:
  /// **'A 3-pole breaker takes {numbers} and uses all three phases.'**
  String summaryThreePoles(String numbers);

  /// No description provided for @labelOptional.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get labelOptional;

  /// No description provided for @labelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. RTU-2 · roof'**
  String get labelHint;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @shareCircuit.
  ///
  /// In en, this message translates to:
  /// **'Circuit {number}: phase {phase} ({line}) · {color}'**
  String shareCircuit(int number, String phase, String line, String color);

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Label: {label}'**
  String shareLabel(String label);

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find circuit'**
  String get searchTitle;

  /// No description provided for @voltageChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'Voltage {voltage}, tap to change'**
  String voltageChipSemantics(String voltage);

  /// No description provided for @numberShort.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get numberShort;

  /// No description provided for @ofCount.
  ///
  /// In en, this message translates to:
  /// **'of {count}'**
  String ofCount(int count);

  /// No description provided for @typeNumber.
  ///
  /// In en, this message translates to:
  /// **'Type a circuit number'**
  String get typeNumber;

  /// No description provided for @panelHas.
  ///
  /// In en, this message translates to:
  /// **'The panel has {count} circuits'**
  String panelHas(int count);

  /// No description provided for @outOfPanel.
  ///
  /// In en, this message translates to:
  /// **'Circuit {number} is outside it. You can extend the panel up to that number.'**
  String outOfPanel(int number);

  /// No description provided for @extendTo.
  ///
  /// In en, this message translates to:
  /// **'Extend to {count}'**
  String extendTo(int count);

  /// No description provided for @sharesRow.
  ///
  /// In en, this message translates to:
  /// **'Shares the row with {number}'**
  String sharesRow(int number);

  /// No description provided for @lastCircuitOfPanel.
  ///
  /// In en, this message translates to:
  /// **'Last circuit of the panel'**
  String get lastCircuitOfPanel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @deleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete one digit'**
  String get deleteDigit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @sizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Panel size'**
  String get sizeTitle;

  /// No description provided for @circuitCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of circuits'**
  String get circuitCountLabel;

  /// No description provided for @removeRow.
  ///
  /// In en, this message translates to:
  /// **'Remove a row (2 circuits)'**
  String get removeRow;

  /// No description provided for @addRow.
  ///
  /// In en, this message translates to:
  /// **'Add a row (2 circuits)'**
  String get addRow;

  /// No description provided for @sizeHelp.
  ///
  /// In en, this message translates to:
  /// **'The buttons add or remove one row. If you type an odd number, the row is completed up to the next even number.'**
  String get sizeHelp;

  /// No description provided for @commonSizes.
  ///
  /// In en, this message translates to:
  /// **'Common sizes'**
  String get commonSizes;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @rows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get rows;

  /// No description provided for @lastCircuit.
  ///
  /// In en, this message translates to:
  /// **'Last circuit'**
  String get lastCircuit;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @applyCount.
  ///
  /// In en, this message translates to:
  /// **'Apply {count} circuits'**
  String applyCount(int count);

  /// No description provided for @schemesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which ones the panel\'s voltage selector shows.'**
  String get schemesSubtitle;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @newScheme.
  ///
  /// In en, this message translates to:
  /// **'New scheme'**
  String get newScheme;

  /// No description provided for @phasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} phases'**
  String phasesCount(int count);

  /// No description provided for @inUseLow.
  ///
  /// In en, this message translates to:
  /// **'In use · Low'**
  String get inUseLow;

  /// No description provided for @inUseHigh.
  ///
  /// In en, this message translates to:
  /// **'In use · High'**
  String get inUseHigh;

  /// No description provided for @inUseBoth.
  ///
  /// In en, this message translates to:
  /// **'In use · Low & High'**
  String get inUseBoth;

  /// No description provided for @notEditable.
  ///
  /// In en, this message translates to:
  /// **'can\'t be edited'**
  String get notEditable;

  /// No description provided for @useAsLow.
  ///
  /// In en, this message translates to:
  /// **'Use for the Low button'**
  String get useAsLow;

  /// No description provided for @useAsHigh.
  ///
  /// In en, this message translates to:
  /// **'Use for the High button'**
  String get useAsHigh;

  /// No description provided for @duplicateEdit.
  ///
  /// In en, this message translates to:
  /// **'Duplicate and edit'**
  String get duplicateEdit;

  /// No description provided for @copyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyName(String name);

  /// No description provided for @editScheme.
  ///
  /// In en, this message translates to:
  /// **'Edit scheme'**
  String get editScheme;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Building B'**
  String get nameHint;

  /// No description provided for @voltage.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get voltage;

  /// No description provided for @phases.
  ///
  /// In en, this message translates to:
  /// **'Phases'**
  String get phases;

  /// No description provided for @useAs.
  ///
  /// In en, this message translates to:
  /// **'Use as'**
  String get useAs;

  /// No description provided for @lowShort.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowShort;

  /// No description provided for @highShort.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highShort;

  /// No description provided for @tapPhase.
  ///
  /// In en, this message translates to:
  /// **'Tap a phase and pick its color'**
  String get tapPhase;

  /// No description provided for @colorForPhase.
  ///
  /// In en, this message translates to:
  /// **'Color for phase {phase}'**
  String colorForPhase(String phase);

  /// No description provided for @reservedNote.
  ///
  /// In en, this message translates to:
  /// **'White, gray and green are locked: they\'re reserved for neutral and ground.'**
  String get reservedNote;

  /// No description provided for @reservedColor.
  ///
  /// In en, this message translates to:
  /// **'{color} ({use, select, neutral{neutral} other{ground}})'**
  String reservedColor(String color, String use);

  /// No description provided for @deleteScheme.
  ///
  /// In en, this message translates to:
  /// **'Delete scheme'**
  String get deleteScheme;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete scheme?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from this phone.'**
  String deleteConfirmBody(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @needName.
  ///
  /// In en, this message translates to:
  /// **'Give the scheme a name.'**
  String get needName;

  /// No description provided for @distinctColors.
  ///
  /// In en, this message translates to:
  /// **'Each phase needs a different color.'**
  String get distinctColors;

  /// No description provided for @schemeName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, std_low{Low voltage} std_high{High voltage} sample_orange{High · orange variant} sample_res{Residential} other{Scheme}}'**
  String schemeName(String id);

  /// No description provided for @wireColor.
  ///
  /// In en, this message translates to:
  /// **'{id, select, black{Black} red{Red} blue{Blue} brown{Brown} orange{Orange} yellow{Yellow} purple{Purple} pink{Pink} tan{Tan} white{White} gray{Gray} green{Green} other{Color}}'**
  String wireColor(String id);

  /// No description provided for @sideRow.
  ///
  /// In en, this message translates to:
  /// **'{side} · row {row}'**
  String sideRow(String side, int row);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (phone language)'**
  String get languageAuto;

  /// No description provided for @screen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get screen;

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnHelp.
  ///
  /// In en, this message translates to:
  /// **'While the app is open, so it doesn\'t turn off in front of the panel.'**
  String get keepScreenOnHelp;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @freeSoftware.
  ///
  /// In en, this message translates to:
  /// **'Free software under the GNU GPL v3 license. Free of charge, no ads.'**
  String get freeSoftware;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get copied;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @clearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear label'**
  String get clearLabel;

  /// No description provided for @labelAutosave.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically with the breaker\'s poles.'**
  String get labelAutosave;

  /// No description provided for @directoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Panel directory · {count} circuits'**
  String directoryTitle(int count);

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get feedback;

  /// No description provided for @feedbackHelp.
  ///
  /// In en, this message translates to:
  /// **'Ideas, a color code your area uses, or something that doesn\'t work: we read everything.'**
  String get feedbackHelp;

  /// No description provided for @sendSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Send a suggestion by email'**
  String get sendSuggestion;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a problem on GitHub'**
  String get reportIssue;

  /// No description provided for @suggestionSubject.
  ///
  /// In en, this message translates to:
  /// **'Circuit Colors {version}: suggestion'**
  String suggestionSubject(String version);

  /// No description provided for @emailCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get emailCopied;

  /// No description provided for @panels.
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get panels;

  /// No description provided for @mainPanel.
  ///
  /// In en, this message translates to:
  /// **'Main panel'**
  String get mainPanel;

  /// No description provided for @newPanel.
  ///
  /// In en, this message translates to:
  /// **'New panel'**
  String get newPanel;

  /// No description provided for @defaultPanelName.
  ///
  /// In en, this message translates to:
  /// **'Panel {number}'**
  String defaultPanelName(int number);

  /// No description provided for @panelName.
  ///
  /// In en, this message translates to:
  /// **'Panel name'**
  String get panelName;

  /// No description provided for @panelNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. LP-1 · 2nd floor'**
  String get panelNameHint;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @openBadge.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openBadge;

  /// No description provided for @labelsShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no labels} =1{1 label} other{{count} labels}}'**
  String labelsShort(int count);

  /// No description provided for @panelActions.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String panelActions(String name);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @deletePanel.
  ///
  /// In en, this message translates to:
  /// **'Delete panel'**
  String get deletePanel;

  /// No description provided for @deletePanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deletePanelTitle(String name);

  /// No description provided for @deletePanelBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The panel will be deleted. This can\'t be undone.} =1{The panel and its label will be deleted. This can\'t be undone.} other{The panel and its {count} labels will be deleted. This can\'t be undone.}}'**
  String deletePanelBody(int count);

  /// No description provided for @lastPanelNote.
  ///
  /// In en, this message translates to:
  /// **'This is your only panel: create another one to delete it.'**
  String get lastPanelNote;

  /// No description provided for @switchPanel.
  ///
  /// In en, this message translates to:
  /// **'Panel {name}, tap to change'**
  String switchPanel(String name);

  /// No description provided for @panelsHelp.
  ///
  /// In en, this message translates to:
  /// **'Each panel keeps its own size, voltage and breaker labels. Color schemes are shared.'**
  String get panelsHelp;

  /// No description provided for @amps.
  ///
  /// In en, this message translates to:
  /// **'Amperage'**
  String get amps;

  /// No description provided for @ampsValue.
  ///
  /// In en, this message translates to:
  /// **'{amps} A'**
  String ampsValue(int amps);

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @otherAmpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Breaker rating (A)'**
  String get otherAmpsTitle;

  /// No description provided for @wire.
  ///
  /// In en, this message translates to:
  /// **'Wire'**
  String get wire;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @moreGaugesTitle.
  ///
  /// In en, this message translates to:
  /// **'Wire size'**
  String get moreGaugesTitle;

  /// No description provided for @copper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get copper;

  /// No description provided for @aluminum.
  ///
  /// In en, this message translates to:
  /// **'Aluminum'**
  String get aluminum;

  /// No description provided for @necOk.
  ///
  /// In en, this message translates to:
  /// **'{gauge} {material, select, al{aluminum} other{copper}} allows up to {max} A (NEC 240.4(D))'**
  String necOk(String gauge, String material, int max);

  /// No description provided for @necWarn.
  ///
  /// In en, this message translates to:
  /// **'{gauge} {material, select, al{aluminum} other{copper}}: NEC 240.4(D) allows up to {max} A. Check it, unless an exception applies (motor, A/C, tap…).'**
  String necWarn(String gauge, String material, int max);

  /// No description provided for @necMarkReviewed.
  ///
  /// In en, this message translates to:
  /// **'An exception applies'**
  String get necMarkReviewed;

  /// No description provided for @necReviewed.
  ///
  /// In en, this message translates to:
  /// **'Checked: an NEC exception applies.'**
  String get necReviewed;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @torque.
  ///
  /// In en, this message translates to:
  /// **'Torque'**
  String get torque;

  /// No description provided for @torqueHint.
  ///
  /// In en, this message translates to:
  /// **'Use the value printed on the breaker.'**
  String get torqueHint;

  /// No description provided for @torqueFromPanel.
  ///
  /// In en, this message translates to:
  /// **'Panel default: {value}'**
  String torqueFromPanel(String value);

  /// No description provided for @torqued.
  ///
  /// In en, this message translates to:
  /// **'Tightened with a torque tool'**
  String get torqued;

  /// No description provided for @viewColors.
  ///
  /// In en, this message translates to:
  /// **'Phases'**
  String get viewColors;

  /// No description provided for @viewWires.
  ///
  /// In en, this message translates to:
  /// **'Wires & torque'**
  String get viewWires;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @necShort.
  ///
  /// In en, this message translates to:
  /// **'{gauge}: max. {max} A'**
  String necShort(String gauge, int max);

  /// No description provided for @panelDirectory.
  ///
  /// In en, this message translates to:
  /// **'Panel directory'**
  String get panelDirectory;

  /// No description provided for @torquedProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tightened'**
  String torquedProgress(int done, int total);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String filterAll(int count);

  /// No description provided for @filterNotTorqued.
  ///
  /// In en, this message translates to:
  /// **'Not tightened · {count}'**
  String filterNotTorqued(int count);

  /// No description provided for @filterWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings · {count}'**
  String filterWarnings(int count);

  /// No description provided for @colCircuit.
  ///
  /// In en, this message translates to:
  /// **'Ckt.'**
  String get colCircuit;

  /// No description provided for @colBreaker.
  ///
  /// In en, this message translates to:
  /// **'Breaker'**
  String get colBreaker;

  /// No description provided for @colWire.
  ///
  /// In en, this message translates to:
  /// **'Wire'**
  String get colWire;

  /// No description provided for @directoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wire data yet. Open a circuit, tap Breaker and fill in its amperage, wire and torque.'**
  String get directoryEmpty;

  /// No description provided for @panelValues.
  ///
  /// In en, this message translates to:
  /// **'Panel values'**
  String get panelValues;

  /// No description provided for @panelValuesHelp.
  ///
  /// In en, this message translates to:
  /// **'Breaker brand and default torque'**
  String get panelValuesHelp;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @brandSeries.
  ///
  /// In en, this message translates to:
  /// **'Brand and series'**
  String get brandSeries;

  /// No description provided for @brandHint.
  ///
  /// In en, this message translates to:
  /// **'As on the panel label'**
  String get brandHint;

  /// No description provided for @defaultTorque.
  ///
  /// In en, this message translates to:
  /// **'Default torque'**
  String get defaultTorque;

  /// No description provided for @rangeSmall.
  ///
  /// In en, this message translates to:
  /// **'Wire 14–10 AWG'**
  String get rangeSmall;

  /// No description provided for @rangeMedium.
  ///
  /// In en, this message translates to:
  /// **'Wire 8–4 AWG'**
  String get rangeMedium;

  /// No description provided for @rangeLarge.
  ///
  /// In en, this message translates to:
  /// **'Wire 3 AWG and larger'**
  String get rangeLarge;

  /// No description provided for @defaultTorqueHelp.
  ///
  /// In en, this message translates to:
  /// **'Used for each breaker without its own value. Copy it from the manufacturer\'s label.'**
  String get defaultTorqueHelp;

  /// No description provided for @wiresSection.
  ///
  /// In en, this message translates to:
  /// **'Wires and torque'**
  String get wiresSection;

  /// No description provided for @torqueUnit.
  ///
  /// In en, this message translates to:
  /// **'Torque unit'**
  String get torqueUnit;

  /// No description provided for @necCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'NEC wire-size notice'**
  String get necCheckTitle;

  /// No description provided for @necCheckHelp.
  ///
  /// In en, this message translates to:
  /// **'Warns when a breaker is larger than its wire allows: 240.4(D) for 14–10 AWG, Table 310.16 at 75 °C for larger sizes. It doesn\'t apply derating for conduit fill or temperature. A reminder, not a code check.'**
  String get necCheckHelp;

  /// No description provided for @csvHeader.
  ///
  /// In en, this message translates to:
  /// **'Circuits,Poles,Amps,Wire,Material,Torque (lb-in),Torque (N·m),Tightened,Label,Notes'**
  String get csvHeader;

  /// No description provided for @markTorqued.
  ///
  /// In en, this message translates to:
  /// **'Tightened, circuit {circuits}'**
  String markTorqued(String circuits);

  /// No description provided for @tightenedOn.
  ///
  /// In en, this message translates to:
  /// **'Tightened on {date}'**
  String tightenedOn(String date);

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Circuit Colors'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'This app shows the wire color of every circuit in your electrical panel and helps you write down what each breaker powers. Everything stays on your phone.'**
  String get tutorialWelcomeBody;

  /// No description provided for @tutorialTakeTour.
  ///
  /// In en, this message translates to:
  /// **'Show me how'**
  String get tutorialTakeTour;

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tutorialBack;

  /// No description provided for @tutorialDone.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tutorialDone;

  /// No description provided for @tutorialPage.
  ///
  /// In en, this message translates to:
  /// **'Step {page} of {total}'**
  String tutorialPage(int page, int total);

  /// No description provided for @seeTutorial.
  ///
  /// In en, this message translates to:
  /// **'Take the tutorial again'**
  String get seeTutorial;

  /// No description provided for @necOkAmpacity.
  ///
  /// In en, this message translates to:
  /// **'{gauge} {material, select, al{aluminum} other{copper}}: {ampacity} A at 75 °C (NEC 310.16), breaker up to {max} A (240.4(B))'**
  String necOkAmpacity(String gauge, String material, int ampacity, int max);

  /// No description provided for @necWarnAmpacity.
  ///
  /// In en, this message translates to:
  /// **'{gauge} {material, select, al{aluminum} other{copper}}: NEC 310.16 gives {ampacity} A at 75 °C, so the breaker can be up to {max} A (240.4(B)). Check it, unless an exception applies (motor, A/C, tap…).'**
  String necWarnAmpacity(String gauge, String material, int ampacity, int max);

  /// No description provided for @helpSection.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpSection;

  /// No description provided for @seeTutorialHelp.
  ///
  /// In en, this message translates to:
  /// **'Where each feature is and how to use it, with screenshots'**
  String get seeTutorialHelp;

  /// No description provided for @cardStyleSection.
  ///
  /// In en, this message translates to:
  /// **'Circuit style'**
  String get cardStyleSection;

  /// No description provided for @cardStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get cardStyleClassic;

  /// No description provided for @cardStyleClassicHelp.
  ///
  /// In en, this message translates to:
  /// **'A color pill on every circuit'**
  String get cardStyleClassicHelp;

  /// No description provided for @cardStyleDot.
  ///
  /// In en, this message translates to:
  /// **'Dot'**
  String get cardStyleDot;

  /// No description provided for @cardStyleDotHelp.
  ///
  /// In en, this message translates to:
  /// **'A small dot and the color name'**
  String get cardStyleDotHelp;

  /// No description provided for @cardStyleRow.
  ///
  /// In en, this message translates to:
  /// **'By row'**
  String get cardStyleRow;

  /// No description provided for @cardStyleRowHelp.
  ///
  /// In en, this message translates to:
  /// **'Color once per row, in the middle column'**
  String get cardStyleRowHelp;

  /// No description provided for @cardStyleMirror.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get cardStyleMirror;

  /// No description provided for @cardStyleMirrorHelp.
  ///
  /// In en, this message translates to:
  /// **'Mirrored cards, numbers toward the center'**
  String get cardStyleMirrorHelp;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get noLabel;

  /// No description provided for @cardStyleStrip.
  ///
  /// In en, this message translates to:
  /// **'Strip'**
  String get cardStyleStrip;

  /// No description provided for @cardStyleStripHelp.
  ///
  /// In en, this message translates to:
  /// **'A color strip on the outer edge, like Wires & torque'**
  String get cardStyleStripHelp;

  /// No description provided for @poleTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the circuit above or below to join it to this breaker.'**
  String get poleTapHint;

  /// No description provided for @poleThis.
  ///
  /// In en, this message translates to:
  /// **'This circuit'**
  String get poleThis;

  /// No description provided for @poleJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined · tap to release'**
  String get poleJoined;

  /// No description provided for @poleTapToJoin.
  ///
  /// In en, this message translates to:
  /// **'Tap to join'**
  String get poleTapToJoin;

  /// No description provided for @poleOtherBreaker.
  ///
  /// In en, this message translates to:
  /// **'In another breaker · tap to join'**
  String get poleOtherBreaker;

  /// No description provided for @poleMax.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Up to {count} poles}}'**
  String poleMax(int count);

  /// No description provided for @poleRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'Circuit {number}, {color}, phase {phase}. {note}'**
  String poleRowSemantics(int number, String color, String phase, String note);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Ex.: shares a neutral with 14'**
  String get notesHint;

  /// No description provided for @notesHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically. Shows in the directory and the CSV.'**
  String get notesHelp;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String photosCount(int count, int max);

  /// No description provided for @photosHelp.
  ///
  /// In en, this message translates to:
  /// **'Camera or gallery. Tap a photo to see it full size.'**
  String get photosHelp;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from the gallery'**
  String get choosePhoto;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @deletePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'The photo is removed from this breaker and from the phone.'**
  String get deletePhotoBody;

  /// No description provided for @photoSemantics.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photoSemantics(int number);

  /// No description provided for @hasNotes.
  ///
  /// In en, this message translates to:
  /// **'Has notes'**
  String get hasNotes;

  /// No description provided for @hasPhotos.
  ///
  /// In en, this message translates to:
  /// **'Has photos'**
  String get hasPhotos;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic (follow the phone)'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @tutPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'This is your panel'**
  String get tutPanelTitle;

  /// No description provided for @tutPanelBody.
  ///
  /// In en, this message translates to:
  /// **'Each box is a circuit, with the same number as in your real panel. The colored stripe is the color of its wire.'**
  String get tutPanelBody;

  /// No description provided for @tutVoltageTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the voltage'**
  String get tutVoltageTitle;

  /// No description provided for @tutVoltageBody.
  ///
  /// In en, this message translates to:
  /// **'Look at the label inside your panel door. If it says 120/208 V, tap Low; if it says 277/480 V, tap High. The colors change by themselves.'**
  String get tutVoltageBody;

  /// No description provided for @tutSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'How many circuits?'**
  String get tutSizeTitle;

  /// No description provided for @tutSizeBody.
  ///
  /// In en, this message translates to:
  /// **'If your panel has more or fewer circuits, tap this button and change the number.'**
  String get tutSizeBody;

  /// No description provided for @tutCircuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a circuit'**
  String get tutCircuitTitle;

  /// No description provided for @tutCircuitBody.
  ///
  /// In en, this message translates to:
  /// **'A card appears at the bottom with its wire color and its phase (A, B or C).'**
  String get tutCircuitBody;

  /// No description provided for @tutBreakerTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the breaker'**
  String get tutBreakerTitle;

  /// No description provided for @tutBreakerBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Breaker to write down what that circuit powers.'**
  String get tutBreakerBody;

  /// No description provided for @tutLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Write what it powers'**
  String get tutLabelTitle;

  /// No description provided for @tutLabelBody.
  ///
  /// In en, this message translates to:
  /// **'For example \"Water heater\" or \"Kitchen\". It saves by itself: there is nothing else to press.'**
  String get tutLabelBody;

  /// No description provided for @tutPolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Double or triple breakers'**
  String get tutPolesTitle;

  /// No description provided for @tutPolesBody.
  ///
  /// In en, this message translates to:
  /// **'Some breakers take up 2 or 3 spaces. Tap the circuit above or below, the one with +, to join it to this breaker.'**
  String get tutPolesBody;

  /// No description provided for @tutPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes and photos'**
  String get tutPhotosTitle;

  /// No description provided for @tutPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'Write anything you want to remember and add up to 6 photos, from the camera or your gallery.'**
  String get tutPhotosBody;

  /// No description provided for @tutWireTitle.
  ///
  /// In en, this message translates to:
  /// **'Amps, wire and torque'**
  String get tutWireTitle;

  /// No description provided for @tutWireBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. If you know them, tap the numbers printed on the breaker and the wire. The app warns you if the wire is too thin for that breaker.'**
  String get tutWireBody;

  /// No description provided for @tutDirectoryTitle.
  ///
  /// In en, this message translates to:
  /// **'The whole panel in a list'**
  String get tutDirectoryTitle;

  /// No description provided for @tutDirectoryBody.
  ///
  /// In en, this message translates to:
  /// **'This button shows every breaker in a list. From there you can mark the ones you tightened, share the list or send it as a spreadsheet.'**
  String get tutDirectoryBody;

  /// No description provided for @tutPanelsTitle.
  ///
  /// In en, this message translates to:
  /// **'More than one panel?'**
  String get tutPanelsTitle;

  /// No description provided for @tutPanelsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the name to switch panels, add a new one or rename it. Each panel keeps its own data.'**
  String get tutPanelsBody;

  /// No description provided for @tutSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search and Colors'**
  String get tutSearchTitle;

  /// No description provided for @tutSearchBody.
  ///
  /// In en, this message translates to:
  /// **'In Search, type a circuit number and see its color right away. In Colors you can use other wire colors if your job needs them.'**
  String get tutSearchBody;

  /// No description provided for @tutSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tutSettingsTitle;

  /// No description provided for @tutSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Change the language, dark mode and other options here. You can also watch this guide again.'**
  String get tutSettingsBody;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
