import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';
import 'detail_sheet.dart';
import 'panel_data_screen.dart';
import 'panels_screen.dart';
import 'settings_screen.dart';
import 'size_screen.dart';

class PanelScreen extends StatelessWidget {
  const PanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final scheme = store.scheme;
    final rows = store.count ~/ 2;
    final sel = store.selected;
    final t = context.t;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        children: [
          _Header(store: store),
          // Colors or wires & torque.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Segmented(
              labels: [t.viewColors, t.viewWires],
              selected: {store.wiresView ? 1 : 0},
              onChanged: (i) => store.setWiresView(i == 1),
              height: 40,
              radius: 12,
              fontSize: 14,
            ),
          ),
          // Legend.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Row(
              children: [
                for (var i = 0; i < scheme.phases; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _LegendChip(phase: phaseLetters[i], wire: scheme.colors[i]),
                  ),
                ],
              ],
            ),
          ),
          // Column titles.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Padding(padding: const EdgeInsets.only(left: 10), child: _TinyLabel(t.oddsLeft)),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 24, height: 16, child: OverflowBox(maxWidth: 60, child: _TinyLabel(t.phaseColumn))),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Align(alignment: Alignment.centerRight, child: _TinyLabel(t.evensRight)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            // A tap between or around the cards clears the selection.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: sel == null ? null : () => store.select(null),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                itemCount: rows,
                itemBuilder: (context, i) {
                  final r = i + 1;
                  final left = CircuitInfo(2 * r - 1, scheme);
                  final right = CircuitInfo(2 * r, scheme);
                  final gap = i == 0 ? 0.0 : _rowGap;
                  return Padding(
                    padding: EdgeInsets.only(top: gap),
                    child: Row(
                      children: [
                        Expanded(child: _circuit(store, left, sel, gap)),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 24,
                          child: !store.wiresView && store.cardStyle == CardStyle.row
                              ? Center(child: _PhaseDot(left))
                              : Text(
                                  left.phase,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: C.muted),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: _circuit(store, right, sel, gap)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          if (sel != null && sel <= store.count)
            _SelectionCard(info: CircuitInfo(sel, scheme), label: store.labelOf(sel)),
        ],
      ),
    );
  }
}

/// Space between rows. The same everywhere: the phase letters in the middle
/// column already show the groups of three, and a 2 or 3-pole breaker
/// looks the same wherever it starts.
const _rowGap = 4.0;

/// Where a circuit sits in its breaker: alone, or the first, a middle or
/// the last pole of a 2 or 3-pole breaker drawn as one card.
enum _Seg { single, first, middle, last }

Widget _circuit(AppStore store, CircuitInfo info, int? sel, double gapAbove) {
  final n = info.number;
  final b = store.breakerOf(n);
  var seg = _Seg.single;
  if (b != null && b.poles > 1) {
    final up = n - 2 >= 1 && b.contains(n - 2);
    final down = n + 2 <= store.count && b.contains(n + 2);
    seg = up && down ? _Seg.middle : (up ? _Seg.last : (down ? _Seg.first : _Seg.single));
  }
  return _CircuitButton(
    info: info,
    selected: sel == n,
    label: store.labelOf(n),
    poles: b?.poles ?? 1,
    seg: seg,
    breaker: b,
    wires: store.wiresView,
  );
}

/// "By row" style: the row's wire color, once, with its phase letter.
class _PhaseDot extends StatelessWidget {
  const _PhaseDot(this.info);
  final CircuitInfo info;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: info.wire.color,
      shape: BoxShape.circle,
      border: Border.all(color: C.wireRing),
    ),
    child: Text(
      info.phase,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: info.wire.onColor),
    ),
  );
}

/// A small round swatch of a wire color.
class _Dot extends StatelessWidget {
  const _Dot(this.wire, {this.size = 10});
  final WireColor wire;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: wire.color,
      shape: BoxShape.circle,
      border: Border.all(color: C.wireRing),
    ),
  );
}

