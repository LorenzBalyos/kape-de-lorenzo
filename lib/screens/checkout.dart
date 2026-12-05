import 'dart:async';

import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import 'success_screen.dart';

/// Saves the order, empties the bag and shows the success screen.
void finishOrder(BuildContext context, Order order) {
  store.addOrder(order);
  cart.clear();
  Navigator.of(context).pushAndRemoveUntil(
    FadeScaleRoute(
      page: SuccessScreen(order: order),
      duration: const Duration(milliseconds: 800),
    ),
    (route) => route.isFirst,
  );
}

/// "Scan to pay" screen for QR Ph payments (GCash, Maya, banks).
class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key, required this.order});
  final Order order;

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  late final Timer _timer;
  int _secondsLeft = 5 * 60;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        _timer.cancel();
        Navigator.of(context).pop();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scan.dispose();
    super.dispose();
  }

  Future<void> _paid() async {
    if (_confirming) return;
    HapticFeedback.mediumImpact();
    setState(() => _confirming = true);
    await Future.delayed(const Duration(milliseconds: 1300));
    if (mounted) finishOrder(context, widget.order);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final mm = (_secondsLeft ~/ 60).toString();
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final payload = 'QRPH|KAPE DE LORENZO|${order.qrReference}|'
        'SI ${order.invoiceLabel}|PHP ${money(order.total)}';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.espresso,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.close_rounded,
                      dark: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Center(
                        child: Text('Scan to pay',
                            style: serif(24, color: AppColors.cream)),
                      ),
                    ),
                    const SizedBox(width: 46),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
                  child: Column(
                    children: [
                      FadeSlideIn(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0B3C8C),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'QR Ph',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Flexible(
                                    child: Text(
                                      'KAPE DE LORENZO',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                        color: AppColors.espresso,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              AspectRatio(
                                aspectRatio: 1,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: QrPainter(payload),
                                      ),
                                    ),
                                    // Animated scanning line.
                                    AnimatedBuilder(
                                      animation: _scan,
                                      builder: (_, _) => Align(
                                        alignment: Alignment(
                                          0,
                                          -1 +
                                              2 *
                                                  Curves.easeInOut
                                                      .transform(_scan.value),
                                        ),
                                        child: Container(
                                          height: 3,
                                          decoration: BoxDecoration(
                                            color: AppColors.caramel,
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.caramel
                                                    .withValues(alpha: 0.6),
                                                blurRadius: 12,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(peso(order.total), style: serif(36)),
                              const SizedBox(height: 2),
                              Text(
                                'Ref. ${order.qrReference}',
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 200),
                        child: Text(
                          'Open GCash, Maya or your bank app, tap "Scan QR" '
                          'and point it at this code.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.cream.withValues(alpha: 0.7),
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 300),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.timer_outlined,
                                color: AppColors.caramel, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Code expires in $mm:$ss',
                              style: const TextStyle(
                                color: AppColors.caramel,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrimaryButton(
                  key: const Key('qr_paid'),
                  onTap: _paid,
                  color: AppColors.caramel,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _confirming
                        ? const Row(
                            key: ValueKey('checking'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'Confirming payment…',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            "I've paid",
                            key: ValueKey('paid'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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

/// Paints a real, scannable QR code.
class QrPainter extends CustomPainter {
  QrPainter(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1C1C1C);
    for (final e in Barcode.qrCode().make(data, width: size.width, height: size.height)) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), paint);
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) => old.data != data;
}
