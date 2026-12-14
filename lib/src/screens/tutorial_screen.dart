import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../model.dart';
import '../store.dart';
import '../tutorial_targets.dart';
import '../ui.dart';

/// First-run guide: one idea per step, each with the whole screen as it
/// looks in the app, the part to use lit up and a curved arrow pointing at
/// it. Optional: it can be skipped and seen again from Settings.
///
/// The screens and the areas come from tool/tutorial (see its README).
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  static Route<void> route() => MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TutorialScreen());

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

/// A step: its text and, except the welcome, the screen and the part of it
/// the arrow points at ([target], a key of [tutorialTargets]).
class _Step {
  const _Step(this.title, this.body, [this.shot, this.target]);
  final String title;
  final String body;
  final String? shot;
  final String? target;
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _pager = PageController();
  var _page = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _finish() {
    StoreScope.read(context).setTutorialSeen();
    Navigator.of(context).maybePop();
  }

  void _go(int page) =>
      _pager.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);

  List<_Step> _steps(BuildContext context) {
    final t = context.t;
    return [
      _Step(t.tutorialWelcomeTitle, t.tutorialWelcomeBody),
      _Step(t.tutPanelTitle, t.tutPanelBody, 'panel', 'panel'),
      _Step(t.tutVoltageTitle, t.tutVoltageBody, 'panel', 'voltage'),
      _Step(t.tutSizeTitle, t.tutSizeBody, 'panel', 'size'),
      _Step(t.tutCircuitTitle, t.tutCircuitBody, 'circuit', 'circuit'),
      _Step(t.tutBreakerTitle, t.tutBreakerBody, 'circuit', 'breaker'),
      _Step(t.tutLabelTitle, t.tutLabelBody, 'sheet-label', 'label'),
      _Step(t.tutPolesTitle, t.tutPolesBody, 'sheet-poles', 'poles'),
      _Step(t.tutPhotosTitle, t.tutPhotosBody, 'sheet-notes', 'photos'),
      _Step(t.tutWireTitle, t.tutWireBody, 'sheet-wire', 'wire'),
      _Step(t.tutDirectoryTitle, t.tutDirectoryBody, 'panel', 'directory'),
      _Step(t.tutPanelsTitle, t.tutPanelsBody, 'panel', 'panels'),
      _Step(t.tutSearchTitle, t.tutSearchBody, 'search', 'search'),
      _Step(t.tutSettingsTitle, t.tutSettingsBody, 'panel', 'settings'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final steps = _steps(context);
    final last = _page == steps.length - 1;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) StoreScope.read(context).setTutorialSeen();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: C.overlay,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                if (_page > 0) _TopBar(page: _page, total: steps.length - 1, onSkip: last ? null : _finish),
                Expanded(
                  child: PageView(
                    controller: _pager,
                    onPageChanged: (p) => setState(() => _page = p),
                    children: [
                      for (final (i, s) in steps.indexed)
                        s.shot == null ? _WelcomePage(step: s) : _StepPage(step: s, active: i == _page),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: _page == 0
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PrimaryButton(t.tutorialTakeTour, onTap: () => _go(1)),
                            const SizedBox(height: 8),
                            SecondaryButton(t.tutorialSkip, onTap: _finish),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(child: SecondaryButton(t.tutorialBack, onTap: () => _go(_page - 1))),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: PrimaryButton(
                                last ? t.tutorialDone : t.tutorialNext,
                                onTap: last ? _finish : () => _go(_page + 1),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Step 3 of 13", a progress bar and Skip.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.page, required this.total, this.onSkip});
  final int page;
  final int total;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    t.tutorialPage(page, total),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: C.muted),
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: page / total),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) =>
                          LinearProgressIndicator(value: v, minHeight: 6, color: C.ember, backgroundColor: C.line),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 48,
            child: onSkip == null
                ? null
                : TextButton(
                    onPressed: onSkip,
                    child: Text(t.tutorialSkip, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const _Texts({required this.step});
  final _Step step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          step.title,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: C.ink, height: 1.15),
        ),
      ),
      const SizedBox(height: 8),
      Text(step.body, style: TextStyle(fontSize: 17, color: C.ink, height: 1.4)),
    ],
  );
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.step});
  final _Step step;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
    children: [
      ExcludeSemantics(
        child: Container(
          height: 240,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: C.header, borderRadius: BorderRadius.circular(24)),
          child: const Center(child: _WelcomeArt()),
        ),
      ),
      const SizedBox(height: 24),
      _Texts(step: step),
    ],
  );
}

/// The text on top, then the phone with the screen, as big as fits.
class _StepPage extends StatelessWidget {
  const _StepPage({required this.step, required this.active});
  final _Step step;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final lang = context.t.localeName.startsWith('es') ? 'es' : 'en';
    final target = tutorialTargets[lang]![step.target]!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Texts(step: step),
          const SizedBox(height: 12),
          Expanded(
            child: ExcludeSemantics(
              child: _Phone(asset: 'assets/tutorial/$lang/${step.shot}.webp', target: target, active: active),
            ),
          ),
        ],
      ),
    );
  }
}

/// Size of the screens in tool/tutorial: width / height.
const _shotAspect = 393 / 852;

/// A phone showing [asset], with the [target] area (fractions of the
/// screen) lit up, a pulsing ring around it and a curved arrow from the side
/// that draws itself each time the step is shown.
class _Phone extends StatefulWidget {
  const _Phone({required this.asset, required this.target, required this.active});
  final String asset;
  final Rect target;
  final bool active;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> with TickerProviderStateMixin {
  late final _arrow = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Phone old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync(restart: true);
  }

