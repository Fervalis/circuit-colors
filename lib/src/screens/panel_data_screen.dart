import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../model.dart';
import '../store.dart';
import '../ui.dart';
import 'detail_sheet.dart';

enum _Filter { all, notTorqued, warnings }

/// Table of every breaker with wire data: a tightening checklist for the panel.
class PanelDirectoryScreen extends StatefulWidget {
  const PanelDirectoryScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const PanelDirectoryScreen());

  @override
  State<PanelDirectoryScreen> createState() => _PanelDirectoryScreenState();
}

class _PanelDirectoryScreenState extends State<PanelDirectoryScreen> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    final all = store.wiredBreakers;
    final notTorqued = all.where((b) => !b.torqued).toList();
    final warnings = all.where((b) => store.necWarning(b) != null).toList();
    final shown = switch (_filter) {
      _Filter.all => all,
      _Filter.notTorqued => notTorqued,
      _Filter.warnings => warnings,
    };
    final done = all.length - notTorqued.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: C.overlay,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: t.panelDirectory),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      '${panelName(t, store.panel)}'
                      '${store.panel.brand.isEmpty ? '' : ' · ${store.panel.brand}'}',
                      style: TextStyle(fontSize: 14, color: C.muted),
                    ),
                    if (all.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        t.torquedProgress(done, all.length),
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.ink),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: done / all.length,
                          minHeight: 8,
                          color: C.amber,
                          backgroundColor: C.chip,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FilterChip(
                            text: t.filterAll(all.length),
                            selected: _filter == _Filter.all,
                            onTap: () => setState(() => _filter = _Filter.all),
                          ),
                          _FilterChip(
                            text: t.filterNotTorqued(notTorqued.length),
                            selected: _filter == _Filter.notTorqued,
                            onTap: () => setState(() => _filter = _Filter.notTorqued),
                          ),
                          if (store.necCheck)
                            _FilterChip(
                              text: t.filterWarnings(warnings.length),
                              selected: _filter == _Filter.warnings,
                              warning: warnings.isNotEmpty,
                              onTap: () => setState(() => _filter = _Filter.warnings),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Table(breakers: shown),
                    ] else ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: C.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: C.line),
                        ),
                        child: Text(t.directoryEmpty, style: TextStyle(fontSize: 14, color: C.muted)),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _Card(
                      children: [
                        _Row(
                          title: t.panelValues,
                          subtitle: t.panelValuesHelp,
                          onTap: () => Navigator.of(context).push(PanelValuesScreen.route()),
                        ),
                        if (all.isNotEmpty || store.labeledBreakers.isNotEmpty) ...[
                          Divider(height: 1, color: C.line),
                          _Row(
                            title: t.share,
                            onTap: () => SharePlus.instance.share(
                              ShareParams(
                                text: panelDirectory(context, store),
                                sharePositionOrigin: shareOrigin(context),
                              ),
                            ),
                          ),
                        ],
                        if (all.isNotEmpty) ...[
                          Divider(height: 1, color: C.line),
                          _Row(title: t.exportCsv, onTap: () => _exportCsv(context, store)),
                        ],
                      ],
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
}

Future<void> _exportCsv(BuildContext context, AppStore store) async {
  final t = context.t;
  final name = panelName(t, store.panel);
  final csv = panelCsv(t, store);
  final file = '${name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase()}-circuits.csv';
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(Uint8List.fromList(_utf8(csv)), mimeType: 'text/csv')],
      fileNameOverrides: [file],
      subject: '${t.appTitle} · $name',
      sharePositionOrigin: shareOrigin(context),
    ),
  );
}

List<int> _utf8(String s) => [0xEF, 0xBB, 0xBF, ...const Utf8Encoder().convert(s)];

