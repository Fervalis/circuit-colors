import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';

/// Creates or edits a custom color scheme.
class SchemeEditorScreen extends StatefulWidget {
  const SchemeEditorScreen({super.key, this.scheme, this.template});

  /// The custom scheme being edited, or null for a new one.
  final PhaseScheme? scheme;

  /// Starting values for a new scheme.
  final PhaseScheme? template;

  static Route<void> route(PhaseScheme? scheme, {PhaseScheme? template}) => MaterialPageRoute(
    builder: (_) => SchemeEditorScreen(scheme: scheme, template: template),
  );

  @override
  State<SchemeEditorScreen> createState() => _SchemeEditorScreenState();
}

class _SchemeEditorScreenState extends State<SchemeEditorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _voltage;
  late int _phases;
  late List<String> _colors;
  int _active = 0;
  bool _asLow = false, _asHigh = false;
  bool _init = false;

  @override
  void initState() {
    super.initState();
    final base = widget.scheme ?? widget.template ?? lowDefault;
    _name = TextEditingController();
    _voltage = TextEditingController(text: base.voltage);
    _phases = base.phases;
    _colors = [...base.colorIds];
    // Keep a third color around so switching 2 -> 3 phases has one.
    for (final c in ['black', 'red', 'blue']) {
      if (_colors.length >= 3) break;
      if (!_colors.contains(c)) _colors.add(c);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final t = context.t;
      if (widget.scheme != null) {
        final store = StoreScope.read(context);
        _asLow = store.usedAsLow(widget.scheme!);
        _asHigh = store.usedAsHigh(widget.scheme!);
        _name.text = schemeName(t, widget.scheme!);
      } else if (widget.template != null) {
        _name.text = t.copyName(schemeName(t, widget.template!));
      }
    }
    _init = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _voltage.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return _toast(context.t.needName);
    final colors = _colors.take(_phases).toList();
    if (colors.toSet().length != colors.length) {
      return _toast(context.t.distinctColors);
    }
    final voltage = _voltage.text.trim().isEmpty ? '—' : _voltage.text.trim();
    final scheme = PhaseScheme(
      id: widget.scheme?.id ?? 'c${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      voltage: voltage,
      colorIds: colors,
    );
    StoreScope.read(context).saveScheme(scheme, asLow: _asLow, asHigh: _asHigh);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final t = context.t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(t.deleteConfirmTitle),
        content: Text(t.deleteConfirmBody(schemeName(t, widget.scheme!))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(d, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok == true && mounted) {
      StoreScope.read(context).deleteScheme(widget.scheme!);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active.clamp(0, _phases - 1);
    final t = context.t;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(
                title: widget.scheme == null ? t.newScheme : t.editScheme,
                action: PrimaryButton(
                  t.save,
                  height: 44,
                  fontSize: 15,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onTap: _save,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _labeled(
                            t.name,
                            TextField(
                              controller: _name,
                              textCapitalization: TextCapitalization.sentences,
                              style: const TextStyle(fontSize: 16, color: C.ink),
                              decoration: fieldDecoration(hint: t.nameHint),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: _labeled(
                            t.voltage,
                            TextField(
                              controller: _voltage,
                              style: const TextStyle(fontSize: 16, color: C.ink),
                              decoration: fieldDecoration(hint: '120/208 V'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _labeled(
                            t.phases,
                            Segmented(
                              labels: const ['2', '3'],
                              selected: {_phases - 2},
                              onChanged: (i) => setState(() => _phases = i + 2),
                              trackColor: C.chipStrong,
                              height: 40,
                              radius: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _labeled(
                            t.useAs,
                            Segmented(
                              labels: [t.lowShort, t.highShort],
                              selected: {if (_asLow) 0, if (_asHigh) 1},
                              onChanged: (i) =>
                                  setState(() => i == 0 ? _asLow = !_asLow : _asHigh = !_asHigh),
                              trackColor: C.chipStrong,
                              height: 40,
                              radius: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _labeled(
                      t.tapPhase,
                      Row(
                        children: [
                          for (var i = 0; i < _phases; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: _slot(i, i == active)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: C.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            t.colorForPhase(phaseLetters[active]),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: C.ink),
                          ),
                          const SizedBox(height: 10),
                          GridView.count(
                            crossAxisCount: 4,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 1.25,
                            children: [for (final w in wirePalette) _swatch(w, active)],
                          ),
                          const SizedBox(height: 10),
                          Text(t.reservedNote, style: const TextStyle(fontSize: 12, color: C.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _labeled(t.preview, _preview()),
                    if (widget.scheme != null) ...[
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: _delete,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB3261E),
                          minimumSize: const Size(0, 48),
                        ),
                        child: Text(
                          t.deleteScheme,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labeled(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [SectionLabel(label), const SizedBox(height: 6), child],
  );

  Widget _slot(int i, bool on) {
    final w = wireById(_colors[i]);
    return Tap(
      color: Colors.white,
      radius: 14,
      border: Border.all(color: on ? C.amber : C.line, width: 3),
      selected: on,
      semanticsLabel: '${context.t.phaseLabel(phaseLetters[i])}, ${wireName(context.t, w)}',
      onTap: () => setState(() => _active = i),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t.phaseLabel(phaseLetters[i]),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: C.muted),
            ),
            const SizedBox(height: 6),
            Container(
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: w.color,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x26000000)),
              ),
              child: Text(
                wireName(context.t, w),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: w.onColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _swatch(WireColor w, int active) {
    final on = _colors[active] == w.id;
    final off = w.reserved != null;
    return Opacity(
      opacity: off ? 0.4 : 1,
      child: Tap(
        color: Colors.white,
        radius: 12,
        border: Border.all(color: on ? C.ink : C.line, width: 2),
        selected: on,
        semanticsLabel: off
            ? context.t.reservedColor(wireName(context.t, w), w.reserved!)
            : wireName(context.t, w),
        onTap: off ? null : () => setState(() => _colors[active] = w.id),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: w.color,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x40000000)),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              wireName(context.t, w),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: C.ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview() => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Column(
      children: [
        for (var r = 1; r <= 6; r++) ...[
          if (r > 1) const SizedBox(height: 4),
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '${2 * r - 1}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: C.ink),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _bar(wireById(_colors[(r - 1) % _phases]))),
              const SizedBox(width: 8),
              Expanded(child: _bar(wireById(_colors[(r - 1) % _phases]))),
              const SizedBox(width: 8),
              SizedBox(
                width: 24,
                child: Text(
                  '${2 * r}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: C.ink),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _bar(WireColor w) => Container(
    height: 18,
    decoration: BoxDecoration(
      color: w.color,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0x26000000)),
    ),
  );
}
