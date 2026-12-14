import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../model.dart';
import '../photos.dart';
import '../store.dart';
import '../ui.dart';

/// Opens the circuit / breaker detail as a bottom sheet.
Future<void> showCircuitDetail(BuildContext context, int number) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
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
  bool _loaded = false;

  /// First and last circuit of the breaker (same side, two apart).
  late int _lo;
  late int _hi;
  late final TextEditingController _tag;
  late final TextEditingController _torque;
  late final TextEditingController _notes;
  List<String> _photos = const [];
  int? _amps;
  String? _gauge;
  bool _aluminum = false;
  DateTime? _torquedAt;
  bool _necReviewed = false;
  bool _newtonMeters = false;

  @override
  void initState() {
    super.initState();
    _tag = TextEditingController();
    _torque = TextEditingController();
    _notes = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      // Open the saved breaker as it was; a new one starts as 1 pole.
      final store = StoreScope.read(context);
      final saved = store.breakerOf(widget.number);
      _lo = saved?.first ?? widget.number;
      _hi = saved?.circuits.last ?? widget.number;
      _tag.text = saved?.label ?? '';
      _notes.text = saved?.notes ?? '';
      _photos = saved?.photos ?? const [];
      _amps = saved?.amps;
      _gauge = saved?.gauge;
      _aluminum = saved?.aluminum ?? false;
      _torquedAt = saved?.torquedAt;
      _necReviewed = saved?.necReviewed ?? false;
      _newtonMeters = store.newtonMeters;
      _torque.text = saved?.torque == null ? '' : _display(saved!.torque!);
    }
  }

  @override
  void dispose() {
    _tag.dispose();
    _torque.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _display(double lbIn) => formatNumber(_newtonMeters ? lbIn * newtonMetersPerPoundInch : lbIn);

  /// The torque field in lb-in, or null if empty or not a number.
  double? get _torqueLbIn {
    final v = double.tryParse(_torque.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0) return null;
    return _newtonMeters ? v / newtonMetersPerPoundInch : v;
  }

  /// The breaker's circuits, kept inside the panel and to one pole per
  /// phase; the circuit the sheet was opened from always stays.
  List<int> _circuits(AppStore store) {
    final n = widget.number;
    var lo = _lo > n ? n : _lo;
    var hi = _hi < n ? n : (_hi > store.count ? n + (store.count - n) ~/ 2 * 2 : _hi);
    while ((hi - lo) ~/ 2 + 1 > store.scheme.phases) {
      if (hi - n >= n - lo) {
        hi -= 2;
      } else {
        lo += 2;
      }
    }
    return [for (var c = lo; c <= hi; c += 2) c];
  }

  /// Tapping a neighbor joins it (and any circuit between); tapping a
  /// joined pole releases it and the poles beyond it.
  void _tapPole(int m, List<int> current, int maxPoles) {
    final n = widget.number;
    final lo = current.first;
    final hi = current.last;
    if (m >= lo && m <= hi) {
      if (m == n) return;
      _change(() {
        _lo = m < n ? m + 2 : lo;
        _hi = m < n ? hi : m - 2;
      });
      return;
    }
    final nlo = m < lo ? m : lo;
    final nhi = m > hi ? m : hi;
    if ((nhi - nlo) ~/ 2 + 1 > maxPoles) return;
    HapticFeedback.selectionClick();
    _change(() {
      _lo = nlo;
      _hi = nhi;
    });
  }

  Breaker _draft(AppStore store) {
    final c = _circuits(store);
    return Breaker(
      c.first,
      c.length,
      _tag.text.trim(),
      amps: _amps,
      gauge: _gauge,
      aluminum: _aluminum,
      torque: _torqueLbIn,
      torquedAt: _torquedAt,
      necReviewed: _necReviewed,
      notes: _notes.text.trim(),
      photos: _photos,
    );
  }

  /// Saves the breaker as it is now: called on every change.
  void _persist() {
    final store = StoreScope.read(context);
    final draft = _draft(store);
    if (store.breakerOf(widget.number) == null && draft.isEmpty) return;
    store.putBreaker(draft);
  }

  /// Applies a change to the form and saves it.
  void _change(VoidCallback f) {
    setState(f);
    _persist();
  }

  void _clearLabel() => _change(_tag.clear);

  Future<void> _addPhoto() async {
    final t = context.t;
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (cam, icon, label) in [(true, Ico.camera, t.takePhoto), (false, Ico.image, t.choosePhoto)])
                Tap(
                  radius: 0,
                  onTap: () => Navigator.pop(sheet, cam),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Ico(icon, color: C.ink),
                        const SizedBox(width: 16),
                        Text(
                          label,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (camera == null) return;
    final name = await addPhoto(camera: camera);
    if (name != null && mounted) _change(() => _photos = [..._photos, name]);
  }

  Future<void> _openPhoto(String name) async {
    final deleted = await Navigator.of(context).push<bool>(_PhotoViewer.route(name));
    if (deleted == true && mounted) {
      _change(
        () => _photos = [
          for (final p in _photos)
            if (p != name) p,
        ],
      );
      await deletePhoto(name);
    }
  }

  void _setUnit(bool newtonMeters) {
    final lbIn = _torqueLbIn;
    setState(() {
      _newtonMeters = newtonMeters;
      if (lbIn != null) _torque.text = _display(lbIn);
    });
    StoreScope.read(context).setNewtonMeters(newtonMeters);
  }

  Future<void> _otherAmps() async {
    final t = context.t;
    final ctl = TextEditingController(text: _amps?.toString() ?? '');
    final v = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(t.otherAmpsTitle),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
          onSubmitted: (s) => Navigator.pop(d, int.tryParse(s)),
          decoration: fieldDecoration(hint: '70').copyWith(suffixText: 'A'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(d, int.tryParse(ctl.text)), child: Text(t.save)),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => ctl.dispose());
    if (v != null && v > 0 && mounted) _change(() => _amps = v);
  }

  Future<void> _moreGauges() async {
    final t = context.t;
    final v = await showModalBottomSheet<String>(
      context: context,
      barrierColor: const Color(0x8C0D1830),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.moreGaugesTitle,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in moreGauges)
                    _Chip(isKcmil(g) ? gaugeLong(g) : g, selected: g == _gauge, onTap: () => Navigator.pop(sheet, g)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (v != null && mounted) _change(() => _gauge = v);
  }

  /// The circuits next to this one on the same side: the breaker's poles
  /// joined in one card, the others ready to be joined with a tap.
  List<Widget> _poleList(BuildContext context, AppStore store, List<int> circuits) {
    final t = context.t;
    final n = widget.number;
    final maxPoles = store.scheme.phases;
    final lo = circuits.first;
    final hi = circuits.last;
    Widget row(int m) {
      final joined = m >= lo && m <= hi;
      final nlo = m < lo ? m : lo;
      final nhi = m > hi ? m : hi;
      final canJoin = !joined && (nhi - nlo) ~/ 2 + 1 <= maxPoles;
      final other = store.breakerOf(m);
      final note = m == n
          ? t.poleThis
          : joined
          ? t.poleJoined
          : !canJoin
          ? t.poleMax(maxPoles)
          : other != null && !other.isEmpty
          ? t.poleOtherBreaker
          : t.poleTapToJoin;
      return _NeighborRow(
        info: CircuitInfo(m, store.scheme),
        note: note,
        joined: joined,
        current: m == n,
        enabled: joined ? m != n : canJoin,
        onTap: () => _tapPole(m, circuits, maxPoles),
      );
    }

    // A neighbor that is a pole of another 2 or 3-pole breaker is not
    // offered (joining it would break that breaker up), nor anything past it.
    bool blocked(int m) {
      final b = store.breakerOf(m);
      return b != null && b.poles > 1 && !b.contains(n);
    }

    final reach = 2 * (maxPoles - 1);
    final above = <int>[];
    for (var m = lo - 2; m >= n - reach && m >= 1 && !blocked(m); m -= 2) {
      above.insert(0, m);
    }
    final below = <int>[];
    for (var m = hi + 2; m <= n + reach && m <= store.count && !blocked(m); m += 2) {
      below.add(m);
    }
    return [
      for (final m in above) ...[row(m), const SizedBox(height: 6)],
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12)),
        // Painted over the rows so their fill does not hide the rounded corners.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.poleBorder, width: 1.5),
        ),
        child: Column(
          children: [
            for (final m in circuits) ...[if (m != lo) Divider(height: 1, thickness: 1, color: C.poleDivider), row(m)],
          ],
        ),
      ),
      for (final m in below) ...[const SizedBox(height: 6), row(m)],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final scheme = store.scheme;
    final info = CircuitInfo(widget.number, scheme);
    final circuits = _circuits(store);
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

    return Padding(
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
                    border: Border.all(color: C.wireRing),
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
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: C.ink),
                      ),
                      Text(
                        t.detailPosition(info.isLeft ? t.sideLeftCap : t.sideRightCap, info.row, info.line),
                        style: TextStyle(fontSize: 14, color: C.muted),
                      ),
                      Text(
                        volts == null ? scheme.voltage : t.voltageDetail(volts.$1, volts.$2),
                        style: TextStyle(fontSize: 14, color: C.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionLabel(t.labelOptional),
            const SizedBox(height: 6),
            TextField(
              controller: _tag,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(fontSize: 16, color: C.ink),
              textInputAction: TextInputAction.done,
              onChanged: (_) => _change(() {}),
              decoration: fieldDecoration(hint: t.labelHint).copyWith(
                suffixIcon: _tag.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: t.clearLabel,
                        onPressed: _clearLabel,
                        icon: Ico(Ico.close, color: C.muted, size: 20),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(t.labelAutosave, style: TextStyle(fontSize: 12, color: C.muted)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: SectionLabel(t.breaker)),
                Text(
                  t.poles(circuits.length),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: C.ink),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(t.poleTapHint, style: TextStyle(fontSize: 13, color: C.muted)),
            const SizedBox(height: 10),
            ..._poleList(context, store, circuits),
            const SizedBox(height: 8),
            Text(summary, style: TextStyle(fontSize: 13, color: C.muted)),
            const SizedBox(height: 16),
            SectionLabel(t.notes),
            const SizedBox(height: 6),
            TextField(
              controller: _notes,
              minLines: 3,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(fontSize: 15, height: 1.35, color: C.ink),
              onChanged: (_) => _change(() {}),
              decoration: fieldDecoration(hint: t.notesHint),
            ),
            const SizedBox(height: 4),
            Text(t.notesHelp, style: TextStyle(fontSize: 12, color: C.muted)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: SectionLabel(t.photos)),
                Text(t.photosCount(_photos.length, maxPhotos), style: TextStyle(fontSize: 12, color: C.muted)),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (i, name) in _photos.indexed)
                  Tap(
                    radius: 12,
                    semanticsLabel: t.photoSemantics(i + 1),
                    onTap: () => _openPhoto(name),
                    child: _PhotoThumb(name),
                  ),
                if (_photos.length < maxPhotos)
                  Tap(
                    radius: 12,
                    border: Border.all(color: C.lineStrong, width: 1.5),
                    semanticsLabel: t.addPhoto,
                    onTap: _addPhoto,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Ico(Ico.camera, color: C.muted, size: 26),
                        const SizedBox(height: 6),
                        Text(
                          t.addPhoto,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.muted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(t.photosHelp, style: TextStyle(fontSize: 12, color: C.muted)),
            const SizedBox(height: 16),
            ..._wireSection(context, store),
            const SizedBox(height: 16),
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
                      SharePlus.instance.share(
                        ShareParams(text: lines.join('\n'), sharePositionOrigin: shareOrigin(context)),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: PrimaryButton(t.done, onTap: () => Navigator.of(context).pop())),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension on _DetailSheetState {
  /// Amperage, wire, NEC notice and torque.
  List<Widget> _wireSection(BuildContext context, AppStore store) {
    final t = context.t;
    final ampsChoices = [...commonAmps, if (_amps != null && !commonAmps.contains(_amps)) _amps!];
    final gaugeChoices = [...commonGauges, if (_gauge != null && !commonGauges.contains(_gauge)) _gauge!];
    final material = _aluminum ? 'al' : 'cu';
    final max = _gauge == null ? null : breakerMax(_gauge!, aluminum: _aluminum);
    final ampacity = _gauge == null ? null : wireAmpacity(_gauge!, aluminum: _aluminum);
    final panelTorque = _gauge == null ? null : store.panel.defaultTorques[gaugeRange(_gauge!)];
    final own = _torqueLbIn;
    final date = _torquedAt == null
        ? null
        : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(_torquedAt!);

    Widget? nec;
    if (store.necCheck && _amps != null && max != null) {
      final gauge = gaugeLong(_gauge!);
      if (_amps! <= max) {
        nec = _Note(
          icon: Ico.check,
          text: ampacity == null ? t.necOk(gauge, material, max) : t.necOkAmpacity(gauge, material, ampacity, max),
        );
      } else if (_necReviewed) {
        nec = _Note(
          icon: Ico.check,
          text: t.necReviewed,
          action: t.undo,
          onAction: () => _change(() => _necReviewed = false),
        );
      } else {
        nec = _Note(
          icon: Ico.warning,
          warn: true,
          text: ampacity == null ? t.necWarn(gauge, material, max) : t.necWarnAmpacity(gauge, material, ampacity, max),
          action: t.necMarkReviewed,
          onAction: () => _change(() => _necReviewed = true),
        );
      }
    }

    return [
      SectionLabel(t.amps),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final a in ampsChoices)
            _Chip('$a', selected: a == _amps, onTap: () => _change(() => _amps = a == _amps ? null : a)),
          _Chip(t.other, light: true, onTap: _otherAmps),
        ],
      ),
      const SizedBox(height: 14),
      SectionLabel('${t.wire} (AWG)'),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final g in gaugeChoices)
            _Chip(
              isKcmil(g) ? gaugeLong(g) : g,
              selected: g == _gauge,
              onTap: () => _change(() => _gauge = g == _gauge ? null : g),
            ),
          _Chip(t.more, light: true, onTap: _moreGauges),
        ],
      ),
      const SizedBox(height: 8),
      Segmented(
        labels: [t.copper, t.aluminum],
        selected: {_aluminum ? 1 : 0},
        onChanged: (i) => _change(() => _aluminum = i == 1),
      ),
      if (nec != null) ...[const SizedBox(height: 8), nec],
      const SizedBox(height: 14),
      SectionLabel(t.torque),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _torque,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(6),
              ],
              textInputAction: TextInputAction.done,
              onChanged: (_) => _change(() {}),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
              decoration: fieldDecoration(hint: panelTorque == null ? t.torque : _display(panelTorque))
                  .copyWith(labelText: t.torque, floatingLabelBehavior: FloatingLabelBehavior.never),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 150,
            child: Segmented(
              labels: const ['lb-in', 'N·m'],
              selected: {_newtonMeters ? 1 : 0},
              onChanged: (i) => _setUnit(i == 1),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        [
          if (own != null)
            '${formatNumber(own)} lb-in = ${formatNumber(own * newtonMetersPerPoundInch)} N·m'
          else if (panelTorque != null)
            t.torqueFromPanel(store.torqueText(panelTorque)),
          t.torqueHint,
        ].join(' · '),
        style: TextStyle(fontSize: 12, color: C.muted),
      ),
      const SizedBox(height: 6),
      MergeSemantics(
        child: Tap(
          radius: 12,
          onTap: () => _change(() => _torquedAt = _torquedAt == null ? DateTime.now() : null),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Checkbox(
                  value: _torquedAt != null,
                  activeColor: C.ember,
                  onChanged: (v) => _change(() => _torquedAt = v == true ? DateTime.now() : null),
                ),
                Expanded(
                  child: Text(
                    t.torqued,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.ink),
                  ),
                ),
                if (date != null) Text(date, style: TextStyle(fontSize: 13, color: C.muted)),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

/// A choice button (amperage, wire size).
class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.selected = false, this.light = false, required this.onTap});
  final String text;
  final bool selected;
  final bool light;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    radius: 12,
    color: selected ? C.ink : C.card,
    border: Border.all(color: selected ? C.ink : C.line),
    selected: selected,
    semanticsLabel: text,
    onTap: onTap,
    child: Container(
      height: 44,
      constraints: const BoxConstraints(minWidth: 48),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Center(
        widthFactor: 1,
        child: Text(
          text,
          style: TextStyle(
            fontSize: light ? 14 : 15,
            fontWeight: light ? FontWeight.w700 : FontWeight.w900,
            color: selected ? C.onInk : C.ink,
          ),
        ),
      ),
    ),
  );
}

