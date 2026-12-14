import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'l10n/app_localizations.dart';
import 'src/photos.dart';

import 'src/screens/lookup_screen.dart';
import 'src/screens/panel_screen.dart';
import 'src/screens/schemes_screen.dart';
import 'src/screens/tutorial_screen.dart';
import 'src/store.dart';
import 'src/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Lato'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final store = AppStore(prefs);
  runApp(CircuitColorsApp(store: store));
  // Photos left behind by a replaced breaker are removed on the next start.
  initPhotos().then((_) => cleanPhotos(store.usedPhotos)).ignore();
}

/// The phone's main language if the app has it, English otherwise.
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final main = (preferred == null || preferred.isEmpty) ? null : preferred.first;
  for (final s in supported) {
    if (s.languageCode == main?.languageCode) return s;
  }
  return const Locale('en');
}

class CircuitColorsApp extends StatefulWidget {
  const CircuitColorsApp({super.key, required this.store});
  final AppStore store;

  @override
  State<CircuitColorsApp> createState() => _CircuitColorsAppState();
}

class _CircuitColorsAppState extends State<CircuitColorsApp> with WidgetsBindingObserver {
  // Keeps the screen on while the app is open if Settings says so: it's used
  // with the hands busy in front of an open panel. Re-applied on resume
  // because the flag belongs to the window, which Android may recreate.
  void _applyWakelock() => WakelockPlus.toggle(enable: widget.store.keepScreenOn);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(_applyWakelock);
    _applyWakelock();
  }

  @override
  void dispose() {
    widget.store.removeListener(_applyWakelock);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _applyWakelock();
  }

  @override
  void didChangePlatformBrightness() {
    if (widget.store.theme == AppTheme.system) setState(() {});
  }

  // The palette in C is read at build time, so a theme change marks every
  // element for rebuild, const widgets included.
  void _applyTheme(BuildContext context) {
    final dark = switch (widget.store.theme) {
      AppTheme.light => false,
      AppTheme.dark => true,
      AppTheme.system => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
    };
    if (dark == C.dark) return;
    C.dark = dark;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) rebuildAll(this.context);
    });
  }

  @override
  Widget build(BuildContext context) => StoreScope(
    store: widget.store,
    child: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        _applyTheme(context);
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: widget.store.language == null ? null : Locale(widget.store.language!),
          localeListResolutionCallback: resolveLocale,
          theme: buildTheme(),
          home: const HomeShell(),
        );
      },
    ),
  );
}

/// The three tabs of the bottom bar: Panel, Search, Colors.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // First run: offer the tour once; it can be skipped on any page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !StoreScope.read(context).tutorialSeen) Navigator.of(context).push(TutorialScreen.route());
    });
  }

  void setTab(int t) => setState(() => _tab = t);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setTab(0);
    },
    child: Scaffold(
      body: IndexedStack(index: _tab, children: const [PanelScreen(), LookupScreen(), SchemesScreen()]),
      bottomNavigationBar: _BottomBar(tab: _tab, onTab: setTab),
    ),
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.tab, required this.onTab});
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final items = [(t.tabPanel, Ico.panel), (t.tabSearch, Ico.search), (t.tabColors, Ico.colors)];
    return Container(
      decoration: BoxDecoration(
        color: C.card,
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Tap(
                    radius: 0,
                    selected: tab == i,
                    onTap: () => onTab(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Ico(items[i].$2, color: tab == i ? C.ember : C.muted),
                        const SizedBox(height: 2),
                        Text(
                          items[i].$1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: tab == i ? FontWeight.w900 : FontWeight.w700,
                            color: tab == i ? C.ink : C.muted,
                          ),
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
  }
}
