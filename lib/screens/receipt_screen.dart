import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/receipt.dart';
import 'cart_screen.dart';
import 'receipt_pdf_screen.dart';

/// A past order's receipt, with Reorder and Print / Save PDF.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.order});
  final Order order;

  void _reorder(BuildContext context) {
    HapticFeedback.mediumImpact();
    for (final l in order.lines) {
      cart.add(l.item, l.size, l.qty, custom: l.custom);
    }
    Navigator.of(context).push(SlideUpRoute(page: const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.espresso,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      dark: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text('Order #${order.number}',
                              style: serif(22, color: AppColors.cream)),
                          Text(
                            friendlyDate(order.time),
                            style: TextStyle(
                              color: AppColors.cream.withValues(alpha: 0.55),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 46),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Receipt(
                    order: order,
                    delay: const Duration(milliseconds: 350),
                  ),
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 300),
                offset: const Offset(0, 0.6),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          key: const Key('reorder'),
                          onTap: () => _reorder(context),
                          color: const Color(0xFF4A3529),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.replay_rounded,
                                  color: AppColors.cream, size: 20),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Reorder',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.cream,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: PrintReceiptButton(order: order)),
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

/// Opens the real PDF invoice (preview → print / save / share).
class PrintReceiptButton extends StatelessWidget {
  const PrintReceiptButton({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      key: const Key('print_receipt'),
      onTap: () => Navigator.of(context)
          .push(SlideUpRoute(page: ReceiptPdfScreen(order: order))),
      color: AppColors.caramel,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.print_rounded, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Print / PDF',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