/// A one-line note under the wire choice: OK, warning or reviewed.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, this.warn = false, this.action, this.onAction});
  final String icon;
  final String text;
  final bool warn;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    padding: warn ? const EdgeInsets.fromLTRB(10, 8, 10, 4) : EdgeInsets.zero,
    decoration: warn ? BoxDecoration(color: C.warnBg, borderRadius: BorderRadius.circular(12)) : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Ico(icon, color: warn ? C.ember : C.ink, size: 16),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text, style: TextStyle(fontSize: 13, color: warn ? C.warnText : C.muted)),
            ),
          ],
        ),
        if (action != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onAction, child: Text(action!)),
          ),
      ],
    ),
  );
}

/// One circuit in the breaker's pole list: joined (inside the breaker's
/// card) or a neighbor that a tap joins.
class _NeighborRow extends StatelessWidget {
  const _NeighborRow({
    required this.info,
    required this.note,
    required this.joined,
    required this.current,
    required this.enabled,
    required this.onTap,
  });
  final CircuitInfo info;
  final String note;
  final bool joined;
  final bool current;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: current ? C.amberChip : C.chip, borderRadius: BorderRadius.circular(8)),
              child: Text(
                '${info.number}',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: C.ink),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: info.wire.color,
                shape: BoxShape.circle,
                border: Border.all(color: C.wireRing),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${wireName(t, info.wire)} · ${t.phaseLabel(info.phase)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: C.ink),
                  ),
                  Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: current ? C.badgeText : C.muted),
                  ),
                ],
              ),
            ),
            if (!joined && enabled) Ico(Ico.plus, color: C.muted, size: 18),
          ],
        ),
      ),
    );
    final semantics = t.poleRowSemantics(info.number, wireName(t, info.wire), info.phase, note);
    if (joined) {
      return Tap(
        radius: 0,
        color: current ? C.amberSoft : C.card,
        semanticsLabel: semantics,
        selected: true,
        onTap: enabled ? onTap : null,
        child: content,
      );
    }
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Tap(
        radius: 12,
        color: C.rowAlt,
        border: Border.all(color: C.lineStrong),
        semanticsLabel: semantics,
        selected: false,
        onTap: enabled ? onTap : null,
        child: content,
      ),
    );
  }
}