class _TinyLabel extends StatelessWidget {
  const _TinyLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 1,
    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: C.muted),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => Container(
    color: C.header,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Tap(
                    radius: 10,
                    semanticsLabel: context.t.switchPanel(panelName(context.t, store.panel)),
                    onTap: () => Navigator.of(context).push(PanelsScreen.route()),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 2, 8, 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionLabel(
                            '${store.scheme.phases == 3 ? context.t.panelThreePhase : context.t.panelTwoPhase}'
                            ' · ${context.t.circuitsCount(store.count)}',
                            color: C.mutedLight,
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  panelName(context.t, store.panel),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Ico(Ico.chevronDown, color: C.amber, size: 22),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Tap(
                  color: C.inkSoft,
                  semanticsLabel: context.t.panelDirectory,
                  onTap: () => Navigator.of(context).push(PanelDirectoryScreen.route()),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: Ico(Ico.list, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 4),
                Tap(
                  color: C.inkSoft,
                  semanticsLabel: context.t.resizePanel,
                  onTap: () => Navigator.of(context).push(SizeScreen.route()),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: Ico(Ico.plus, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 4),
                Tap(
                  color: C.inkSoft,
                  semanticsLabel: context.t.settings,
                  onTap: () => Navigator.of(context).push(SettingsScreen.route()),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: Ico(Ico.gear, color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Segmented(
              labels: [context.t.lowButton(store.lowScheme.voltage), context.t.highButton(store.highScheme.voltage)],
              selected: {store.voltage.index},
              onChanged: (i) => store.setVoltage(Voltage.values[i]),
              trackColor: C.inkDeep,
              activeColor: C.amber,
              activeText: C.brand,
              idleText: C.onInkOff,
              radius: 14,
            ),
          ],
        ),
      ),
    ),
  );
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.phase, required this.wire});
  final String phase;
  final WireColor wire;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: C.line),
    ),
    child: Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: wire.color,
            shape: BoxShape.circle,
            border: Border.all(color: C.wireRing),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '$phase ${wireName(context.t, wire)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.ink),
          ),
        ),
      ],
    ),
  );
}

class _CircuitButton extends StatelessWidget {
  const _CircuitButton({
    required this.info,
    required this.selected,
    this.label,
    this.poles = 1,
    this.seg = _Seg.single,
    this.breaker,
    this.wires = false,
  });
  final CircuitInfo info;
  final bool selected;

  /// Label of the saved breaker that takes this circuit.
  final String? label;

  /// Poles of the saved breaker that takes this circuit (1 if none).
  final int poles;
  final _Seg seg;

  /// The saved breaker that takes this circuit, if any.
  final Breaker? breaker;

  /// Show wire and torque data instead of the colored pill.
  final bool wires;

