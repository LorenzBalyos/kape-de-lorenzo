import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/item_art.dart';
import '../widgets/logo.dart';
import 'details_screen.dart';

/// Home: an auto-playing carousel of the Barista's Favorites.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const _autoPlay = Duration(milliseconds: 4200);

  final List<(MenuItem, String)> _picks = [
    for (final (name, note) in baristaPicks)
      (menu.firstWhere((m) => m.name == name), note),
  ];

  /// Pages repeat forever, so start far from page 0 to allow swiping left.
  late final int _start = _picks.length * 1000;
  late final PageController _pager =
      PageController(viewportFraction: 0.66, initialPage: _start);
  late double _page = _start.toDouble();

  /// Fills the active dot; when full, the next drink slides in.
  late final AnimationController _auto =
      AnimationController(vsync: this, duration: _autoPlay)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _next();
        });

  /// Drives the orbiting beans and the floating drink.
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  int get _index => _page.round() % _picks.length;

  @override
  void initState() {
    super.initState();
    _pager.addListener(() => setState(() => _page = _pager.page ?? _page));
    _auto.forward();
  }

  @override
  void dispose() {
    _pager.dispose();
    _auto.dispose();
    _orbit.dispose();
    super.dispose();
  }

  void _next() {
    if (!mounted) return;
    // Only advance while Home is on screen (not behind a details page).
    if ((ModalRoute.of(context)?.isCurrent ?? true) && _pager.hasClients) {
      _pager.nextPage(
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );
    }
    _auto.forward(from: 0);
  }

  void _goTo(int index) {
    HapticFeedback.selectionClick();
    final current = _page.round();
    var delta = index - current % _picks.length;
    if (delta > _picks.length / 2) delta -= _picks.length;
    if (delta < -_picks.length / 2) delta += _picks.length;
    _pager.animateToPage(
      current + delta,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
    _auto.forward(from: 0);
  }

  void _open(MenuItem item) {
    Navigator.of(context).push(FadeScaleRoute(page: DetailsScreen(item: item)));
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final (item, note) = _picks[_index];
    const morph = Duration(milliseconds: 900);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: AnimatedContainer(
          duration: morph,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.cream,
                Color.lerp(AppColors.cream, item.accent, 0.7)!,
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                FadeSlideIn(
                  offset: const Offset(0, -0.4),
                  child: _topBar(),
                ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$_greeting ☕',
                              style: const TextStyle(
                                  color: AppColors.muted, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text("Barista's Favorites", style: serif(32)),
                          const SizedBox(height: 2),
                          const Text(
                            'Hand-picked by our baristas this week',
                            style: TextStyle(color: AppColors.mocha, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(child: _stage(item)),
                _dots(),
                const SizedBox(height: 14),
                _info(item, note),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 400),
                  offset: const Offset(0, 0.6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: PrimaryButton(
                      key: const Key('order_now'),
                      onTap: () => _open(item),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Order now',
                            style: TextStyle(
                              color: AppColors.cream,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward_rounded,
                              color: AppColors.cream, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: kNavSpace),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(
        children: [
          const LogoMark(size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kape De Lorenzo',
              style: serif(22),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const BagButton(),
        ],
      ),
    );
  }

  /// The carousel with its glowing backdrop and orbiting coffee beans.
  Widget _stage(MenuItem item) {
    return LayoutBuilder(
      builder: (context, c) {
        final art = math.min(c.maxHeight * 0.86, c.maxWidth * 0.6);
        return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              width: art * 1.05,
              height: art * 1.05,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  item.accent,
                  item.accent.withValues(alpha: 0),
                ]),
              ),
            ),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _orbit,
                builder: (_, _) => CustomPaint(
                  size: Size.square(art * 1.08),
                  painter: _OrbitPainter(_orbit.value),
                ),
              ),
            ),
            PageView.builder(
              controller: _pager,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (_) => HapticFeedback.selectionClick(),
              itemBuilder: (context, i) {
                final pick = _picks[i % _picks.length].$1;
                final delta = _page - i;
                final distance = delta.abs().clamp(0.0, 1.0);
                return Center(
                  child: Opacity(
                    opacity: 1 - distance * 0.55,
                    child: Transform.translate(
                      offset: Offset(0, distance * 40),
                      child: Transform.rotate(
                        angle: delta * -0.16,
                        child: Transform.scale(
                          scale: 1 - distance * 0.35,
                          child: GestureDetector(
                            onTap: () => distance < 0.5
                                ? _open(pick)
                                : _pager.animateToPage(i,
                                    duration: const Duration(milliseconds: 600),
                                    curve: Curves.easeOutCubic),
                            child: AnimatedBuilder(
                              animation: _orbit,
                              // The centred drink floats gently.
                              builder: (_, child) => Transform.translate(
                                offset: Offset(
                                    0,
                                    math.sin(_orbit.value * math.pi * 8) *
                                        6 *
                                        (1 - distance)),
                                child: child,
                              ),
                              child: Hero(
                                tag: pick.heroTag,
                                child: ItemArt(item: pick, size: art),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Rank badge.
            Positioned(
              top: 6,
              left: 24,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: a, child: child),
                ),
                child: Container(
                  key: ValueKey(_index),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.espresso,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 15, color: AppColors.caramel),
                      const SizedBox(width: 5),
                      Text(
                        "Barista's pick #${_index + 1}",
                        style: const TextStyle(
                          color: AppColors.cream,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Tappable dots; the active one fills up until the next drink appears.
  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _picks.length; i++)
          GestureDetector(
            key: Key('dot_$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _goTo(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                width: i == _index ? 30 : 8,
                height: 8,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.espresso.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                child: i == _index
                    ? AnimatedBuilder(
                        animation: _auto,
                        builder: (_, _) => FractionallySizedBox(
                          widthFactor: _auto.value,
                          heightFactor: 1,
                          child: const ColoredBox(color: AppColors.espresso),
                        ),
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _info(MenuItem item, String note) {
    return SizedBox(
      height: 96,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.3), end: Offset.zero)
                .animate(animation),
            child: child,
          ),
        ),
        child: Padding(
          key: ValueKey(item.name),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                item.name,
                style: serif(28),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    peso(item.price),
                    style: const TextStyle(
                      color: AppColors.caramel,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.muted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    '${item.kcal} kcal',
                    style: const TextStyle(color: AppColors.muted, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '“$note”',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.mocha,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A slowly turning dashed ring with three coffee beans orbiting it.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    // Dashed ring.
    final dash = Paint()
      ..color = AppColors.caramel.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const dashes = 48;
    for (var i = 0; i < dashes; i++) {
      final a = (i / dashes + t * 0.25) * math.pi * 2;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a,
          math.pi * 2 / dashes * 0.45, false, dash);
    }

    // Coffee beans.
    for (var k = 0; k < 3; k++) {
      final a = (t + k / 3) * math.pi * 2;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a + math.pi / 4);
      final bean = Rect.fromCenter(center: Offset.zero, width: 15, height: 21);
      canvas.drawOval(
        bean.shift(const Offset(1.5, 2)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawOval(
        bean,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [Color(0xFF8A5A3C), Color(0xFF4A2A1C)],
          ).createShader(bean),
      );
      // Center crease.
      canvas.drawPath(
        Path()
          ..moveTo(0, -9)
          ..quadraticBezierTo(4, 0, 0, 9),
        Paint()
          ..color = const Color(0xFFE9C9A0).withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.t != t;
}
