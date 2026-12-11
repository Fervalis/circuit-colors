import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';

/// Opens the circuit / breaker detail as a bottom sheet.
Future<void> showCircuitDetail(BuildContext context, int number) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  barrierColor: const Color(0x8C0D1830),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => _DetailSheet(number: number),
);

class _DetailSheet extends StatefulWidget {
  const _DetailSheet({required this.number});
  final int number;

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  int? _poles;
  late final TextEditingController _tag;

  @override
  void initState() {
    super.initState();
    _tag = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_poles == null) {
      final store = StoreScope.read(context);
      _poles = store.scheme.phases;
      _tag.text = store.labelOf(widget.number) ?? '';
    }
  }

  @override
  void dispose() {
    _tag.dispose();
    super.dispose();
  }

  void _close() {
    StoreScope.read(context).setLabel(widget.number, _tag.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final scheme = store.scheme;
    final info = CircuitInfo(widget.number, scheme);
    final poles = _poles!.clamp(1, scheme.phases);
    final circuits = breakerCircuits(widget.number, poles, store.count);
    final infos = [for (final n in circuits) CircuitInfo(n, scheme)];
    final t = context.t;
    String name(CircuitInfo c) => wireName(t, c.wire);

    final nums = infos.map((e) => e.number).join(' · ');
    final summary = switch (infos.length) {
      1 => t.summaryOnePole(infos.first.number),
      2 => t.summaryTwoPoles(nums, infos[0].phase, infos[1].phase),
      _ => t.summaryThreePoles(nums),
    };
    final volts = parseVoltage(scheme.voltage);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) store.setLabel(widget.number, _tag.text);
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(color: C.lineStrong, borderRadius: BorderRadius.circular(3)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: info.wire.color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0x26000000)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${info.number}',
                          style: TextStyle(
                            fontSize: 34,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: info.wire.onColor,
                          ),
                        ),
                        Text(
                          t.phaseLabel(info.phase),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: info.wire.onColor.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name(info),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: C.ink),
                        ),
                        Text(
                          t.detailPosition(info.isLeft ? t.sideLeftCap : t.sideRightCap, info.row, info.line),
                          style: const TextStyle(fontSize: 14, color: C.muted),
                        ),
                        Text(
                          volts == null ? scheme.voltage : t.voltageDetail(volts.$1, volts.$2),
                          style: const TextStyle(fontSize: 14, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SectionLabel(t.breaker),
              const SizedBox(height: 6),
              Segmented(
                labels: [for (var p = 1; p <= 3; p++) t.poles(p)],
                enabled: [for (var p = 1; p <= 3; p++) p <= scheme.phases],
                selected: {poles - 1},
                onChanged: (i) => setState(() => _poles = i + 1),
              ),
              const SizedBox(height: 14),
              for (final c in infos) ...[
                _PoleRow(info: c, highlighted: c.number == widget.number),
                const SizedBox(height: 6),
              ],
              Text(summary, style: const TextStyle(fontSize: 13, color: C.muted)),
              const SizedBox(height: 14),
              SectionLabel(t.labelOptional),
              const SizedBox(height: 6),
              TextField(
                controller: _tag,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 16, color: C.ink),
                decoration: fieldDecoration(hint: t.labelHint),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      t.share,
                      onTap: () {
                        final lines = [
                          for (final c in infos) t.shareCircuit(c.number, c.phase, c.line, name(c)),
                          '${schemeName(t, scheme)} · ${scheme.voltage}',
                          if (_tag.text.trim().isNotEmpty) t.shareLabel(_tag.text.trim()),
                        ];
                        SharePlus.instance.share(ShareParams(text: lines.join('\n')));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: PrimaryButton(t.done, onTap: _close)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoleRow extends StatelessWidget {
  const _PoleRow({required this.info, required this.highlighted});
  final CircuitInfo info;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: highlighted ? C.amberSoft : const Color(0xFFF7F8FA),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: highlighted ? C.amber : C.line),
    ),
    child: Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            '${info.number}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: WirePill(info.wire, height: 28, fontSize: 13)),
        const SizedBox(width: 12),
        SizedBox(
          width: 24,
          child: Text(
            info.phase,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w900, color: C.muted),
          ),
        ),
      ],
    ),
  );
}
