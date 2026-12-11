import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';

/// "Tamaño del panel": pick how many circuits the table shows.
class SizeScreen extends StatefulWidget {
  const SizeScreen({super.key, this.initial});
  final int? initial;

  static Route<void> route({int? initial}) => MaterialPageRoute(builder: (_) => SizeScreen(initial: initial));

  @override
  State<SizeScreen> createState() => _SizeScreenState();
}

class _SizeScreenState extends State<SizeScreen> {
  static const presets = [12, 20, 24, 30, 40, 42, 48, 54, 60, 72, 84, 120];

  late int _n;
  final _field = TextEditingController();
  final _focus = FocusNode();
  bool _init = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commitField();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      _init = true;
      _n = normalizeCount(widget.initial ?? StoreScope.read(context).count);
      _field.text = '$_n';
    }
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(int v) {
    setState(() => _n = normalizeCount(v));
    _field.text = '$_n';
  }

  void _commitField() => _set(int.tryParse(_field.text) ?? _n);

  void _apply() {
    _commitField();
    StoreScope.read(context).setCount(_n);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = StoreScope.of(context).scheme;
    final rows = _n ~/ 2;
    final last = CircuitInfo(_n, scheme);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: context.t.sizeTitle),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionLabel(context.t.circuitCountLabel),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _stepButton('−', context.t.removeRow, () => _set(_n - 2)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _field,
                                  focusNode: _focus,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ],
                                  // Live: the preview and the Apply button follow what is
                                  // typed; the field is only rounded when leaving it.
                                  onChanged: (v) {
                                    final typed = int.tryParse(v);
                                    if (typed != null) setState(() => _n = normalizeCount(typed));
                                  },
                                  onSubmitted: (_) => _commitField(),
                                  style: const TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w900,
                                    color: C.ink,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(color: C.ink, width: 2),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(color: C.amber, width: 2),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _stepButton('+', context.t.addRow, () => _set(_n + 2)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(context.t.sizeHelp, style: const TextStyle(fontSize: 13, color: C.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(context.t.commonSizes),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.6,
                      children: [
                        for (final p in presets)
                          Tap(
                            radius: 12,
                            color: p == _n ? C.ink : Colors.white,
                            border: Border.all(color: p == _n ? C.ink : C.lineStrong),
                            selected: p == _n,
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              _set(p);
                            },
                            child: Center(
                              child: Text(
                                '$p',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: p == _n ? Colors.white : C.ink,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionLabel(context.t.preview),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 28,
                            child: CustomPaint(
                              painter: _RowsPainter(rows, scheme.colors.map((c) => c.color).toList()),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: _stat(context.t.rows, '$rows')),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _stat(
                                  context.t.lastCircuit,
                                  '$_n · ${wireName(context.t, last.wire)}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: C.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(context.t.reset, height: 56, onTap: () => _set(defaultCircuits)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(context.t.applyCount(_n), height: 56, fontSize: 17, onTap: _apply),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: C.line),
    ),
    child: child,
  );

  Widget _stepButton(String label, String semantics, VoidCallback onTap) => Tap(
    color: C.chip,
    radius: 16,
    semanticsLabel: semantics,
    onTap: () {
      FocusScope.of(context).unfocus();
      onTap();
    },
    child: SizedBox(
      width: 64,
      height: 64,
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: C.ink),
        ),
      ),
    ),
  );

  Widget _stat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 14, color: C.muted)),
      Text(
        value,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
      ),
    ],
  );
}

/// One colored segment per panel row.
class _RowsPainter extends CustomPainter {
  _RowsPainter(this.rows, this.colors);
  final int rows;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = rows <= 60 ? 2.0 : 0.0;
    final w = (size.width - gap * (rows - 1)) / rows;
    final paint = Paint();
    for (var i = 0; i < rows; i++) {
      paint.color = colors[i % colors.length];
      final rect = Rect.fromLTWH(i * (w + gap), 0, w, size.height);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(gap > 0 ? 3 : 0)), paint);
    }
  }

  @override
  bool shouldRepaint(_RowsPainter old) => old.rows != rows || old.colors != colors;
}
