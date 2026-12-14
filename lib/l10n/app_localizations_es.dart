// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Circuit Colors';

  @override
  String get tabPanel => 'Panel';

  @override
  String get tabSearch => 'Buscar';

  @override
  String get tabColors => 'Colores';

  @override
  String get panelThreePhase => 'Panel trifásico';

  @override
  String get panelTwoPhase => 'Panel bifásico';

  @override
  String circuitsCount(int count) {
    return '$count circuitos';
  }

  @override
  String lowButton(String voltage) {
    return 'Bajo · $voltage';
  }

  @override
  String highButton(String voltage) {
    return 'Alto · $voltage';
  }

  @override
  String get oddsLeft => 'Impares (izq.)';

  @override
  String get evensRight => 'Pares (der.)';

  @override
  String get phaseColumn => 'Fase';

  @override
  String get resizePanel => 'Cambiar tamaño del panel';

  @override
  String get colorSchemes => 'Esquemas de color';

  @override
  String circuitSemantics(int number, String phase, String color) {
    return 'Circuito $number, fase $phase, $color';
  }

  @override
  String circuitTitle(int number, String color) {
    return 'Circuito $number · $color';
  }

  @override
  String circuitSubtitle(String phase, String side, int row) {
    return 'Fase $phase · $side · fila $row';
  }

  @override
  String get sideLeft => 'izquierda';

  @override
  String get sideRight => 'derecha';

  @override
  String get sideLeftCap => 'Izquierda';

  @override
  String get sideRightCap => 'Derecha';

  @override
  String get breaker => 'Breaker';

  @override
  String phaseLabel(String phase) {
    return 'Fase $phase';
  }

  @override
  String detailPosition(String side, int row, String line) {
    return '$side · fila $row · $line';
  }

  @override
  String voltageDetail(String lineToNeutral, String lineToLine) {
    return '$lineToNeutral V a neutro · $lineToLine V entre fases';
  }

  @override
  String poles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count polos', one: '1 polo');
    return '$_temp0';
  }

  @override
  String get polesGroup => 'Número de polos';

  @override
  String summaryOnePole(int number) {
    return 'Un breaker de 1 polo ocupa solo el $number.';
  }

  @override
  String summaryTwoPoles(String numbers, String first, String second) {
    return 'Un breaker de 2 polos ocupa $numbers y toma las fases $first y $second.';
  }

  @override
  String summaryThreePoles(String numbers) {
    return 'Un breaker de 3 polos ocupa $numbers y toma las tres fases.';
  }

  @override
  String get labelOptional => 'Etiqueta (opcional)';

  @override
  String get labelHint => 'Ej. RTU-2 · azotea';

  @override
  String get share => 'Compartir';

  @override
  String get done => 'Listo';

  @override
  String shareCircuit(int number, String phase, String line, String color) {
    return 'Circuito $number: fase $phase ($line) · $color';
  }

  @override
  String shareLabel(String label) {
    return 'Etiqueta: $label';
  }

  @override
  String get searchTitle => 'Buscar circuito';

  @override
  String voltageChipSemantics(String voltage) {
    return 'Voltaje $voltage, tocar para cambiar';
  }

  @override
  String get numberShort => 'N.º';

  @override
  String ofCount(int count) {
    return 'de $count';
  }

  @override
  String get typeNumber => 'Escribe un número de circuito';

  @override
  String panelHas(int count) {
    return 'El panel tiene $count circuitos';
  }

  @override
  String outOfPanel(int number) {
    return 'El $number queda fuera. Puedes ampliar el panel hasta ese número.';
  }

  @override
  String extendTo(int count) {
    return 'Ampliar a $count';
  }

  @override
  String sharesRow(int number) {
    return 'Comparte fila con el $number';
  }

  @override
  String get lastCircuitOfPanel => 'Último circuito del panel';

  @override
  String get clear => 'Borrar';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String get deleteDigit => 'Borrar un dígito';

  @override
  String get back => 'Volver';

  @override
  String get sizeTitle => 'Tamaño del panel';

  @override
  String get circuitCountLabel => 'Número de circuitos';

  @override
  String get removeRow => 'Quitar una fila (2 circuitos)';

  @override
  String get addRow => 'Añadir una fila (2 circuitos)';

  @override
  String get sizeHelp =>
      'Los botones suman o restan una fila. Si escribes un número impar, se completa la fila hasta el par siguiente.';

  @override
  String get commonSizes => 'Tamaños comunes';

  @override
  String get preview => 'Vista previa';

  @override
  String get rows => 'Filas';

  @override
  String get lastCircuit => 'Último circuito';

  @override
  String get reset => 'Restablecer';

  @override
  String applyCount(int count) {
    return 'Aplicar $count circuitos';
  }

  @override
  String get schemesSubtitle => 'Elige cuál aparece en el selector de voltaje del panel.';

  @override
  String get standard => 'Estándar';

  @override
  String get custom => 'Personalizados';

  @override
  String get newScheme => 'Nuevo esquema';

  @override
  String phasesCount(int count) {
    return '$count fases';
  }

  @override
  String get inUseLow => 'En uso · Bajo';

  @override
  String get inUseHigh => 'En uso · Alto';

  @override
  String get inUseBoth => 'En uso · Bajo y Alto';

  @override
  String get notEditable => 'no se puede editar';

  @override
  String get useAsLow => 'Usar en el botón Bajo';

  @override
  String get useAsHigh => 'Usar en el botón Alto';

  @override
  String get duplicateEdit => 'Duplicar y editar';

  @override
  String copyName(String name) {
    return '$name (copia)';
  }

  @override
  String get editScheme => 'Editar esquema';

  @override
  String get save => 'Guardar';

  @override
  String get name => 'Nombre';

  @override
  String get nameHint => 'Ej. Edificio B';

  @override
  String get voltage => 'Voltaje';

  @override
  String get phases => 'Fases';

  @override
  String get useAs => 'Usar como';

  @override
  String get lowShort => 'Bajo';

  @override
  String get highShort => 'Alto';

  @override
  String get tapPhase => 'Toca una fase y elige su color';

  @override
  String colorForPhase(String phase) {
    return 'Color para la fase $phase';
  }

  @override
  String get reservedNote => 'Blanco, gris y verde quedan bloqueados: se reservan para neutro y tierra.';

  @override
  String reservedColor(String color, String use) {
    String _temp0 = intl.Intl.selectLogic(use, {'neutral': 'neutro', 'other': 'tierra'});
    return '$color ($_temp0)';
  }

  @override
  String get deleteScheme => 'Eliminar esquema';

  @override
  String get deleteConfirmTitle => '¿Eliminar esquema?';

  @override
  String deleteConfirmBody(String name) {
    return '«$name» se borrará de este teléfono.';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get needName => 'Ponle un nombre al esquema.';

  @override
  String get distinctColors => 'Cada fase necesita un color distinto.';

  @override
  String schemeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'std_low': 'Bajo voltaje',
      'std_high': 'Alto voltaje',
      'sample_orange': 'Alto · variante naranja',
      'sample_res': 'Residencial',
      'other': 'Esquema',
    });
    return '$_temp0';
  }

  @override
  String wireColor(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'black': 'Negro',
      'red': 'Rojo',
      'blue': 'Azul',
      'brown': 'Marrón',
      'orange': 'Naranja',
      'yellow': 'Amarillo',
      'purple': 'Púrpura',
      'pink': 'Rosa',
      'tan': 'Canela',
      'white': 'Blanco',
      'gray': 'Gris',
      'green': 'Verde',
      'other': 'Color',
    });
    return '$_temp0';
  }

  @override
  String sideRow(String side, int row) {
    return '$side · fila $row';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get languageAuto => 'Automático (idioma del teléfono)';

  @override
  String get screen => 'Pantalla';

  @override
  String get keepScreenOn => 'Mantener la pantalla encendida';

  @override
  String get keepScreenOnHelp => 'Mientras la app está abierta, para que no se apague frente al panel.';

  @override
  String get about => 'Acerca de';

  @override
  String versionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get freeSoftware => 'Software libre con licencia GNU GPL v3. Gratis y sin anuncios.';

  @override
  String get sourceCode => 'Código fuente';

  @override
  String get copied => 'Enlace copiado';

  @override
  String get licenses => 'Licencias';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get clearLabel => 'Borrar etiqueta';

  @override
  String get labelAutosave => 'Se guarda automáticamente con los polos del breaker.';

  @override
  String directoryTitle(int count) {
    return 'Directorio del panel · $count circuitos';
  }

  @override
  String get feedback => 'Sugerencias';

  @override
  String get feedbackHelp =>
      'Ideas, un código de colores que se use en tu zona o algo que no funcione: lo leemos todo.';

  @override
  String get sendSuggestion => 'Enviar una sugerencia por correo';

  @override
  String get reportIssue => 'Reportar un problema en GitHub';

  @override
  String suggestionSubject(String version) {
    return 'Circuit Colors $version: sugerencia';
  }

  @override
  String get emailCopied => 'Dirección copiada';

  @override
  String get panels => 'Paneles';

  @override
  String get mainPanel => 'Panel principal';

  @override
  String get newPanel => 'Nuevo panel';

  @override
  String defaultPanelName(int number) {
    return 'Panel $number';
  }

  @override
  String get panelName => 'Nombre del panel';

  @override
  String get panelNameHint => 'Ej. LP-1 · planta 2';

  @override
  String get create => 'Crear';

  @override
  String get openBadge => 'Abierto';

  @override
  String labelsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas',
      one: '1 etiqueta',
      zero: 'sin etiquetas',
    );
    return '$_temp0';
  }

  @override
  String panelActions(String name) {
    return 'Opciones de $name';
  }

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get deletePanel => 'Borrar panel';

  @override
  String deletePanelTitle(String name) {
    return '¿Borrar $name?';
  }

  @override
  String deletePanelBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se borrarán el panel y sus $count etiquetas. No se puede deshacer.',
      one: 'Se borrarán el panel y su etiqueta. No se puede deshacer.',
      zero: 'Se borrará el panel. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get lastPanelNote => 'Es tu único panel: crea otro para poder borrarlo.';

  @override
  String switchPanel(String name) {
    return 'Panel $name, tocar para cambiar';
  }

  @override
  String get panelsHelp =>
      'Cada panel guarda su tamaño, su voltaje y las etiquetas de sus breakers. Los esquemas de colores son comunes.';

  @override
  String get amps => 'Amperaje';

  @override
  String ampsValue(int amps) {
    return '$amps A';
  }

  @override
  String get other => 'Otro';

  @override
  String get otherAmpsTitle => 'Amperaje del breaker (A)';

  @override
  String get wire => 'Cable';

  @override
  String get more => 'Más';

  @override
  String get moreGaugesTitle => 'Calibre del cable';

  @override
  String get copper => 'Cobre';

  @override
  String get aluminum => 'Aluminio';

  @override
  String necOk(String gauge, String material, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminio', 'other': 'cobre'});
    return '$gauge de $_temp0 admite hasta $max A (NEC 240.4(D))';
  }

  @override
  String necWarn(String gauge, String material, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminio', 'other': 'cobre'});
    return '$gauge de $_temp0: el NEC 240.4(D) permite hasta $max A. Revísalo, salvo que aplique una excepción (motor, A/A, derivación…).';
  }

  @override
  String get necMarkReviewed => 'Aplica una excepción';

  @override
  String get necReviewed => 'Revisado: aplica una excepción del NEC.';

  @override
  String get undo => 'Deshacer';

  @override
  String get torque => 'Torque';

  @override
  String get torqueHint => 'Usa el valor impreso en el breaker.';

  @override
  String torqueFromPanel(String value) {
    return 'Valor del panel: $value';
  }

  @override
  String get torqued => 'Apretado con torquímetro';

  @override
  String get viewColors => 'Fases';

  @override
  String get viewWires => 'Cables y torque';

  @override
  String get noData => 'Sin datos';

  @override
  String necShort(String gauge, int max) {
    return '$gauge: máx. $max A';
  }

  @override
  String get panelDirectory => 'Directorio del panel';

  @override
  String torquedProgress(int done, int total) {
    return '$done de $total apretados';
  }

  @override
  String filterAll(int count) {
    return 'Todos · $count';
  }

  @override
  String filterNotTorqued(int count) {
    return 'Sin apretar · $count';
  }

  @override
  String filterWarnings(int count) {
    return 'Avisos · $count';
  }

  @override
  String get colCircuit => 'Cto.';

  @override
  String get colBreaker => 'Breaker';

  @override
  String get colWire => 'Cable';

  @override
  String get directoryEmpty =>
      'Todavía no hay datos de cables. Abre un circuito, toca Breaker y escribe su amperaje, cable y torque.';

  @override
  String get panelValues => 'Valores del panel';

  @override
  String get panelValuesHelp => 'Marca de los breakers y torque por defecto';

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String get brandSeries => 'Marca y serie';

  @override
  String get brandHint => 'Como dice la etiqueta del panel';

  @override
  String get defaultTorque => 'Torque por defecto';

  @override
  String get rangeSmall => 'Cable 14–10 AWG';

  @override
  String get rangeMedium => 'Cable 8–4 AWG';

  @override
  String get rangeLarge => 'Cable 3 AWG o mayor';

  @override
  String get defaultTorqueHelp => 'Se usa en cada breaker sin valor propio. Cópialo de la etiqueta del fabricante.';

  @override
  String get wiresSection => 'Cables y torque';

  @override
  String get torqueUnit => 'Unidad de torque';

  @override
  String get necCheckTitle => 'Aviso NEC de calibre';

  @override
  String get necCheckHelp =>
      'Avisa cuando un breaker es mayor de lo que admite su cable: 240.4(D) para 14–10 AWG y la tabla 310.16 a 75 °C para calibres mayores. No aplica reducciones por cantidad de conductores ni temperatura. Es un recordatorio, no una revisión del código.';

  @override
  String get csvHeader => 'Circuitos,Polos,Amperios,Cable,Material,Torque (lb-in),Torque (N·m),Apretado,Etiqueta,Notas';

  @override
  String markTorqued(String circuits) {
    return 'Apretado, circuito $circuits';
  }

  @override
  String tightenedOn(String date) {
    return 'Apretado el $date';
  }

  @override
  String get tutorialWelcomeTitle => 'Bienvenido a Circuit Colors';

  @override
  String get tutorialWelcomeBody =>
      'Esta app te muestra de qué color es el cable de cada circuito de tu panel eléctrico y te ayuda a anotar qué conecta cada breaker. Todo se queda en tu teléfono.';

  @override
  String get tutorialTakeTour => 'Ver cómo se usa';

  @override
  String get tutorialSkip => 'Saltar';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialBack => 'Atrás';

  @override
  String get tutorialDone => 'Empezar';

  @override
  String tutorialPage(int page, int total) {
    return 'Paso $page de $total';
  }

  @override
  String get seeTutorial => 'Volver a hacer el tutorial';

  @override
  String necOkAmpacity(String gauge, String material, int ampacity, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminio', 'other': 'cobre'});
    return '$gauge de $_temp0: $ampacity A a 75 °C (NEC 310.16), breaker de hasta $max A (240.4(B))';
  }

  @override
  String necWarnAmpacity(String gauge, String material, int ampacity, int max) {
    String _temp0 = intl.Intl.selectLogic(material, {'al': 'aluminio', 'other': 'cobre'});
    return '$gauge de $_temp0: la tabla NEC 310.16 da $ampacity A a 75 °C, así que el breaker puede ser de hasta $max A (240.4(B)). Revísalo, salvo que aplique una excepción (motor, A/A, derivación…).';
  }

  @override
  String get helpSection => 'Ayuda';

  @override
  String get seeTutorialHelp => 'Dónde está cada función y cómo se usa, con capturas';

  @override
  String get cardStyleSection => 'Estilo de los circuitos';

  @override
  String get cardStyleClassic => 'Clásico';

  @override
  String get cardStyleClassicHelp => 'Una píldora de color en cada circuito';

  @override
  String get cardStyleDot => 'Punto';

  @override
  String get cardStyleDotHelp => 'Un punto pequeño y el nombre del color';

  @override
  String get cardStyleRow => 'Por fila';

  @override
  String get cardStyleRowHelp => 'El color una sola vez por fila, en la columna central';

  @override
  String get cardStyleMirror => 'Equilibrado';

  @override
  String get cardStyleMirrorHelp => 'Tarjetas en espejo, con el número hacia el centro';

  @override
  String get noLabel => 'Sin etiqueta';

  @override
  String get cardStyleStrip => 'Franja';

  @override
  String get cardStyleStripHelp => 'Una franja de color en el borde, como en Cables y torque';

  @override
  String get poleTapHint => 'Toca el circuito de arriba o de abajo para unirlo a este breaker.';

  @override
  String get poleThis => 'Este circuito';

  @override
  String get poleJoined => 'Unido · toca para soltarlo';

  @override
  String get poleTapToJoin => 'Toca para unirlo';

  @override
  String get poleOtherBreaker => 'En otro breaker · toca para unirlo';

  @override
  String poleMax(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Máximo $count polos');
    return '$_temp0';
  }

  @override
  String poleRowSemantics(int number, String color, String phase, String note) {
    return 'Circuito $number, $color, fase $phase. $note';
  }

  @override
  String get notes => 'Notas';

  @override
  String get notesHint => 'Ej.: comparte neutro con el 14';

  @override
  String get notesHelp => 'Se guarda automáticamente. Aparece en el directorio y en el CSV.';

  @override
  String get photos => 'Fotos';

  @override
  String photosCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get photosHelp => 'Cámara o galería. Toca una foto para verla en grande.';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get takePhoto => 'Tomar una foto';

  @override
  String get choosePhoto => 'Elegir de la galería';

  @override
  String get deletePhoto => 'Borrar foto';

  @override
  String get deletePhotoBody => 'La foto se quita de este breaker y del teléfono.';

  @override
  String photoSemantics(int number) {
    return 'Foto $number';
  }

  @override
  String get hasNotes => 'Tiene notas';

  @override
  String get hasPhotos => 'Tiene fotos';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Automático (como el teléfono)';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get tutPanelTitle => 'Este es tu panel';

  @override
  String get tutPanelBody =>
      'Cada recuadro es un circuito, con el mismo número que en tu panel real. La raya de color es el color de su cable.';

  @override
  String get tutVoltageTitle => 'Elige el voltaje';

  @override
  String get tutVoltageBody =>
      'Mira la etiqueta dentro de la puerta del panel. Si dice 120/208 V, toca Bajo; si dice 277/480 V, toca Alto. Los colores cambian solos.';

  @override
  String get tutSizeTitle => '¿Cuántos circuitos tiene?';

  @override
  String get tutSizeBody => 'Si tu panel tiene más o menos circuitos, toca este botón y cambia el número.';

  @override
  String get tutCircuitTitle => 'Toca un circuito';

  @override
  String get tutCircuitBody => 'Abajo aparece una tarjeta con el color de su cable y su fase (A, B o C).';

  @override
  String get tutBreakerTitle => 'Abre el breaker';

  @override
  String get tutBreakerBody => 'Toca Breaker para anotar qué conecta ese circuito.';

  @override
  String get tutLabelTitle => 'Escribe qué conecta';

  @override
  String get tutLabelBody => 'Por ejemplo «Calentador de agua» o «Cocina». Se guarda solo: no hay que pulsar nada más.';

  @override
  String get tutPolesTitle => 'Breakers dobles o triples';

  @override
  String get tutPolesBody =>
      'Algunos breakers ocupan 2 o 3 espacios. Toca el circuito de arriba o de abajo, el que tiene +, para unirlo a este breaker.';

  @override
  String get tutPhotosTitle => 'Notas y fotos';

  @override
  String get tutPhotosBody =>
      'Escribe lo que quieras recordar y añade hasta 6 fotos, con la cámara o desde la galería.';

  @override
  String get tutWireTitle => 'Amperaje, cable y torque';

  @override
  String get tutWireBody =>
      'Opcional. Si los conoces, toca los números impresos en el breaker y en el cable. La app te avisa si el cable es muy delgado para ese breaker.';

  @override
  String get tutDirectoryTitle => 'Todo el panel en una lista';

  @override
  String get tutDirectoryBody =>
      'Este botón muestra todos los breakers en una lista. Desde ahí puedes marcar los que ya apretaste, compartir la lista o enviarla como hoja de cálculo.';

  @override
  String get tutPanelsTitle => '¿Tienes más de un panel?';

  @override
  String get tutPanelsBody =>
      'Toca el nombre para cambiar de panel, crear uno nuevo o cambiarle el nombre. Cada panel guarda sus propios datos.';

  @override
  String get tutSearchTitle => 'Buscar y Colores';

  @override
  String get tutSearchBody =>
      'En Buscar escribes un número de circuito y ves su color al instante. En Colores puedes usar otros colores de cable si tu obra los pide.';

  @override
  String get tutSettingsTitle => 'Ajustes';

  @override
  String get tutSettingsBody =>
      'Aquí cambias el idioma, el modo oscuro y otras opciones. También puedes volver a ver esta guía.';
}
