import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../ui.dart';

/// Saved panels: open one, create, rename, duplicate or delete.
class PanelsScreen extends StatelessWidget {
  const PanelsScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const PanelsScreen());

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: C.overlay,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: t.panels),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(t.panelsHelp, style: TextStyle(fontSize: 14, color: C.muted)),
                    const SizedBox(height: 14),
                    for (final p in store.panels) ...[
                      _PanelCard(
                        panel: p,
                        open: p.id == store.panel.id,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.openPanel(p.id);
                          Navigator.of(context).pop();
                        },
                        onMore: () => _actions(context, p),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Tap(
                      radius: 16,
                      border: Border.all(color: C.ink, width: 2),
                      onTap: () => _create(context),
                      child: SizedBox(
                        height: 56,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Ico(Ico.plus, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              t.newPanel,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: C.ink),
                            ),
                          ],
                        ),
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

  /// A name nobody uses yet: "Panel 2", "Panel 3"…
  static String _freeName(BuildContext context, AppStore store) {
    final used = {for (final p in store.panels) panelName(context.t, p)};
    var n = store.panels.length + 1;
    while (used.contains(context.t.defaultPanelName(n))) {
      n++;
    }
    return context.t.defaultPanelName(n);
  }

  Future<void> _create(BuildContext context) async {
    final store = StoreScope.read(context);
    final name = await askPanelName(context, title: context.t.newPanel, action: context.t.create);
    if (name == null || !context.mounted) return;
    store.addPanel(name.isEmpty ? _freeName(context, store) : name);
    Navigator.of(context).pop();
  }

  void _actions(BuildContext context, PanelData p) {
    final store = StoreScope.read(context);
    final t = context.t;
    final canDelete = store.panels.length > 1;
    showModalBottomSheet<void>(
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
                panelName(t, p),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
              ),
              Text(_summary(context, store, p), style: TextStyle(fontSize: 14, color: C.muted)),
              const SizedBox(height: 16),
              SecondaryButton(
                t.rename,
                onTap: () async {
                  Navigator.pop(sheet);
                  final name = await askPanelName(context, title: t.rename, action: t.save, initial: panelName(t, p));
                  if (name != null && name.isNotEmpty) store.renamePanel(p, name);
                },
              ),
              const SizedBox(height: 8),
              SecondaryButton(
                t.duplicate,
                onTap: () async {
                  Navigator.pop(sheet);
                  final name = await askPanelName(
                    context,
                    title: t.duplicate,
                    action: t.create,
                    initial: t.copyName(panelName(t, p)),
                  );
                  if (name == null || !context.mounted) return;
                  store.duplicatePanel(p, name.isEmpty ? _freeName(context, store) : name);
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 8),
              if (canDelete)
                SecondaryButton(
                  t.deletePanel,
                  onTap: () async {
                    Navigator.pop(sheet);
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: Text(t.deletePanelTitle(panelName(t, p))),
                        content: Text(t.deletePanelBody(p.labelCount)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t.cancel)),
                          TextButton(onPressed: () => Navigator.pop(d, true), child: Text(t.delete)),
                        ],
                      ),
                    );
                    if (ok == true) store.deletePanel(p);
                  },
                )
              else
                Text(t.lastPanelNote, style: TextStyle(fontSize: 13, color: C.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "48 circuits · Low · 120/208 V · 3 labels"
String _summary(BuildContext context, AppStore store, PanelData p) {
  final t = context.t;
  final volts = p.voltage == Voltage.low
      ? t.lowButton(store.lowScheme.voltage)
      : t.highButton(store.highScheme.voltage);
  return '${t.circuitsCount(p.count)} · $volts · ${t.labelsShort(p.labelCount)}';
}

/// Asks for a panel name. Returns null if cancelled, '' if left empty.
Future<String?> askPanelName(
  BuildContext context, {
  required String title,
  required String action,
  String initial = '',
}) {
  final t = context.t;
  final controller = TextEditingController(text: initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: initial.length);
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (v) => Navigator.pop(d, v.trim()),
        style: TextStyle(fontSize: 16, color: C.ink),
        decoration: fieldDecoration(hint: t.panelNameHint).copyWith(labelText: t.panelName, counterText: ''),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(t.cancel)),
        TextButton(onPressed: () => Navigator.pop(d, controller.text.trim()), child: Text(action)),
      ],
    ),
  ).whenComplete(() => WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose()));
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.panel, required this.open, required this.onTap, required this.onMore});
  final PanelData panel;
  final bool open;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    return Tap(
      color: C.card,
      radius: 16,
      border: Border.all(color: open ? C.amber : C.line, width: open ? 2 : 1),
      selected: open,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(open ? 14 : 15, open ? 8 : 9, 4, open ? 8 : 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    panelName(t, panel),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: C.ink),
                  ),
                  Text(_summary(context, store, panel), style: TextStyle(fontSize: 13, color: C.muted)),
                ],
              ),
            ),
            if (open)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: C.amberSoft, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  t.openBadge,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: C.badgeText),
                ),
              ),
            IconButton(
              tooltip: t.panelActions(panelName(t, panel)),
              onPressed: onMore,
              icon: Ico(Ico.more, color: C.muted, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
