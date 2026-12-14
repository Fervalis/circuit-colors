import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../store.dart';
import '../ui.dart';
import 'tutorial_screen.dart';

const sourceUrl = 'https://github.com/fervalis/circuit-colors';
const siteUrl = 'https://circuit-colors.fervalis.com';
const issuesUrl = '$sourceUrl/issues';
const supportEmail = 'support@circuit-colors.fervalis.com';

/// Privacy policy in the app's current language.
String privacyUrl(Locale locale) => locale.languageCode == 'es' ? '$siteUrl/es/privacy' : '$siteUrl/privacy';

/// Opens [url] in the browser; if there is none, copies it and says so.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final copied = context.t.copied;
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok) {
    await Clipboard.setData(ClipboardData(text: url));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }
}

/// Opens the email app with a suggestion to [supportEmail]; if there is
/// none, copies the address. The app has no internet access of its own:
/// suggestions go through the user's email app, only when they send them.
Future<void> sendSuggestion(BuildContext context) async {
  final t = context.t;
  final messenger = ScaffoldMessenger.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  final info = await PackageInfo.fromPlatform();
  final subject = t.suggestionSubject(info.version);
  final body = '\n\n—\nCircuit Colors ${info.version} (${info.buildNumber}) · Android · $locale';
  final uri = Uri.parse(
    'mailto:$supportEmail?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
  );
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok) {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    messenger.showSnackBar(SnackBar(content: Text(t.emailCopied)));
  }
}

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
      value: C.overlay,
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
                    SectionLabel(t.helpSection),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        _LinkRow(
                          title: t.seeTutorial,
                          subtitle: t.seeTutorialHelp,
                          onTap: () => Navigator.of(context).push(TutorialScreen.route()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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
                    SectionLabel(t.appearance),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        for (final (theme, label) in [
                          (AppTheme.system, t.themeSystem),
                          (AppTheme.light, t.themeLight),
                          (AppTheme.dark, t.themeDark),
                        ])
                          _RadioRow(label: label, selected: store.theme == theme, onTap: () => store.setTheme(theme)),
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
                                        Text(t.keepScreenOnHelp, style: TextStyle(fontSize: 13, color: C.muted)),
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
                    SectionLabel(t.cardStyleSection),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        for (final (style, title, help) in [
                          (CardStyle.strip, t.cardStyleStrip, t.cardStyleStripHelp),
                          (CardStyle.classic, t.cardStyleClassic, t.cardStyleClassicHelp),
                          (CardStyle.dot, t.cardStyleDot, t.cardStyleDotHelp),
                          (CardStyle.row, t.cardStyleRow, t.cardStyleRowHelp),
                          (CardStyle.mirror, t.cardStyleMirror, t.cardStyleMirrorHelp),
                        ])
                          _RadioRow(
                            label: title,
                            subtitle: help,
                            leading: _StylePreview(style),
                            selected: store.cardStyle == style,
                            onTap: () => store.setCardStyle(style),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(t.wiresSection),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Row(
                            children: [
                              Expanded(child: Text(t.torqueUnit, style: _rowTitle)),
                              SizedBox(
                                width: 150,
                                child: Segmented(
                                  labels: const ['lb-in', 'N·m'],
                                  selected: {store.newtonMeters ? 1 : 0},
                                  onChanged: (i) => store.setNewtonMeters(i == 1),
                                  height: 36,
                                  radius: 10,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: C.line),
                        MergeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.necCheckTitle, style: _rowTitle),
                                      Text(t.necCheckHelp, style: TextStyle(fontSize: 13, color: C.muted)),
                                    ],
                                  ),
                                ),
                                Switch(value: store.necCheck, onChanged: store.setNecCheck, activeTrackColor: C.ember),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(t.feedback),
                    const SizedBox(height: 10),
                    _Card(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Text(t.feedbackHelp, style: TextStyle(fontSize: 14, color: C.ink)),
                        ),
                        Divider(height: 1, color: C.line),
                        _LinkRow(title: t.sendSuggestion, subtitle: supportEmail, onTap: () => sendSuggestion(context)),
                        Divider(height: 1, color: C.line),
                        _LinkRow(
                          title: t.reportIssue,
                          subtitle: issuesUrl.replaceFirst('https://', ''),
                          onTap: () => openLink(context, issuesUrl),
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
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: C.ink),
                              ),
                              FutureBuilder(
                                future: PackageInfo.fromPlatform(),
                                builder: (context, snap) => Text(
                                  snap.hasData ? t.versionLabel(snap.data!.version) : ' ',
                                  style: TextStyle(fontSize: 14, color: C.muted),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(t.freeSoftware, style: TextStyle(fontSize: 14, color: C.ink)),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: C.line),
                        _LinkRow(
                          title: t.privacyPolicy,
                          subtitle: privacyUrl(Localizations.localeOf(context)).replaceFirst('https://', ''),
                          onTap: () => openLink(context, privacyUrl(Localizations.localeOf(context))),
                        ),
                        Divider(height: 1, color: C.line),
                        _LinkRow(
                          title: t.sourceCode,
                          subtitle: sourceUrl.replaceFirst('https://', ''),
                          onTap: () => openLink(context, sourceUrl),
                        ),
                        Divider(height: 1, color: C.line),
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

TextStyle get _rowTitle => TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink);

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({required this.label, required this.selected, required this.onTap, this.subtitle, this.leading});
  final String label;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: Tap(
      radius: 0,
      semanticsLabel: subtitle == null ? label : '$label, $subtitle',
      selected: selected,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: subtitle == null
                  ? Text(label, style: _rowTitle)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: _rowTitle),
                        Text(subtitle!, style: TextStyle(fontSize: 13, color: C.muted)),
                      ],
                    ),
            ),
            const SizedBox(width: 12),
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
                if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 13, color: C.muted)),
              ],
            ),
          ),
          Ico(Ico.chevron, color: C.muted, size: 20),
        ],
      ),
    ),
  );
}

