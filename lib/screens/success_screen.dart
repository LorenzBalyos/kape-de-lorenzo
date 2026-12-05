import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/receipt.dart';
import 'receipt_screen.dart' show PrintReceiptButton;
import 'shell_screen.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key, required this.order});

  final Order order;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _backToMenu() {
    Navigator.of(context).pushAndRemoveUntil(
      FadeScaleRoute(page: const MainShell()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final pop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.7, curve: Curves.elasticOut),
    );
    final ring = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.1, 1, curve: Curves.easeOutCubic),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.espresso,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: ring,
                              builder: (_, _) => Container(
                                width: 96 + ring.value * 74,
                                height: 96 + ring.value * 74,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.caramel.withValues(
                                        alpha: (1 - ring.value) * 0.6),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            ScaleTransition(
                              scale: pop,
                              child: Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.caramel,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.caramel
                                          .withValues(alpha: 0.45),
                                      blurRadius: 40,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 52),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 400),
                        child: Text(
                          'Order placed!',
                          style: serif(34, color: AppColors.cream),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 520),
                        child: Text(
                          'Order #${order.number}  ·  ${peso(order.total)}',
                          style: const TextStyle(
                            color: AppColors.caramel,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 640),
                        child: Text(
                          _message(order),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.cream.withValues(alpha: 0.6),
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 780),
                        child: _progress(),
                      ),
                      const SizedBox(height: 30),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 900),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt_long_rounded,
                                color: AppColors.caramel, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Your receipt',
                              style: serif(18, color: AppColors.cream),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Receipt(
                        order: order,
                        delay: const Duration(milliseconds: 1100),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: FadeSlideIn(
                  delay: const Duration(milliseconds: 950),
                  offset: const Offset(0, 0.6),
                  child: Row(
                    children: [
                      Expanded(child: PrintReceiptButton(order: order)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          key: const Key('back_to_menu'),
                          onTap: _backToMenu,
                          color: AppColors.cream,
                          child: const Text(
                            'Back to menu',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.espresso,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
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

  /// What happens next, depending on order type and payment.
  String _message(Order order) {
    final total = peso(order.total);
    return switch (order.payment) {
      PaymentMethod.counter => order.type == OrderType.dineIn
          ? 'Please pay $total at the counter and show\norder #${order.number}. Then grab a seat!'
          : "Please pay $total at the counter.\nWe'll call order #${order.number} when it's ready.",
      PaymentMethod.qr => order.type == OrderType.delivery
          ? 'Payment received via QR Ph.\nYour order is being prepared for delivery.'
          : "Payment received via QR Ph.\nWe're brewing it with love!",
      PaymentMethod.cod =>
        'Please prepare $total cash for the rider.\nArriving in about 30–45 minutes.',
    };
  }

  Widget _progress() {
    final delivery = widget.order.type == OrderType.delivery;
    final steps = delivery
        ? const ['Received', 'Preparing', 'On the way', 'Delivered']
        : const ['Received', 'Brewing', 'Ready'];
    final step = 1 / (steps.length - 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: step),
      duration: const Duration(milliseconds: 2600),
      curve: Curves.easeInOutCubic,
      builder: (_, value, _) => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: AppColors.cream.withValues(alpha: 0.12),
              color: AppColors.caramel,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: i == 0
                        ? Alignment.centerLeft
                        : i == steps.length - 1
                            ? Alignment.centerRight
                            : Alignment.center,
                    child: Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: value >= i * step - 0.01
                            ? AppColors.cream
                            : AppColors.cream.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
