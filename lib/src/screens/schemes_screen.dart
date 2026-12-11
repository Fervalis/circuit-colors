import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../ui.dart';
import 'scheme_editor_screen.dart';

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: [
            Text(
              t.colorSchemes,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: C.ink),
            ),
            const SizedBox(height: 2),
            Text(t.schemesSubtitle, style: const TextStyle(fontSize: 14, color: C.muted)),
            const SizedBox(height: 16),
            SectionLabel(t.standard),
            const SizedBox(height: 10),
            for (final s in [lowDefault, highDefault]) ...[
              SchemeCard(scheme: s, onTap: () => _builtInActions(context, s)),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            SectionLabel(t.custom),
            const SizedBox(height: 10),
            for (final s in store.customSchemes) ...[
              SchemeCard(
                scheme: s,
                showChevron: true,
                onTap: () => Navigator.of(context).push(SchemeEditorScreen.route(s)),
              ),
              const SizedBox(height: 10),
            ],
            Tap(
              radius: 16,
              border: Border.all(color: C.ink, width: 2),
              onTap: () => Navigator.of(context).push(SchemeEditorScreen.route(null)),
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Ico(Ico.plus, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      t.newScheme,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: C.ink),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _builtInActions(BuildContext context, PhaseScheme s) {
    final store = StoreScope.read(context);
    final t = context.t;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: const Color(0x8C0D1830),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                schemeName(t, s),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
              ),
              Text(
                '${s.voltage} · ${t.phasesCount(s.phases)} · ${t.notEditable}',
                style: const TextStyle(fontSize: 14, color: C.muted),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                t.useAsLow,
                onTap: () {
                  store.assign(s, low: true);
                  Navigator.pop(sheet);
                },
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                t.useAsHigh,
                onTap: () {
                  store.assign(s, low: false);
                  Navigator.pop(sheet);
                },
              ),
              const SizedBox(height: 8),
              SecondaryButton(
                t.duplicateEdit,
                onTap: () {
                  Navigator.pop(sheet);
                  Navigator.of(context).push(SchemeEditorScreen.route(null, template: s));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SchemeCard extends StatelessWidget {
  const SchemeCard({super.key, required this.scheme, this.onTap, this.showChevron = false});
  final PhaseScheme scheme;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final low = store.usedAsLow(scheme), high = store.usedAsHigh(scheme);
    final inUse = low || high;
    final t = context.t;
    final badge = low && high ? t.inUseBoth : (low ? t.inUseLow : t.inUseHigh);
    final colors = scheme.colors;

    return Tap(
      color: Colors.white,
      radius: 16,
      border: Border.all(color: inUse ? C.amber : C.line, width: inUse ? 2 : 1),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(inUse ? 14 : 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schemeName(t, scheme),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: C.ink),
                      ),
                      Text(
                        '${scheme.voltage} · ${t.phasesCount(scheme.phases)}',
                        style: const TextStyle(fontSize: 13, color: C.muted),
                      ),
                    ],
                  ),
                ),
                if (inUse)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: C.amberSoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      badge,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: C.badgeText),
                    ),
                  ),
                if (showChevron) ...[
                  const SizedBox(width: 8),
                  const Ico(Ico.chevron, color: C.muted, size: 20),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: i < colors.length
                        ? WirePill(
                            colors[i],
                            height: 28,
                            text: '${phaseLetters[i]} · ${wireName(t, colors[i])}',
                          )
                        : const SizedBox(height: 28),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
