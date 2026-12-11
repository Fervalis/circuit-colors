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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count polos',
      one: '1 polo',
    );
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
  String get schemesSubtitle =>
      'Elige cuál aparece en el selector de voltaje del panel.';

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
  String get reservedNote =>
      'Blanco, gris y verde quedan bloqueados: se reservan para neutro y tierra.';

  @override
  String reservedColor(String color, String use) {
    String _temp0 = intl.Intl.selectLogic(use, {
      'neutral': 'neutro',
      'other': 'tierra',
    });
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
  String get keepScreenOnHelp =>
      'Mientras la app está abierta, para que no se apague frente al panel.';

  @override
  String get about => 'Acerca de';

  @override
  String versionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get freeSoftware =>
      'Software libre con licencia GNU GPL v3. Gratis y sin anuncios.';

  @override
  String get sourceCode => 'Código fuente';

  @override
  String get copied => 'Enlace copiado';

  @override
  String get licenses => 'Licencias';
}
