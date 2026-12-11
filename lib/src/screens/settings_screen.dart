import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../store.dart';
import '../ui.dart';

const sourceUrl = 'https://github.com/fervalis/circuit-colors';

/// Settings: language, keep the screen on, and about/license.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const SettingsScreen());

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = context.t;
    // Language names stay in their own language so anyone can find theirs.
    final languages = [(null, t.languageAuto), ('en', 'English'), ('es', 'Español')];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: t.settings),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    SectionLabel(t.language),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        for (final (code, label) in languages)
                          _RadioRow(
                            label: label,
                            selected: store.language == code,
                            onTap: () => store.setLanguage(code),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(t.screen),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        MergeSemantics(
                          child: Tap(
                            onTap: () => store.setKeepScreenOn(!store.keepScreenOn),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(t.keepScreenOn, style: _rowTitle),
                                        const SizedBox(height: 2),
                                        Text(
                                          t.keepScreenOnHelp,
                                          style: const TextStyle(fontSize: 13, color: C.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Switch(
                                    value: store.keepScreenOn,
                                    onChanged: store.setKeepScreenOn,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: C.ember,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(t.about),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.appTitle,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: C.ink,
                                ),
                              ),
                              FutureBuilder(
                                future: PackageInfo.fromPlatform(),
                                builder: (context, snap) => Text(
                                  snap.hasData ? t.versionLabel(snap.data!.version) : ' ',
                                  style: const TextStyle(fontSize: 14, color: C.muted),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(t.freeSoftware, style: const TextStyle(fontSize: 14, color: C.ink)),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: C.line),
                        _LinkRow(
                          title: t.sourceCode,
                          subtitle: sourceUrl.replaceFirst('https://', ''),
                          onTap: () {
                            Clipboard.setData(const ClipboardData(text: sourceUrl));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.copied)));
                          },
                        ),
                        const Divider(height: 1, color: C.line),
                        _LinkRow(
                          title: t.licenses,
                          onTap: () => showLicensePage(
                            context: context,
                            applicationName: t.appTitle,
                            applicationLegalese: '© 2026 Fervalis · GNU GPL v3',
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
      ),
    );
  }
}

const _rowTitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink);

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: Tap(
      radius: 0,
      semanticsLabel: label,
      selected: selected,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(child: Text(label, style: _rowTitle)),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? C.ember : C.lineStrong, width: 2),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(color: C.ember, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, this.subtitle, required this.onTap});
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    radius: 0,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _rowTitle),
                if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 13, color: C.muted)),
              ],
            ),
          ),
          const Ico(Ico.chevron, color: C.muted, size: 20),
        ],
      ),
    ),
  );
}
