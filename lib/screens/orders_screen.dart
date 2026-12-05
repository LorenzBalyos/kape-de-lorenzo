import 'package:flutter/material.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/item_art.dart';
import 'favorites_screen.dart' show EmptyState, TabHeader;
import 'receipt_screen.dart';
import 'shell_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final orders = store.orders;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabHeader(
                  title: 'Orders',
                  subtitle: orders.isEmpty
                      ? 'Your order history'
                      : '${orders.length} ${orders.length == 1 ? 'order' : 'orders'} · ${peso(store.totalSpent)} total',
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: orders.isEmpty
                        ? EmptyState(
                            key: const ValueKey('empty'),
                            icon: Icons.receipt_long_outlined,
                            title: 'No orders yet',
                            message:
                                'Your receipts will appear here\nafter your first order.',
                            onBrowse: () => MainShell.of(context)?.goTo(0),
                          )
                        : ListView.separated(
                            key: const ValueKey('list'),
                            padding:
                                const EdgeInsets.fromLTRB(20, 4, 20, kNavSpace),
                            itemCount: orders.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) => FadeSlideIn(
                              delay: Duration(milliseconds: 70 * (i % 8)),
                              offset: const Offset(0, 0.3),
                              child: _OrderCard(order: orders[i]),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final summary =
        order.lines.map((l) => '${l.qty}× ${l.item.name}').join(', ');
    final thumbs = order.lines.take(3).toList();

    return Pressable(
      key: Key('order_${order.number}'),
      onTap: () => Navigator.of(context)
          .push(FadeScaleRoute(page: ReceiptScreen(order: order))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Overlapping item thumbnails.
                SizedBox(
                  width: 48.0 + (thumbs.length - 1) * 30,
                  height: 48,
                  child: Stack(
                    children: [
                      for (var i = 0; i < thumbs.length; i++)
                        Positioned(
                          left: i * 30.0,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: thumbs[i].item.accent,
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                            child: ClipOval(
                              child: Center(
                                child: ItemArt(item: thumbs[i].item, size: 44),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(peso(order.total), style: serif(22)),
                    const SizedBox(height: 4),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EFD9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 12, color: Color(0xFF4F7A3A)),
                          SizedBox(width: 4),
                          Text(
                            'Completed',
                            style: TextStyle(
                              color: Color(0xFF4F7A3A),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Order #${order.number}  ·  SI ${order.invoiceLabel}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${friendlyDate(order.time)} · ${order.type.label} · ${order.payment.short}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.mocha, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'View receipt',
                  style: TextStyle(
                    color: AppColors.caramel,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 18, color: AppColors.caramel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