/// A tiny drawing of one row (two circuits) in a card style.
class _StylePreview extends StatelessWidget {
  const _StylePreview(this.style);
  final CardStyle style;

  static const _red = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    Widget dot(double size) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
    );
    Widget bar(double w, Color c) => Container(
      width: w,
      height: 3,
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
    );
    Widget card(bool left) {
      final Widget inner = switch (style) {
        CardStyle.classic => Container(
          height: 8,
          decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(4)),
        ),
        CardStyle.dot => Row(
          textDirection: left ? TextDirection.ltr : TextDirection.rtl,
          children: [dot(5), const SizedBox(width: 3), bar(10, C.mutedLight)],
        ),
        CardStyle.row => Row(
          textDirection: left ? TextDirection.ltr : TextDirection.rtl,
          children: [bar(14, C.lineStrong)],
        ),
        CardStyle.strip => Row(
          textDirection: left ? TextDirection.ltr : TextDirection.rtl,
          children: [
            Container(
              width: 3,
              height: 11,
              decoration: BoxDecoration(color: _red, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 3),
            Expanded(
              child: Align(
                alignment: left ? Alignment.centerLeft : Alignment.centerRight,
                child: bar(10, C.mutedLight),
              ),
            ),
            Container(
              width: 5,
              height: 6,
              decoration: BoxDecoration(color: C.lineStrong, borderRadius: BorderRadius.circular(1)),
            ),
          ],
        ),
        CardStyle.mirror => Row(
          textDirection: left ? TextDirection.ltr : TextDirection.rtl,
          children: [
            dot(5),
            const SizedBox(width: 3),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [bar(10, C.lineStrong), const SizedBox(height: 2), bar(7, C.mutedLight)],
              ),
            ),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: C.chipStrong, borderRadius: BorderRadius.circular(2)),
            ),
          ],
        ),
      };
      return Expanded(
        child: Container(
          height: 18,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: C.lineStrong),
          ),
          child: inner,
        ),
      );
    }

    return ExcludeSemantics(
      child: Container(
        width: 72,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            card(true),
            SizedBox(width: 10, child: style == CardStyle.row ? Center(child: dot(6)) : null),
            card(false),
          ],
        ),
      ),
    );
  }
}
