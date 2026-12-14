import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'model.dart';
import 'store.dart';

extension L10nContext on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);
}

/// Where the share sheet points from: the widget of [context]. iPad shows
/// the share sheet as a popover and needs it; iPhone and Android ignore it.
Rect? shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Translated name of a wire color.
String wireName(AppLocalizations t, WireColor w) => t.wireColor(w.id);

/// User name of a scheme, or the translated one of built-in/sample schemes.
/// Name of a saved panel; the one made from 1.3.0 data has none.
String panelName(AppLocalizations t, PanelData p) => p.name.isNotEmpty ? p.name : t.mainPanel;

String schemeName(AppLocalizations t, PhaseScheme s) =>
    s.name.isNotEmpty ? s.name : t.schemeName(s.id.replaceAll('-', '_'));

/// Design tokens from the approved mockups, light or dark ([dark] is set
/// from Settings before the app is built; see rebuildAll).
abstract final class C {
  static bool dark = false;
  static Color _c(int light, int night) => Color(dark ? night : light);

  /// Text and emphasis.
  static Color get ink => _c(0xFF15233F, 0xFFE8ECF3);

  /// Text on an [ink] fill.
  static Color get onInk => _c(0xFFFFFFFF, 0xFF0B1220);

  /// Brand ink, the same in both themes: text on amber.
  static const brand = Color(0xFF15233F);

  /// The panel header and its buttons, dark in both themes.
  static Color get header => _c(0xFF15233F, 0xFF0A1120);
  static Color get inkDeep => _c(0xFF0D1830, 0xFF060B15);
  static Color get inkSoft => _c(0xFF22335A, 0xFF1A2740);
  static const amber = Color(0xFFF7A928);
  static Color get amberSoft => _c(0xFFFFF1D6, 0xFF3A2E14);
  static Color get amberChip => _c(0xFFFFE2A8, 0xFF5A4519);
  static const ember = Color(0xFFE5541B);
  static Color get bg => _c(0xFFF4F5F7, 0xFF0B1220);
  static Color get card => _c(0xFFFFFFFF, 0xFF172238);

  /// Bottom sheets and dialogs.
  static Color get sheet => _c(0xFFFFFFFF, 0xFF111A2B);
  static Color get line => _c(0xFFE1E5EC, 0xFF26324A);
  static Color get lineStrong => _c(0xFFCBD2DE, 0xFF33415C);
  static Color get muted => _c(0xFF5A6478, 0xFFA3AEC2);
  static Color get faint => _c(0xFF7A8496, 0xFF8C97AD);
  static Color get noLabel => _c(0xFF9AA3B2, 0xFF76839B);
  static const mutedLight = Color(0xFFB7C1D4);
  static const onInkOff = Color(0xFFC9D1E0);
  static Color get chip => _c(0xFFEEF0F4, 0xFF22304A);
  static Color get chipStrong => _c(0xFFE4E8EF, 0xFF2A3854);
  static Color get rowAlt => _c(0xFFF7F8FA, 0xFF141E31);
  static Color get badgeText => _c(0xFF8A4B00, 0xFFF7C46A);
  static Color get warnBg => _c(0xFFFFF3EE, 0xFF3A2016);
  static Color get warnText => _c(0xFF9A3510, 0xFFFFA27A);

  /// Thin ring around a wire swatch, so black shows on a dark background.
  static Color get wireRing => _c(0x33000000, 0x66FFFFFF);

  /// Outline of a 2 or 3-pole breaker card, and the faint line between its poles.
  static Color get poleBorder => _c(0xFFA9B3C4, 0xFF5C6B86);
  static Color get poleDivider => _c(0xFFEEF0F4, 0xFF22304A);

  /// Status bar icons for a screen on [bg].
  static SystemUiOverlayStyle get overlay => dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
}

/// Rebuilds every widget, after the theme changes: colors are read from [C]
/// while building, so widgets that don't depend on Theme need a nudge.
void rebuildAll(BuildContext context) {
  void mark(Element e) {
    e.markNeedsBuild();
    e.visitChildren(mark);
  }

  (context as Element).visitChildren(mark);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Lato',
    brightness: C.dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.brand,
      brightness: C.dark ? Brightness.dark : Brightness.light,
      primary: C.dark ? C.amber : C.brand,
      secondary: C.amber,
      surface: C.sheet,
    ),
  );
  return base.copyWith(
    textSelectionTheme: TextSelectionThemeData(cursorColor: C.ink),
    dialogTheme: DialogThemeData(backgroundColor: C.sheet),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: C.sheet, modalBackgroundColor: C.sheet),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Small uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.96, color: color ?? C.muted),
  );
}

/// A wire-colored pill with the color name written on it.
class WirePill extends StatelessWidget {
  const WirePill(this.wire, {super.key, this.height = 26, this.text, this.fontSize = 12});
  final WireColor wire;
  final double height;
  final String? text;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: wire.color,
      borderRadius: BorderRadius.circular(height / 2),
      border: Border.all(color: C.wireRing),
    ),
    child: Text(
      text ?? wireName(context.t, wire),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: wire.onColor),
    ),
  );
}