String _csvCell(String v) => v.contains(RegExp(r'[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;

/// Text of every labeled breaker, to share with whoever keeps the panel.
String panelDirectory(BuildContext context, AppStore store) {
  final t = context.t;
  final scheme = store.scheme;
  return [
    '${t.appTitle} · ${panelName(t, store.panel)}',
    t.directoryTitle(store.count),
    '${schemeName(t, scheme)} · ${scheme.voltage}',
    if (store.panel.brand.isNotEmpty) store.panel.brand,
    '',
    for (final b in store.savedBreakers)
      if (b.label.isNotEmpty || b.hasWireData || b.notes.isNotEmpty) _directoryLine(store, b),
  ].join('\n');
}

String _directoryLine(AppStore store, Breaker b) {
  final circuits = b.circuits.where((n) => n <= store.count);
  final torque = store.torqueOf(b);
  return [
    '${circuits.join(' · ')}  (${circuits.map((n) => CircuitInfo(n, store.scheme).phase).join('')})',
    if (b.amps != null) '${b.amps} A',
    if (b.gauge != null) '${gaugeShort(b.gauge!)} ${b.aluminum ? 'Al' : 'Cu'}',
    if (torque != null) store.torqueText(torque) + (b.torqued ? ' ✓' : ''),
    if (b.label.isNotEmpty) b.label,
    if (b.notes.isNotEmpty) '— ${b.notes.replaceAll('\n', ' ')}',
  ].join('  ');
}

/// Every breaker of the current panel with data, one row each.
String panelCsv(AppLocalizations t, AppStore store) {
  final rows = <String>[t.csvHeader];
  for (final b in store.savedBreakers) {
    if (!b.hasWireData && b.label.isEmpty && b.notes.isEmpty) continue;
    final torque = store.torqueOf(b);
    rows.add(
      [
        b.circuits.where((n) => n <= store.count).join(' '),
        '${b.poles}',
        b.amps?.toString() ?? '',
        b.gauge == null ? '' : gaugeLong(b.gauge!),
        b.gauge == null ? '' : (b.aluminum ? 'Al' : 'Cu'),
        torque == null ? '' : formatNumber(torque),
        torque == null ? '' : formatNumber(torque * newtonMetersPerPoundInch),
        b.torquedAt == null ? '' : DateFormat('yyyy-MM-dd').format(b.torquedAt!),
        b.label,
        b.notes,
      ].map(_csvCell).join(','),
    );
  }
  return '${rows.join('\r\n')}\r\n';
}

class _Table extends StatelessWidget {
  const _Table({required this.breakers});
  final List<Breaker> breakers;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final head = TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.6, color: C.muted);
    return Container(
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: C.chip,
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                SizedBox(width: 58, child: Text(t.colCircuit.toUpperCase(), style: head)),
                SizedBox(width: 62, child: Text(t.colBreaker.toUpperCase(), style: head)),
                Expanded(child: Text(t.colWire.toUpperCase(), style: head)),
                SizedBox(
                  width: 70,
                  child: Text(t.torque.toUpperCase(), style: head, textAlign: TextAlign.right),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          for (var i = 0; i < breakers.length; i++) ...[
            if (i > 0) Divider(height: 1, color: C.line),
            _TableRow(breaker: breakers[i]),
          ],
          if (breakers.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Ico(Ico.check, color: C.mutedLight)),
            ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.breaker});
  final Breaker breaker;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    final b = breaker;
    final circuits = b.circuits.where((n) => n <= store.count).toList();
    final torque = store.torqueOf(b);
    final nec = store.necWarning(b);
    final cell = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.ink);
    final sub = TextStyle(fontSize: 12, color: C.muted);
    return Material(
      color: nec != null ? C.warnBg : Colors.transparent,
      child: InkWell(
        onTap: () => showCircuitDetail(context, b.first),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              // 13·15·17 shrinks a little instead of breaking in two lines.
              SizedBox(
                width: 58,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(circuits.join('·'), maxLines: 1, style: cell),
                  ),
                ),
              ),
              SizedBox(
                width: 62,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.amps == null ? '—' : t.ampsValue(b.amps!), style: cell),
                    if (b.poles > 1) Text(t.poles(b.poles), style: sub),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            b.gauge == null ? '—' : '${gaugeShort(b.gauge!)} ${b.aluminum ? 'Al' : 'Cu'}',
                            style: cell,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (nec != null) ...[
                          const SizedBox(width: 4),
                          const Ico(Ico.warning, color: C.ember, size: 14),
                        ],
                      ],
                    ),
                    if (b.label.isNotEmpty) Text(b.label, style: sub, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              SizedBox(
                width: 70,
                child: Text(
                  torque == null ? '—' : store.torqueText(torque),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: b.torque == null ? C.muted : C.ink,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              SizedBox(
                width: 44,
                child: Checkbox(
                  value: b.torqued,
                  activeColor: C.ink,
                  semanticLabel: t.markTorqued(circuits.join(', ')),
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    store.setTorqued(b, v ?? false);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.text, required this.selected, required this.onTap, this.warning = false});
  final String text;
  final bool selected;
  final bool warning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? C.ink : (warning ? C.warnBg : C.chip),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? C.onInk : (warning ? C.warnText : C.ink),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.title, this.subtitle, required this.onTap});
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink),
                  ),
                  if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 13, color: C.muted)),
                ],
              ),
            ),
            Ico(Ico.chevron, color: C.muted),
          ],
        ),
      ),
    ),
  );
}

