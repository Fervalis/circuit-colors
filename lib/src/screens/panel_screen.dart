import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';
import 'detail_sheet.dart';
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
          // Legend.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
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
                SizedBox(
                  width: 24,
                  height: 16,
                  child: OverflowBox(maxWidth: 60, child: _TinyLabel(t.phaseColumn)),
                ),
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
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
              itemCount: rows,
              itemBuilder: (context, i) {
                final r = i + 1;
                final left = CircuitInfo(2 * r - 1, scheme);
                return Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : (left.phaseIndex == 0 ? 12 : 4)),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CircuitButton(info: left, selected: sel == left.number),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 24,
                        child: Text(
                          left.phase,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: C.muted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CircuitButton(info: CircuitInfo(2 * r, scheme), selected: sel == 2 * r),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (sel != null && sel <= store.count)
            _SelectionCard(info: CircuitInfo(sel, scheme), label: store.labelOf(sel)),
        ],
      ),
    );
  }
}

class _TinyLabel extends StatelessWidget {
  const _TinyLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 1,
    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: C.muted),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => Container(
    color: C.ink,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(
                        store.scheme.phases == 3 ? context.t.panelThreePhase : context.t.panelTwoPhase,
                        color: C.mutedLight,
                      ),
                      Text(
                        context.t.circuitsCount(store.count),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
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
              labels: [
                context.t.lowButton(store.lowScheme.voltage),
                context.t.highButton(store.highScheme.voltage),
              ],
              selected: {store.voltage.index},
              onChanged: (i) => store.setVoltage(Voltage.values[i]),
              trackColor: C.inkDeep,
              activeColor: C.amber,
              activeText: C.ink,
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
      color: Colors.white,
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
            border: Border.all(color: const Color(0x33000000)),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '$phase ${wireName(context.t, wire)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.ink),
          ),
        ),
      ],
    ),
  );
}

class _CircuitButton extends StatelessWidget {
  const _CircuitButton({required this.info, required this.selected});
  final CircuitInfo info;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.read(context);
    final number = SizedBox(
      width: 26,
      child: Text(
        '${info.number}',
        textAlign: info.isLeft ? TextAlign.right : TextAlign.left,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: C.ink),
      ),
    );
    final pill = Expanded(child: WirePill(info.wire));
    return Tap(
      radius: 10,
      color: selected ? C.amberSoft : Colors.white,
      border: Border.all(color: selected ? C.amber : C.line),
      selected: selected,
      semanticsLabel: context.t.circuitSemantics(info.number, info.phase, wireName(context.t, info.wire)),
      onTap: () {
        HapticFeedback.selectionClick();
        store.select(info.number);
      },
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: info.isLeft
                ? [number, const SizedBox(width: 8), pill]
                : [pill, const SizedBox(width: 8), number],
          ),
        ),
      ),
    );
  }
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
      color: Colors.white,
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
            border: Border.all(color: const Color(0x33000000)),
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
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: C.ink),
              ),
              Text(
                context.t.circuitSubtitle(
                  info.phase,
                  info.isLeft ? context.t.sideLeft : context.t.sideRight,
                  info.row,
                ),
                style: const TextStyle(fontSize: 13, color: C.muted),
              ),
              if (label != null)
                Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.ink),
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