/// Pressable surface with a rounded ink ripple.
class Tap extends StatelessWidget {
  const Tap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color = Colors.transparent,
    this.radius = 12,
    this.border,
    this.semanticsLabel,
    this.selected,
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final double radius;
  final BoxBorder? border;
  final String? semanticsLabel;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      label: semanticsLabel,
      selected: selected,
      excludeSemantics: semanticsLabel != null,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Ink(
            decoration: BoxDecoration(borderRadius: r, border: border),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Segmented control: a tinted track with equal-width options.
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.trackColor,
    this.activeColor,
    this.activeText,
    this.idleText,
    this.height = 44,
    this.radius = 14,
    this.fontSize = 15,
    this.enabled,
  });
  final List<String> labels;

  /// Selected indexes (one for a radio group, any for toggles).
  final Set<int> selected;
  final ValueChanged<int> onChanged;
  final Color? trackColor, activeColor, activeText, idleText;
  final double height, radius, fontSize;
  final List<bool>? enabled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: trackColor ?? C.chip, borderRadius: BorderRadius.circular(radius)),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Opacity(
              opacity: (enabled?[i] ?? true) ? 1 : 0.4,
              child: Tap(
                radius: radius - 4,
                color: selected.contains(i) ? (activeColor ?? C.ink) : Colors.transparent,
                selected: selected.contains(i),
                onTap: (enabled?[i] ?? true) ? () => onChanged(i) : null,
                child: SizedBox(
                  height: height,
                  child: Center(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: selected.contains(i) ? FontWeight.w900 : FontWeight.w700,
                        color: selected.contains(i) ? (activeText ?? C.onInk) : (idleText ?? C.muted),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Inline stroke icons from the mockups.
class Ico extends StatelessWidget {
  const Ico(this.svg, {super.key, this.color, this.size = 22});
  final String svg;
  final Color? color;
  final double size;

  static const panel =
      '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 7h3M13 7h3M8 11h3M13 11h3M8 15h3M13 15h3"/>';
  static const search = '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>';
  static const colors = '<circle cx="8" cy="9" r="3"/><circle cx="16" cy="9" r="3"/><circle cx="12" cy="16" r="3"/>';
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const close = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const more =
      '<circle cx="12" cy="5" r="1.6"/><circle cx="12" cy="12" r="1.6"/><circle cx="12" cy="19" r="1.6"/>';
  static const chevronDown = '<path d="M6 9l6 6 6-6"/>';
  static const check = '<path d="M5 12l5 5 9-10"/>';
  static const warning = '<path d="M12 3l10 18H2z"/><path d="M12 10v5M12 18v.5"/>';
  static const list =
      '<path d="M9 6h11M9 12h11M9 18h11"/><circle cx="4.5" cy="6" r="1"/><circle cx="4.5" cy="12" r="1"/><circle cx="4.5" cy="18" r="1"/>';
  static const back = '<path d="M15 5l-7 7 7 7"/>';
  static const note = '<path d="M6 3h9l4 4v14H6z"/><path d="M9 12h7M9 16h5"/>';
  static const camera = '<path d="M3 8h4l2-3h6l2 3h4v12H3z"/><circle cx="12" cy="13.5" r="3.5"/>';
  static const image =
      '<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="M21 16l-5-5-9 9"/>';
  static const trash = '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>';
  static const chevron = '<path d="M9 5l7 7-7 7"/>';
  static const backspace =
      '<path d="M21 5H8l-6 7 6 7h13a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1z"/><path d="M12 9l6 6M18 9l-6 6"/>';
  static const gear =
      '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>';

  @override
  Widget build(BuildContext context) {
    final hex = (color ?? C.ink).toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#$hex" '
      'stroke-width="2" stroke-linecap="round" stroke-linejoin="round">$svg</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

/// Screen header with a back button, as in the mockups.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
    child: Row(
      children: [
        Tap(
          semanticsLabel: context.t.back,
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(width: 48, height: 48, child: Center(child: Ico(Ico.back, size: 24))),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: C.ink),
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// Amber primary button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, this.onTap, this.height = 52, this.fontSize = 16, this.padding});
  final String label;
  final VoidCallback? onTap;
  final double height, fontSize;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Tap(
    color: C.amber,
    radius: 14,
    onTap: onTap,
    child: Container(
      height: height,
      padding: padding,
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w900, color: C.brand),
      ),
    ),
  );
}

/// White outlined secondary button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.label, {super.key, this.onTap, this.height = 52});
  final String label;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) => Tap(
    color: C.card,
    radius: 14,
    border: Border.all(color: C.lineStrong),
    onTap: onTap,
    child: SizedBox(
      height: height,
      child: Center(
        child: Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: C.ink),
        ),
      ),
    ),
  );
}

/// Text field styled like the mockups.
InputDecoration fieldDecoration({String? hint}) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: C.card,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: C.lineStrong),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: C.ink, width: 2),
  ),
);
