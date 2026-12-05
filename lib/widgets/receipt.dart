import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'logo.dart';

/// Business details printed on the receipt (sample values for the project).
class StoreInfo {
  static const name = 'KAPE DE LORENZO';
  static const company = 'Kape De Lorenzo Food Corp.';
  static const address1 = '123 Brew Street, Brgy. Kapitolyo';
  static const address2 = 'Pasig City, Metro Manila 1603';
  static const tin = 'VAT REG TIN: 123-456-789-00000';
  static const min = 'MIN: 26011400123456';
  static const serial = 'SN: KDL-POS-0001';
  static const permit = 'PTU No.: FP112026-043-0123456-00000';
}

/// A paper receipt that "prints" downward when it first appears.
class Receipt extends StatefulWidget {
  const Receipt({super.key, required this.order, this.delay = Duration.zero});

  final Order order;
  final Duration delay;

  @override
  State<Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<Receipt> with SingleTickerProviderStateMixin {
  late final AnimationController _print = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) _print.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _print.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reveal = CurvedAnimation(parent: _print, curve: Curves.easeOutCubic);
    return Column(
      children: [
        // Printer slot the paper comes out of.
        Container(
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        AnimatedBuilder(
          animation: reveal,
          builder: (_, child) => ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: reveal.value,
              child: Transform.translate(
                offset: Offset(0, -6 * (1 - reveal.value)),
                child: child,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ClipPath(
              clipper: _TornEdgeClipper(),
              child: Container(
                color: const Color(0xFFFFFDF7),
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
                child: _ReceiptBody(order: widget.order),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.order});
  final Order order;

  static const _mono = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['Courier New', 'Courier'],
    fontSize: 11.5,
    height: 1.45,
    color: Color(0xFF2A2A2A),
  );

  String _two(int n) => n.toString().padLeft(2, '0');
  String _orBlank(String s) => s.trim().isEmpty ? '______________' : s;

  @override
  Widget build(BuildContext context) {
    final t = order.time;
    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final date = '${_two(t.month)}/${_two(t.day)}/${t.year}';
    final time = '${_two(hour12)}:${_two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
    final bold = _mono.copyWith(fontWeight: FontWeight.w700);

    Widget center(String s, {TextStyle? style}) =>
        Text(s, textAlign: TextAlign.center, style: style ?? _mono);
    Widget row(String left, String right, {TextStyle? style}) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: Text(left, style: style ?? _mono)),
            const SizedBox(width: 8),
            // Long values (like an address) wrap instead of overflowing.
            Flexible(
              flex: 2,
              child: Text(right,
                  textAlign: TextAlign.right, style: style ?? _mono),
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: LogoMark(size: 42, color: Color(0xFF2A2A2A))),
        const SizedBox(height: 4),
        center(StoreInfo.name,
            style: serif(20, color: const Color(0xFF2A2A2A))
                .copyWith(letterSpacing: 2)),
        const SizedBox(height: 4),
        center(StoreInfo.company),
        center(StoreInfo.address1),
        center(StoreInfo.address2),
        center(StoreInfo.tin),
        center(StoreInfo.min),
        center(StoreInfo.serial),
        const _Dashes(),
        center('SALES INVOICE', style: bold.copyWith(fontSize: 13, letterSpacing: 1.5)),
        const SizedBox(height: 4),
        row('SI No.: ${order.invoiceNo.toString().padLeft(8, '0')}',
            'Order #${order.number}'),
        row('Date: $date', time),
        row('Cashier: Mobile App', order.type.label.toUpperCase()),
        const _Dashes(),
        for (final line in order.lines) ...[
          row('${line.qty} x ${line.item.name}', money(line.total)),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Text(
              '${line.details}\n@ ${money(line.unitPrice)}',
              style: _mono.copyWith(color: const Color(0xFF777777), fontSize: 10.5),
            ),
          ),
        ],
        if (order.packaging > 0)
          row('Take-out packaging', money(order.packaging)),
        if (order.deliveryFee > 0)
          row('Delivery fee', money(order.deliveryFee)),
        const _Dashes(),
        row('Total Items: ${order.itemCount}', ''),
        row('Subtotal', money(order.total)),
        row('Less: SC/PWD Discount', '0.00'),
        const SizedBox(height: 4),
        row('TOTAL AMOUNT DUE', '₱${money(order.total)}',
            style: bold.copyWith(fontSize: 14)),
        const SizedBox(height: 4),
        row(order.payment.label.toUpperCase(), money(order.total)),
        if (order.payment == PaymentMethod.qr)
          row('Ref. No.', order.qrReference),
        row('CHANGE', '0.00'),
        const _Dashes(),
        row('VATable Sales', money(order.vatableSales)),
        row('VAT Amount (12%)', money(order.vat)),
        row('VAT-Exempt Sales', '0.00'),
        row('Zero-Rated Sales', '0.00'),
        const _Dashes(),
        row('Customer Name:', _orBlank(order.delivery?.name ?? '')),
        if (order.delivery != null) row('Mobile No.:', order.delivery!.phone),
        row('Address:', _orBlank(order.delivery?.address ?? '')),
        row('TIN:', _orBlank('')),
        const SizedBox(height: 14),
        _Barcode(seed: order.invoiceNo),
        const SizedBox(height: 4),
        center(order.invoiceNo.toString().padLeft(12, '0'),
            style: _mono.copyWith(letterSpacing: 3, fontSize: 10)),
        const SizedBox(height: 10),
        center('THIS SERVES AS YOUR SALES INVOICE', style: bold),
        center(StoreInfo.permit, style: _mono.copyWith(fontSize: 9.5)),
        const SizedBox(height: 8),
        center('Salamat po! Come again ☕', style: bold),
      ],
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (_, c) {
          final count = (c.maxWidth / 7).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => Container(width: 4, height: 1.2, color: const Color(0xFF9A9A9A)),
            ),
          );
        },
      ),
    );
  }
}

class _Barcode extends StatelessWidget {
  const _Barcode({required this.seed});
  final int seed;

  @override
  Widget build(BuildContext context) {
    final rnd = math.Random(seed);
    return SizedBox(
      height: 42,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 46; i++)
            Container(
              width: [1.0, 1.5, 2.5, 3.5][rnd.nextInt(4)],
              margin: EdgeInsets.only(right: [1.0, 1.5, 2.5][rnd.nextInt(3)]),
              color: const Color(0xFF2A2A2A),
            ),
        ],
      ),
    );
  }
}

/// Zig-zag torn paper edge at the bottom of the receipt.
class _TornEdgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tooth = 8.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth);
    final teeth = (size.width / tooth).ceil();
    for (var i = teeth; i >= 0; i--) {
      final x = i * tooth;
      path.lineTo(x, i.isEven ? size.height : size.height - tooth);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdgeClipper old) => false;
}
