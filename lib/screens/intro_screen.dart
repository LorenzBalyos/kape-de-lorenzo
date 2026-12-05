import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';
import 'shell_screen.dart';

/// Landing page: aged paper with a coffee stain, the quote on top and a
/// pile of roasted beans rising from the bottom.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  // Slow breathing drift for the stain and the beans.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat(reverse: true);

  static const _paperTop = Color(0xFFEBD5B5);
  static const _paperBottom = Color(0xFFF5E8D4);
  static const _stain = Color(0xFF6E401F);

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  void _start() {
    Navigator.of(context).push(
      FadeScaleRoute(
        page: const MainShell(),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(color: Color(0x66000000), blurRadius: 12)];
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _paperBottom,
        body: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Paper.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_paperTop, _paperBottom],
                  ),
                ),
              ),
              const CustomPaint(painter: _PaperGrainPainter()),
              // Coffee stain soaking the top of the paper.
              AnimatedBuilder(
                animation: _drift,
                builder: (_, _) {
                  final t = Curves.easeInOut.transform(_drift.value);
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(-0.1 + t * 0.2, -0.78),
                        radius: 1.05 + t * 0.05,
                        colors: [
                          _stain.withValues(alpha: 0.92),
                          _stain.withValues(alpha: 0.65),
                          _stain.withValues(alpha: 0.18),
                          _stain.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.38, 0.62, 0.8],
                      ),
                    ),
                  );
                },
              ),
              // Pile of beans rising from the bottom.
              Positioned(
                left: -size.width * 0.3,
                right: -size.width * 0.3,
                bottom: -size.height * 0.1,
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 1400),
                  offset: const Offset(0, 0.35),
                  child: AnimatedBuilder(
                    animation: _drift,
                    builder: (_, child) => Transform.scale(
                      scale: 1 + Curves.easeInOut.transform(_drift.value) * 0.04,
                      alignment: Alignment.bottomCenter,
                      child: child,
                    ),
                    child: Image.asset(
                      'assets/photos/beans.png',
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 26),
                  child: Column(
                    children: [
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 250),
                        offset: const Offset(0, -0.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const LogoMark(size: 40, color: AppColors.cream),
                            const SizedBox(width: 10),
                            Text(
                              'KAPE DE LORENZO',
                              style: TextStyle(
                                color: AppColors.cream.withValues(alpha: 0.95),
                                letterSpacing: 4,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                shadows: shadow,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 500),
                        // Scales down on narrow screens instead of wrapping.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Pag malungkot ka,\ninom ka lang ng kape.',
                            textAlign: TextAlign.center,
                            style: serif(34, color: Colors.white, height: 1.15)
                                .copyWith(shadows: shadow),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 680),
                        child: Text.rich(
                          const TextSpan(
                            text: 'Sigurado malungkot ka pa rin…\n',
                            children: [
                              TextSpan(
                                text: 'at least nakapag-kape ka! ☕',
                                style: TextStyle(
                                  color: Color(0xFFF6D58E),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.cream.withValues(alpha: 0.95),
                            fontSize: 16,
                            height: 1.5,
                            shadows: shadow,
                          ),
                        ),
                      ),
                      const Spacer(),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 950),
                        offset: const Offset(0, 0.8),
                        child: PrimaryButton(
                          key: const Key('get_started'),
                          color: AppColors.cream,
                          onTap: _start,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Started',
                                style: TextStyle(
                                  color: AppColors.espresso,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded,
                                  color: AppColors.espresso, size: 20),
                            ],
                          ),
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

/// Faint speckles that give the background an old-paper feel.
class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final dark = Paint()..color = const Color(0xFF6E401F).withValues(alpha: 0.06);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.10);
    for (var i = 0; i < 1400; i++) {
      final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
      canvas.drawCircle(p, 0.4 + rnd.nextDouble() * 1.1, i.isEven ? dark : light);
    }
  }

  @override
  bool shouldRepaint(_PaperGrainPainter old) => false;
}