/// A breaker photo cut to a square.
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    final file = photoFile(name);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: C.chipStrong,
        child: file == null
            ? null
            : Image.file(
                file,
                fit: BoxFit.cover,
                cacheWidth: 360,
                errorBuilder: (_, _, _) => Center(child: Ico(Ico.image, color: C.muted)),
              ),
      ),
    );
  }
}

/// A photo full screen, zoomable, with a button to delete it. Pops true
/// when the photo is deleted.
class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer(this.name);
  final String name;

  static Route<bool> route(String name) => MaterialPageRoute(builder: (_) => _PhotoViewer(name));

  Future<void> _delete(BuildContext context) async {
    final t = context.t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(t.deletePhoto),
        content: Text(t.deletePhotoBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(d, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final file = photoFile(name);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  maxScale: 5,
                  child: Center(child: file == null ? const SizedBox() : Image.file(file)),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Row(
                  children: [
                    Tap(
                      semanticsLabel: context.t.back,
                      onTap: () => Navigator.pop(context, false),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(child: Ico(Ico.back, color: Colors.white, size: 24)),
                      ),
                    ),
                    const Spacer(),
                    Tap(
                      semanticsLabel: context.t.deletePhoto,
                      onTap: () => _delete(context),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(child: Ico(Ico.trash, color: Colors.white, size: 24)),
                      ),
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
