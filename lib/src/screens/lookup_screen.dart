import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';
import 'size_screen.dart';

class LookupScreen extends StatefulWidget {
  const LookupScreen({super.key});

  @override
  State<LookupScreen> createState() => _LookupScreenState();
}

class _LookupScreenState extends State<LookupScreen> {
  String _digits = '';

  void _add(String d) {
    HapticFeedback.selectionClick();
    setState(() => _digits = (_digits + d).replaceFirst(RegExp(r'^0+'), ''));
    if (_digits.length > 3) setState(() => _digits = _digits.substring(0, 3));
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final n = int.tryParse(_digits) ?? 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t.searchTitle,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: C.ink),
                    ),
                  ),
                  Tap(
                    color: Colors.white,
                    radius: 20,
                    border: Border.all(color: C.lineStrong),
                    semanticsLabel: context.t.voltageChipSemantics(store.scheme.voltage),
                    onTap: store.toggleVoltage,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      child: Text(
                        store.scheme.voltage,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: C.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      height: 84,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: C.ink, width: 2),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(context.t.numberShort, style: _hint)),
                          Text(
                            _digits.isEmpty ? '–' : _digits,
                            style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: C.ink),
                          ),
                          Expanded(
                            child: Text(
                              context.t.ofCount(store.count),
                              textAlign: TextAlign.right,
                              style: _hint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(height: 196, child: _result(context, store, n)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final row in const [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                      ['clear', '0', 'back'],
                    ]) ...[
                      if (row.first != '1') const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final k in row) ...[
                              if (k != row.first) const SizedBox(width: 8),
                              Expanded(child: _key(k)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _hint = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.muted);

  Widget _key(String k) {
    switch (k) {
      case 'clear':
        return Tap(
          color: C.chipStrong,
          radius: 16,
          semanticsLabel: context.t.clearAll,
          onTap: () => setState(() => _digits = ''),
          child: Center(
            child: Text(
              context.t.clear,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: C.ink),
            ),
          ),
        );
      case 'back':
        return Tap(
          color: C.chipStrong,
          radius: 16,
          semanticsLabel: context.t.deleteDigit,
          onTap: _digits.isEmpty
              ? null
              : () => setState(() => _digits = _digits.substring(0, _digits.length - 1)),
          child: const Center(child: Ico(Ico.backspace, size: 28)),
        );
      default:
        return Tap(
          color: Colors.white,
          radius: 16,
          onTap: () => _add(k),
          child: Center(
            child: Text(
              k,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: C.ink),
            ),
          ),
        );
    }
  }

  Widget _result(BuildContext context, AppStore store, int n) {
    if (n == 0) {
      return Container(
        decoration: BoxDecoration(color: C.chip, borderRadius: BorderRadius.circular(20)),
        alignment: Alignment.center,
        child: Text(
          context.t.typeNumber,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.muted),
        ),
      );
    }
    if (n > store.count) {
      final target = normalizeCount(n);
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.lineStrong, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.t.panelHas(store.count),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
            ),
            const SizedBox(height: 12),
            Text(context.t.outOfPanel(n), style: const TextStyle(fontSize: 15, color: C.muted)),
            const SizedBox(height: 12),
            IntrinsicWidth(
              child: PrimaryButton(
                context.t.extendTo(target),
                height: 44,
                fontSize: 16,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                onTap: () => Navigator.of(context).push(SizeScreen.route(initial: target)),
              ),
            ),
          ],
        ),
      );
    }
    final info = CircuitInfo(n, store.scheme);
    final fg = info.wire.onColor;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: info.wire.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x26000000)),
      ),
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: 'Lato', fontSize: 15, fontWeight: FontWeight.w700, color: fg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${context.t.phaseLabel(info.phase)} · ${info.line}'),
                Text(
                  context.t.sideRow(info.isLeft ? context.t.sideLeftCap : context.t.sideRightCap, info.row),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                wireName(context.t, info.wire),
                style: TextStyle(fontSize: 52, height: 1, fontWeight: FontWeight.w900, color: fg),
              ),
            ),
            Text(
              info.rowPartner <= store.count
                  ? context.t.sharesRow(info.rowPartner)
                  : context.t.lastCircuitOfPanel,
            ),
          ],
        ),
      ),
    );
  }
}
