import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/item_art.dart';
import 'checkout.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _listKey = GlobalKey<SliverAnimatedListState>();
  final _formKey = GlobalKey();

  OrderType _type = OrderType.dineIn;
  PaymentMethod _payment = PaymentMethod.counter;
  bool _placing = false;
  bool _showErrors = false;

  late final _name = TextEditingController(text: store.lastDelivery.name);
  late final _phone = TextEditingController(text: store.lastDelivery.phone);
  late final _address = TextEditingController(text: store.lastDelivery.address);
  late final _notes = TextEditingController(text: store.lastDelivery.notes);

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  DeliveryInfo get _delivery => DeliveryInfo(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
        notes: _notes.text.trim(),
      );

  int get _packaging =>
      _type == OrderType.dineIn ? 0 : cart.drinkCount * kPackagingFee;
  int get _deliveryFee => _type == OrderType.delivery ? kDeliveryFee : 0;
  int get _total => cart.subtotal + _packaging + _deliveryFee;
  double get _vat => _total - _total / (1 + kVatRate);

  void _setType(OrderType t) {
    HapticFeedback.selectionClick();
    setState(() {
      _type = t;
      // Keep the payment choice valid for the new order type.
      final allowed = PaymentMethod.forType(t);
      if (!allowed.contains(_payment)) _payment = allowed.first;
    });
  }

  void _remove(CartLine line) {
    final index = cart.lines.indexOf(line);
    if (index < 0) return;
    HapticFeedback.lightImpact();
    _listKey.currentState?.removeItem(
      index,
      (context, animation) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
        return SizeTransition(
          sizeFactor: curved,
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(begin: const Offset(-0.5, 0), end: Offset.zero)
                  .animate(curved),
              child: _tile(line, interactive: false),
            ),
          ),
        );
      },
      duration: const Duration(milliseconds: 450),
    );
    cart.remove(line);
  }

  void _decrease(CartLine line) {
    if (line.qty > 1) {
      cart.changeQty(line, -1);
    } else {
      _remove(line);
    }
  }

  Future<void> _placeOrder() async {
    if (_placing) return;
    if (_type == OrderType.delivery && !_delivery.isComplete) {
      HapticFeedback.heavyImpact();
      setState(() => _showErrors = true);
      // Glide to the form so the red hints under the empty fields are seen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _formKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            alignment: 0.1,
          );
        }
      });
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _placing = true);
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    final rnd = math.Random();
    final order = Order(
      number: 100 + rnd.nextInt(900),
      invoiceNo: 10000 + rnd.nextInt(90000),
      lines: cart.lines.map((l) => l.copy()).toList(),
      type: _type,
      payment: _payment,
      time: DateTime.now(),
      delivery: _type == OrderType.delivery ? _delivery : null,
    );

    if (_payment == PaymentMethod.qr) {
      setState(() => _placing = false);
      Navigator.of(context).push(SlideUpRoute(page: QrPaymentScreen(order: order)));
    } else {
      finishOrder(context, order);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, _) {
            final empty = cart.lines.isEmpty;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.keyboard_arrow_down_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Center(child: Text('My Bag', style: serif(26))),
                      ),
                      const SizedBox(width: 46),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: empty ? _emptyState() : _content(),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, a) => SizeTransition(
                    sizeFactor: a,
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: empty
                      ? const SizedBox(width: double.infinity)
                      : FadeSlideIn(
                          delay: const Duration(milliseconds: 250),
                          offset: const Offset(0, 0.4),
                          child: _summary(),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _content() {
    return CustomScrollView(
      key: const ValueKey('content'),
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          sliver: SliverAnimatedList(
            key: _listKey,
            initialItemCount: cart.lines.length,
            itemBuilder: (context, i, animation) => i >= cart.lines.length
                // The bag was just emptied by checkout while closing.
                ? const SizedBox.shrink()
                : FadeSlideIn(
                    delay: Duration(milliseconds: 80 + i * 70),
                    offset: const Offset(0, 0.4),
                    child: _tile(cart.lines[i]),
                  ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          sliver: SliverToBoxAdapter(
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              offset: const Offset(0, 0.15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title('How would you like it?'),
                  Row(
                    children: [
                      for (final t in OrderType.values) ...[
                        if (t != OrderType.values.first) const SizedBox(width: 10),
                        Expanded(child: _typeCard(t)),
                      ],
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _type == OrderType.delivery
                        ? _deliveryForm()
                        : const SizedBox(width: double.infinity),
                  ),
                  const SizedBox(height: 22),
                  _title('Payment'),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Column(
                      key: ValueKey(_type == OrderType.delivery),
                      children: [
                        for (final p in PaymentMethod.forType(_type))
                          _paymentCard(p),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 6),
        child: Text(text, style: serif(20)),
      );

  Widget _typeCard(OrderType t) {
    final selected = t == _type;
    return Pressable(
      key: Key('type_${t.name}'),
      onTap: () => _setType(t),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.espresso
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.espresso.withValues(alpha: selected ? 0.25 : 0),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            AnimatedScale(
              scale: selected ? 1.15 : 1,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              child: Icon(t.icon,
                  color: selected ? AppColors.caramel : AppColors.mocha,
                  size: 26),
            ),
            const SizedBox(height: 6),
            SmoothTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: selected ? AppColors.cream : AppColors.espresso,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              child: Text(t.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentCard(PaymentMethod p) {
    final selected = p == _payment;
    final subtitle = switch (p) {
      PaymentMethod.counter => _type == OrderType.dineIn
          ? 'Pay at the cashier, then find a seat'
          : 'Pay at the cashier when you pick up',
      PaymentMethod.cod => 'Pay the rider in cash when it arrives',
      PaymentMethod.qr => 'Scan with GCash, Maya or your bank app',
    };
    return Pressable(
      key: Key('pay_${p.name}'),
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _payment = p);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.caramel : Colors.transparent,
            width: 1.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.latte.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(p.icon, color: AppColors.espresso),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                  Text(subtitle,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.caramel : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.caramel : AppColors.sand,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _deliveryForm() {
    final d = _delivery;
    String? error(bool ok, String message) =>
        _showErrors && !ok ? message : null;
    return Padding(
      key: _formKey,
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _field(_name, 'Full name', Icons.person_outline_rounded,
                key: 'delivery_name',
                error: error(d.name.isNotEmpty, 'Enter your name')),
            _field(_phone, 'Mobile number (09XX XXX XXXX)',
                Icons.phone_outlined,
                key: 'delivery_phone',
                keyboard: TextInputType.phone,
                error: error(
                    d.phone.replaceAll(RegExp(r'\D'), '').length >= 10,
                    'Enter a valid mobile number')),
            _field(_address, 'House no., street, barangay, city',
                Icons.location_on_outlined,
                key: 'delivery_address',
                lines: 2,
                error: error(d.address.isNotEmpty, 'Enter your address')),
            _field(_notes, 'Notes for the rider (optional)',
                Icons.sticky_note_2_outlined),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 16, color: AppColors.caramel),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Arrives in about 30–45 min · ${peso(kDeliveryFee)} fee',
                      style:
                          const TextStyle(color: AppColors.mocha, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    String? key,
    String? error,
    int lines = 1,
    TextInputType keyboard = TextInputType.text,
  }) {
    final underline = UnderlineInputBorder(
      borderSide: BorderSide(color: AppColors.sand.withValues(alpha: 0.6)),
    );
    return TextField(
      key: key == null ? null : Key(key),
      controller: controller,
      keyboardType: lines > 1 ? TextInputType.multiline : keyboard,
      minLines: 1,
      maxLines: lines,
      textCapitalization: keyboard == TextInputType.text
          ? TextCapitalization.words
          : TextCapitalization.none,
      onChanged: (_) {
        if (_showErrors) setState(() {});
      },
      cursorColor: AppColors.caramel,
      style: const TextStyle(
          color: AppColors.espresso, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: AppColors.muted, fontWeight: FontWeight.w400),
        prefixIcon: Icon(icon, color: AppColors.mocha, size: 20),
        errorText: error,
        border: underline,
        enabledBorder: underline,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.caramel, width: 1.6),
        ),
      ),
    );
  }

  Widget _tile(CartLine line, {bool interactive = true}) {
    final item = line.item;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(child: ItemArt(item: item, size: 62)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  line.details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                AnimatedPrice(
                  value: line.total,
                  style: const TextStyle(
                    color: AppColors.caramel,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          _miniButton(
            line.qty > 1 ? Icons.remove_rounded : Icons.delete_outline_rounded,
            interactive ? () => _decrease(line) : null,
          ),
          SizedBox(
            width: 26,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Text(
                  '${line.qty}',
                  key: ValueKey(line.qty),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.espresso,
                  ),
                ),
              ),
            ),
          ),
          _miniButton(
            Icons.add_rounded,
            interactive ? () => cart.changeQty(line, 1) : null,
          ),
        ],
      ),
    );
  }

  Widget _miniButton(IconData icon, VoidCallback? onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.latte.withValues(alpha: 0.8),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Icon(icon,
              key: ValueKey(icon), size: 17, color: AppColors.espresso),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      key: const ValueKey('empty'),
      child: FadeSlideIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(opacity: 0.9, child: ItemArt(item: menu.first, size: 170)),
            const SizedBox(height: 18),
            Text('Your bag is empty', style: serif(26)),
            const SizedBox(height: 8),
            const Text(
              'Pick something delicious from the menu.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: 200,
              child: PrimaryButton(
                onTap: () => Navigator.of(context).pop(),
                height: 52,
                child: const Text(
                  'Browse menu',
                  style: TextStyle(
                    color: AppColors.cream,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary() {
    const labelStyle = TextStyle(color: Color(0xFFBFAE9F), fontSize: 13.5);
    const valueStyle = TextStyle(
      color: AppColors.cream,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
    );

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: labelStyle, overflow: TextOverflow.ellipsis),
              ),
              value,
            ],
          ),
        );

    final buttonLabel = _payment == PaymentMethod.qr
        ? 'Continue to QR payment'
        : 'Place order';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.espresso,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          row('Subtotal',
              AnimatedPrice(value: cart.subtotal, style: valueStyle)),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: Column(
              children: [
                if (_packaging > 0)
                  row('Take-out packaging',
                      AnimatedPrice(value: _packaging, style: valueStyle)),
                if (_deliveryFee > 0)
                  row('Delivery fee',
                      AnimatedPrice(value: _deliveryFee, style: valueStyle)),
              ],
            ),
          ),
          row('VAT (12%) included',
              Text('₱${money(_vat)}', style: valueStyle)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(
              height: 1,
              color: AppColors.cream.withValues(alpha: 0.12),
            ),
          ),
          Row(
            children: [
              Text('Total', style: serif(22, color: AppColors.cream)),
              const Spacer(),
              AnimatedPrice(
                value: _total,
                style: serif(26, color: AppColors.caramel),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            key: const Key('place_order'),
            onTap: _placeOrder,
            color: AppColors.cream,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _placing
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: AppColors.espresso,
                      ),
                    )
                  : Text(
                      buttonLabel,
                      key: ValueKey(buttonLabel),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.espresso,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