/// Values shared by every breaker of the panel: brand and default torque.
class PanelValuesScreen extends StatefulWidget {
  const PanelValuesScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const PanelValuesScreen());

  @override
  State<PanelValuesScreen> createState() => _PanelValuesScreenState();
}

class _PanelValuesScreenState extends State<PanelValuesScreen> {
  TextEditingController? _brand;
  final _torques = <GaugeRange, TextEditingController>{};
  var _newtonMeters = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_brand != null) return;
    final store = StoreScope.read(context);
    _brand = TextEditingController(text: store.panel.brand);
    _newtonMeters = store.newtonMeters;
    for (final r in GaugeRange.values) {
      _torques[r] = TextEditingController(text: _show(store.panel.defaultTorques[r]));
    }
  }

  @override
  void dispose() {
    _brand?.dispose();
    for (final c in _torques.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _show(double? lbIn) =>
      lbIn == null ? '' : formatNumber(_newtonMeters ? lbIn * newtonMetersPerPoundInch : lbIn);

  double? _parse(String text) {
    final v = double.tryParse(text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0) return null;
    return _newtonMeters ? v / newtonMetersPerPoundInch : v;
  }

  void _setUnit(AppStore store, bool nm) {
    if (nm == _newtonMeters) return;
    setState(() {
      final values = {for (final r in GaugeRange.values) r: _parse(_torques[r]!.text)};
      _newtonMeters = nm;
      for (final r in GaugeRange.values) {
        _torques[r]!.text = _show(values[r]);
      }
    });
    store.setNewtonMeters(nm);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    final ranges = {GaugeRange.small: t.rangeSmall, GaugeRange.medium: t.rangeMedium, GaugeRange.large: t.rangeLarge};
    final unit = _newtonMeters ? 'N·m' : 'lb-in';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: C.overlay,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: t.panelValues),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    Text(panelName(t, store.panel), style: TextStyle(fontSize: 14, color: C.muted)),
                    const SizedBox(height: 16),
                    SectionLabel(t.brandSeries),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _brand,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(hintText: t.brandHint, filled: true, fillColor: C.card),
                      onChanged: store.setPanelBrand,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(child: SectionLabel(t.defaultTorque)),
                        SizedBox(
                          width: 150,
                          child: Segmented(
                            labels: const ['lb-in', 'N·m'],
                            selected: {_newtonMeters ? 1 : 0},
                            onChanged: (i) => _setUnit(store, i == 1),
                            height: 34,
                            radius: 10,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final r in GaugeRange.values) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ranges[r]!,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.ink),
                            ),
                          ),
                          SizedBox(
                            width: 130,
                            child: TextField(
                              controller: _torques[r],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.right,
                              decoration: InputDecoration(
                                suffixText: unit,
                                hintText: '—',
                                filled: true,
                                fillColor: C.card,
                                isDense: true,
                              ),
                              onChanged: (v) => store.setDefaultTorque(r, _parse(v)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(t.defaultTorqueHelp, style: TextStyle(fontSize: 13, color: C.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
