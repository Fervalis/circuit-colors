import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'model.dart';

extension L10nContext on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);
}

/// Translated name of a wire color.
String wireName(AppLocalizations t, WireColor w) => t.wireColor(w.id);

/// User name of a scheme, or the translated one of built-in/sample schemes.
String schemeName(AppLocalizations t, PhaseScheme s) =>
    s.name.isNotEmpty ? s.name : t.schemeName(s.id.replaceAll('-', '_'));

/// Design tokens from the approved mockups.
abstract final class C {
  static const ink = Color(0xFF15233F);
  static const inkDeep = Color(0xFF0D1830);
  static const inkSoft = Color(0xFF22335A);
  static const amber = Color(0xFFF7A928);
  static const amberSoft = Color(0xFFFFF1D6);
  static const ember = Color(0xFFE5541B);
  static const bg = Color(0xFFF4F5F7);
  static const card = Colors.white;
  static const line = Color(0xFFE1E5EC);
  static const lineStrong = Color(0xFFCBD2DE);
  static const muted = Color(0xFF5A6478);
  static const mutedLight = Color(0xFFB7C1D4);
  static const onInkOff = Color(0xFFC9D1E0);
  static const chip = Color(0xFFEEF0F4);
  static const chipStrong = Color(0xFFE4E8EF);
  static const badgeText = Color(0xFF8A4B00);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Lato',
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: C.ink, primary: C.ink, secondary: C.amber),
  );
  return base.copyWith(
    textSelectionTheme: const TextSelectionThemeData(cursorColor: C.ink),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Small uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color = C.muted});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.96, color: color),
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
      border: Border.all(color: const Color(0x26000000)),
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
    this.color = Colors.transparent,
    this.radius = 12,
    this.border,
    this.semanticsLabel,
    this.selected,
  });
  final Widget child;
  final VoidCallback? onTap;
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
    this.trackColor = C.chip,
    this.activeColor = C.ink,
    this.activeText = Colors.white,
    this.idleText = C.muted,
    this.height = 44,
    this.radius = 14,
    this.fontSize = 15,
    this.enabled,
  });
  final List<String> labels;

  /// Selected indexes (one for a radio group, any for toggles).
  final Set<int> selected;
  final ValueChanged<int> onChanged;
  final Color trackColor, activeColor, activeText, idleText;
  final double height, radius, fontSize;
  final List<bool>? enabled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: trackColor, borderRadius: BorderRadius.circular(radius)),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Opacity(
              opacity: (enabled?[i] ?? true) ? 1 : 0.4,
              child: Tap(
                radius: radius - 4,
                color: selected.contains(i) ? activeColor : Colors.transparent,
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
                        color: selected.contains(i) ? activeText : idleText,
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
  const Ico(this.svg, {super.key, this.color = C.ink, this.size = 22});
  final String svg;
  final Color color;
  final double size;

  static const panel =
      '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 7h3M13 7h3M8 11h3M13 11h3M8 15h3M13 15h3"/>';
  static const search = '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>';
  static const colors =
      '<circle cx="8" cy="9" r="3"/><circle cx="16" cy="9" r="3"/><circle cx="12" cy="16" r="3"/>';
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const back = '<path d="M15 5l-7 7 7 7"/>';
  static const chevron = '<path d="M9 5l7 7-7 7"/>';
  static const backspace =
      '<path d="M21 5H8l-6 7 6 7h13a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1z"/><path d="M12 9l6 6M18 9l-6 6"/>';
  static const gear =
      '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>';

  @override
  Widget build(BuildContext context) {
    final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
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
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: C.ink),
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// Amber primary button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    this.onTap,
    this.height = 52,
    this.fontSize = 16,
    this.padding,
  });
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
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w900, color: C.ink),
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
    color: Colors.white,
    radius: 14,
    border: Border.all(color: C.lineStrong),
    onTap: onTap,
    child: SizedBox(
      height: height,
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: C.ink),
        ),
      ),
    ),
  );
}

/// Text field styled like the mockups.
InputDecoration fieldDecoration({String? hint}) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: Colors.white,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: C.lineStrong),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: C.ink, width: 2),
  ),
);