  void _sync({bool restart = false}) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _arrow.value = 1;
    } else if (!widget.active) {
      _pulse.stop();
      _arrow.value = 0;
    } else if (restart || _arrow.value == 0) {
      // The arrow draws itself, then the ring pulses a few times.
      _arrow.forward(from: 0).whenComplete(() {
        if (mounted && widget.active) _pulse.repeat(count: 4);
      });
    }
  }

  @override
  void dispose() {
    _arrow.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const frame = 6.0;
      // Room on both sides for the arrow to come in from.
      const side = 52.0;
      var h = box.maxHeight - 8;
      var w = (h - 2 * frame) * _shotAspect + 2 * frame;
      if (w > box.maxWidth - 2 * side) {
        w = box.maxWidth - 2 * side;
        h = (w - 2 * frame) / _shotAspect + 2 * frame;
      }
      final phone = Rect.fromLTWH((box.maxWidth - w) / 2, 0, w, h);
      final screen = phone.deflate(frame);
      final target = Rect.fromLTRB(
        screen.left + widget.target.left * screen.width,
        screen.top + widget.target.top * screen.height,
        screen.left + widget.target.right * screen.width,
        screen.top + widget.target.bottom * screen.height,
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: phone,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF0B1220),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: C.lineStrong),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6))],
              ),
            ),
          ),
          Positioned.fromRect(
            rect: screen,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(widget.asset, fit: BoxFit.fill, excludeFromSemantics: true),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_arrow, _pulse]),
              builder: (context, _) => CustomPaint(
                painter: _SpotPainter(
                  screen: screen,
                  target: target,
                  pulse: _pulse.value,
                  arrow: Curves.easeInOutCubic.transform(_arrow.value),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Dims the screen but the [target], rings it and draws the arrow to it.
class _SpotPainter extends CustomPainter {
  _SpotPainter({required this.screen, required this.target, required this.pulse, required this.arrow});
  final Rect screen;
  final Rect target;
  final double pulse;
  final double arrow;

  static const _ring = C.amber;
  static const _arrowColor = C.ember;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(target, const Radius.circular(12));
    // The rest of the screen, dimmed.
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(screen, const Radius.circular(24)));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(screen)
        ..addRRect(hole),
      Paint()..color = const Color(0x990B1220),
    );
    canvas.restore();
    // The ring, and a softer one growing out of it.
    canvas.drawRRect(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = _ring,
    );
    canvas.drawRRect(
      hole.inflate(2 + 10 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _ring.withValues(alpha: 0.7 * (1 - pulse)),
    );
    if (arrow > 0) _drawArrow(canvas, size);
  }

  void _drawArrow(Canvas canvas, Size size) {
    final Offset start, control, tip;
    if (target.width > screen.width * 0.6) {
      // Wide areas: from the left side to the top (or bottom) edge, so the
      // arrow covers nothing inside.
      final room = target.top - screen.top > 64;
      final edge = room ? target.top - 5 : target.bottom + 5;
      final rise = math.min(80.0, screen.height * 0.12) * (room ? -1 : 1);
      tip = Offset(target.left + math.min(64.0, target.width * 0.2), edge);
      start = Offset(math.max(10, screen.left - 30), (edge + rise).clamp(14, size.height - 14));
      control = Offset(tip.dx, start.dy);
    } else {
      // From the free side nearest the target, curving into its edge.
      final fromLeft = target.center.dx <= screen.center.dx;
      tip = Offset(fromLeft ? target.left - 5 : target.right + 5, target.center.dy);
      final below = target.center.dy < screen.top + screen.height * 0.35;
      final rise = math.min(110.0, screen.height * 0.16) * (below ? 1 : -1);
      final sideX = fromLeft ? screen.left - 30 : screen.right + 30;
      start = Offset(sideX.clamp(10, size.width - 10), (tip.dy + rise).clamp(14, size.height - 14));
      control = Offset(start.dx, tip.dy);
    }
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy);
    final PathMetric metric = path.computeMetrics().first;
    final part = metric.extractPath(0, metric.length * arrow);
    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 9
      ..color = Colors.white;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4.5
      ..color = _arrowColor;
    final tangent = metric.getTangentForOffset(metric.length * arrow)!;
    final head = _head(tangent.position, tangent.vector);
    for (final p in [halo, line]) {
      canvas.drawPath(part, p);
      canvas.drawPath(head, p);
    }
  }

  /// Two strokes back from the tip, along the curve's direction.
  Path _head(Offset tip, Offset direction) {
    final a = math.atan2(direction.dy, direction.dx);
    const len = 15.0, spread = 0.5;
    Offset back(double angle) => tip - Offset(math.cos(angle), math.sin(angle)) * len;
    final l = back(a - spread), r = back(a + spread);
    return Path()
      ..moveTo(l.dx, l.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(r.dx, r.dy);
  }

  @override
  bool shouldRepaint(_SpotPainter old) =>
      old.pulse != pulse || old.arrow != arrow || old.target != target || old.screen != screen;
}

// ---- Welcome illustration, drawn with the app's own pieces. ----

WireColor _w(String id) => wireById(id);

class _WelcomeArt extends StatelessWidget {
  const _WelcomeArt();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final id in ['black', 'red', 'blue']) ...[
            SizedBox(width: 64, child: WirePill(_w(id), height: 28)),
            const SizedBox(width: 6),
          ],
        ],
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final id in ['brown', 'yellow', 'purple']) ...[
            SizedBox(width: 64, child: WirePill(_w(id), height: 28)),
            const SizedBox(width: 6),
          ],
        ],
      ),
      const SizedBox(height: 16),
      const Text(
        'A · B · C',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: C.amber, letterSpacing: 2),
      ),
    ],
  );
}