  /// Wires view: "20 A  #12 Cu" over the torque (or the NEC notice).
  Widget _wireInfo(BuildContext context, AppStore store) {
    final t = context.t;
    final align = info.isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final main = info.isLeft ? MainAxisAlignment.start : MainAxisAlignment.end;
    final b = breaker;
    Widget muted(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: info.isLeft ? TextAlign.left : TextAlign.right,
      style: TextStyle(fontSize: 12, color: C.faint),
    );
    if (seg == _Seg.middle || seg == _Seg.last) {
      return const Expanded(child: SizedBox.shrink());
    }
    if (b == null || !b.hasWireData) return Expanded(child: muted(t.noData));
    final torque = store.torqueOf(b);
    final nec = store.necWarning(b);
    final line1 = Row(
      mainAxisAlignment: main,
      children: [
        if (b.amps != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(6)),
            child: Text(
              t.ampsValue(b.amps!),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: C.onInk),
            ),
          ),
        if (b.amps != null && b.gauge != null) const SizedBox(width: 4),
        if (b.gauge != null)
          Flexible(
            child: Text(
              '${gaugeShort(b.gauge!)} ${b.aluminum ? 'Al' : 'Cu'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.ink),
            ),
          ),
      ],
    );
    final Widget line2;
    if (nec != null) {
      line2 = Row(
        mainAxisAlignment: main,
        children: [
          const Ico(Ico.warning, color: C.ember, size: 13),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              t.necShort(gaugeShort(b.gauge!), nec),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: C.warnText),
            ),
          ),
        ],
      );
    } else {
      line2 = Row(
        mainAxisAlignment: main,
        children: [
          if (torque != null)
            Flexible(
              child: Text(
                store.torqueText(torque),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: C.muted),
              ),
            ),
          if (b.torqued) ...[const SizedBox(width: 3), Ico(Ico.check, color: C.ink, size: 13)],
        ],
      );
    }
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: align,
        children: [line1, const SizedBox(height: 2), line2],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.read(context);
    // A multi-pole card shows its label once, on the first pole.
    final shownLabel = seg == _Seg.middle || seg == _Seg.last ? null : label;
    final number = SizedBox(
      width: 26,
      child: Text(
        '${info.number}',
        textAlign: info.isLeft ? TextAlign.right : TextAlign.left,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: C.ink),
      ),
    );
    final numberChip = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: selected ? C.amberChip : C.chip, borderRadius: BorderRadius.circular(8)),
      child: Text(
        '${info.number}',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: C.ink),
      ),
    );
    final pill = Expanded(
      child: shownLabel == null
          ? WirePill(info.wire)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WirePill(info.wire, height: 20, fontSize: 11),
                const SizedBox(height: 2),
                Text(
                  shownLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: info.isLeft ? TextAlign.left : TextAlign.right,
                  style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w700, color: C.ink),
                ),
              ],
            ),
    );
    final style = store.cardStyle;
    final t = context.t;
    final textAlign = info.isLeft ? TextAlign.left : TextAlign.right;
    final cross = info.isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final firstPole = seg == _Seg.single || seg == _Seg.first;
    Widget line(String text, TextStyle style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: textAlign, style: style);
    final hasNotes = firstPole && (breaker?.notes.isNotEmpty ?? false);
    final hasPhotos = firstPole && (breaker?.photos.isNotEmpty ?? false);
    // The first line of the card, with small marks for notes and photos.
    Widget marked(Widget text) => !hasNotes && !hasPhotos
        ? text
        : Row(
            mainAxisAlignment: info.isLeft ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: [
              Flexible(child: text),
              if (hasNotes) ...[const SizedBox(width: 4), Ico(Ico.note, color: C.faint, size: 14)],
              if (hasPhotos) ...[const SizedBox(width: 4), Ico(Ico.camera, color: C.faint, size: 14)],
            ],
          );
    final labelStyle = TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w700, color: C.ink);
    final noLabelStyle = TextStyle(fontSize: 13, height: 1.2, color: C.noLabel);
    final nameStyle = TextStyle(fontSize: 12, height: 1.2, color: C.muted);
    final Widget colors = switch (style) {
      CardStyle.classic => pill,
      CardStyle.dot => Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: cross,
          children: [
            if (shownLabel != null) ...[marked(line(shownLabel, labelStyle)), const SizedBox(height: 3)],
            Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: info.isLeft ? TextDirection.ltr : TextDirection.rtl,
              children: [
                _Dot(info.wire),
                const SizedBox(width: 6),
                Flexible(child: line(wireName(t, info.wire), nameStyle)),
              ],
            ),
          ],
        ),
      ),
      CardStyle.row => Expanded(
        child: firstPole
            ? marked(line(shownLabel ?? t.noLabel, shownLabel == null ? noLabelStyle : labelStyle))
            : const SizedBox.shrink(),
      ),
      CardStyle.strip => Expanded(
        child: firstPole
            ? marked(line(shownLabel ?? t.noLabel, shownLabel == null ? noLabelStyle : labelStyle))
            : const SizedBox.shrink(),
      ),
      CardStyle.mirror => Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: cross,
          children: [
            if (firstPole) ...[
              marked(line(shownLabel ?? t.noLabel, shownLabel == null ? noLabelStyle : labelStyle)),
              const SizedBox(height: 2),
            ],
            line(wireName(t, info.wire), nameStyle),
          ],
        ),
      ),
    };
    final content = wires ? _wireInfo(context, store) : colors;
    final strip = Container(
      width: 6,
      height: 28,
      decoration: BoxDecoration(
        color: info.wire.color,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: C.wireRing),
      ),
    );
    final body = SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: wires
              ? (info.isLeft
                    ? [strip, const SizedBox(width: 10), content, const SizedBox(width: 10), numberChip]
                    : [numberChip, const SizedBox(width: 10), content, const SizedBox(width: 10), strip])
              : style == CardStyle.strip
              ? (info.isLeft
                    ? [strip, const SizedBox(width: 10), content, const SizedBox(width: 10), numberChip]
                    : [numberChip, const SizedBox(width: 10), content, const SizedBox(width: 10), strip])
              : style == CardStyle.mirror
              ? (info.isLeft
                    ? [
                        _Dot(info.wire, size: 12),
                        const SizedBox(width: 8),
                        content,
                        const SizedBox(width: 10),
                        numberChip,
                      ]
                    : [
                        numberChip,
                        const SizedBox(width: 10),
                        content,
                        const SizedBox(width: 8),
                        _Dot(info.wire, size: 12),
                      ])
              : (info.isLeft
                    ? [number, const SizedBox(width: 8), content]
                    : [content, const SizedBox(width: 8), number]),
        ),
      ),
    );
    final semantics = [
      context.t.circuitSemantics(info.number, info.phase, wireName(context.t, info.wire)),
      if (poles > 1) context.t.poles(poles),
      ?label,
      if (hasNotes) context.t.hasNotes,
      if (hasPhotos) context.t.hasPhotos,
    ].join(', ');
    void tap() {
      HapticFeedback.selectionClick();
      store.select(info.number);
    }

    void longPress() {
      HapticFeedback.mediumImpact();
      store.select(info.number);
      showCircuitDetail(context, info.number);
    }

    if (seg == _Seg.single) {
      return Tap(
        radius: 10,
        color: selected ? C.amberSoft : C.card,
        border: Border.all(color: selected ? C.amber : C.line),
        selected: selected,
        onTap: tap,
        onLongPress: longPress,
        semanticsLabel: semantics,
        child: body,
      );
    }

    // One pole of a card shared by the whole breaker.
    final top = seg == _Seg.first ? _cardRadius : 0.0;
    final bottom = seg == _Seg.last ? _cardRadius : 0.0;
    return Semantics(
      button: true,
      label: semantics,
      selected: selected,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: seg == _Seg.first ? 0 : -_rowGap,
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _PolePainter(seg: seg, selected: selected),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.vertical(top: Radius.circular(top), bottom: Radius.circular(bottom)),
              onTap: tap,
              onLongPress: longPress,
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

const _cardRadius = 12.0;

/// Paints this pole's slice of the breaker card: the outline (rounded only
/// at the card's ends), the gap joining it to the pole above and a faint
/// line between poles.
class _PolePainter extends CustomPainter {
  _PolePainter({required this.seg, required this.selected}) : dark = C.dark;
  final _Seg seg;
  final bool selected, dark;

  static const _stroke = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final joined = seg != _Seg.first;
    final gap = joined ? _rowGap : 0.0;
    const h = _stroke / 2;
    final card = RRect.fromRectAndRadius(
      Rect.fromLTRB(h, joined ? -40 : h, size.width - h, seg == _Seg.last ? size.height - h : size.height + 40),
      const Radius.circular(_cardRadius),
    );
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(-2, 0, size.width + 4, size.height));
    canvas.drawRRect(card, Paint()..color = C.card);
    if (selected) {
      canvas.save();
      canvas.clipRRect(card);
      canvas.drawRect(Rect.fromLTWH(0, gap, size.width, size.height - gap), Paint()..color = C.amberSoft);
      canvas.restore();
    }
    canvas.drawRRect(
      card,
      Paint()
        ..color = C.poleBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke,
    );
    if (joined) {
      canvas.drawLine(
        Offset(10, gap / 2),
        Offset(size.width - 10, gap / 2),
        Paint()
          ..color = C.poleDivider
          ..strokeWidth = 1,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PolePainter old) => old.seg != seg || old.selected != selected || old.dark != dark;
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({required this.info, this.label});
  final CircuitInfo info;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
      boxShadow: const [BoxShadow(color: Color(0x1F15233F), blurRadius: 20, offset: Offset(0, 6))],
    ),
    child: Row(
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: info.wire.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.wireRing),
          ),
          child: Text(
            '${info.number}',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: info.wire.onColor),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t.circuitTitle(info.number, wireName(context.t, info.wire)),
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: C.ink),
              ),
              Text(
                context.t.circuitSubtitle(info.phase, info.isLeft ? context.t.sideLeft : context.t.sideRight, info.row),
                style: TextStyle(fontSize: 13, color: C.muted),
              ),
              if (label != null)
                Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.ink),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        PrimaryButton(
          context.t.breaker,
          height: 44,
          fontSize: 14,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          onTap: () => showCircuitDetail(context, info.number),
        ),
      ],
    ),
  );
}
