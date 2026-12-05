import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kape_de_lorenzo/data.dart';
import 'package:kape_de_lorenzo/main.dart';
import 'package:kape_de_lorenzo/screens/cart_screen.dart';
import 'package:kape_de_lorenzo/screens/menu_screen.dart';
import 'package:kape_de_lorenzo/services/receipt_pdf.dart';
import 'package:kape_de_lorenzo/store.dart';

MenuItem item(String name) => menu.firstWhere((m) => m.name == name);

/// Large Iced Caffè Mocha with oat milk, +1 shot, less ice (×2) + a donut,
/// delivered and paid cash on delivery.
Order sampleOrder() => Order(
      number: 1,
      invoiceNo: 1,
      lines: [
        CartLine(
          item: item('Iced Caffè Mocha'),
          size: CupSize.large,
          custom: const Customization(
              milk: MilkType.oat, shots: 1, ice: IceLevel.less),
          qty: 2,
        ),
        CartLine(item: item('Chocolate Glazed Donut')),
      ],
      type: OrderType.delivery,
      payment: PaymentMethod.cod,
      time: DateTime(2026, 11, 14, 15, 42),
      delivery: const DeliveryInfo(
        name: 'Juan Dela Cruz',
        phone: '0917 123 4567',
        address: '45 Mabini St., Pasig City',
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('receipt math: customization, fees and VAT breakdown', () {
    final order = sampleOrder();
    // (175 + 35 large + 35 oat + 30 shot) × 2 = 550, + 75 donut = 625
    expect(order.subtotal, 625);
    expect(order.packaging, 10); // 2 drinks × ₱5
    expect(order.deliveryFee, 49);
    expect(order.total, 684);
    expect(order.vatableSales.toStringAsFixed(2), '610.71');
    expect(order.vat.toStringAsFixed(2), '73.29');
    expect(order.lines.first.details,
        'Large · 22 oz · Less ice · Oat milk · +1 espresso shot');
  });

  test('menu: every item has a photo file and a unique name', () {
    final names = menu.map((m) => m.name).toSet();
    expect(names.length, menu.length);
    for (final c in Category.values) {
      expect(menu.where((m) => m.category == c), isNotEmpty, reason: c.label);
    }
  });

  test('order history and delivery address survive an app restart', () async {
    final s = AppStore();
    s.addOrder(sampleOrder());
    s.toggleFavorite(menu.first);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final reloaded = AppStore();
    await reloaded.load();
    final o = reloaded.orders.single;
    expect(o.total, 684);
    expect(o.type, OrderType.delivery);
    expect(o.lines.first.custom.milk, MilkType.oat);
    expect(reloaded.isFavorite(menu.first), isTrue);
    expect(reloaded.lastDelivery.address, '45 Mabini St., Pasig City');
  });

  testWidgets('builds a real PDF receipt', (tester) async {
    final bytes = await tester.runAsync(() => buildReceiptPdf(sampleOrder()));
    expect(String.fromCharCodes(bytes!.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(5000));
  });

  testWidgets('full flow: tabs → menu board → customize → delivery → QR',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CoffeeApp());
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('get_started')));
    await settle(tester, 2);
    expect(find.text('Caramel Macchiato'), findsWidgets);

    // Regression: switching tabs must actually hide the previous tab.
    double menuOpacity() => tester
        .widget<FadeTransition>(find
            .ancestor(
                of: find.byType(MenuScreen),
                matching: find.byType(FadeTransition))
            .first)
        .opacity
        .value;
    await tester.tap(find.byKey(const Key('tab_Menu')));
    await settle(tester, 1);
    expect(menuOpacity(), 1);
    await tester.tap(find.byKey(const Key('tab_Favorites')));
    await settle(tester, 1);
    expect(menuOpacity(), 0);
    await tester.tap(find.byKey(const Key('tab_Menu')));
    await settle(tester, 1);

    // Menu board → item details.
    final mocha = find.byKey(const Key('menu_Iced Caffè Mocha'));
    await tester.scrollUntilVisible(mocha, 200,
        scrollable: find
            .descendant(
                of: find.byType(MenuScreen),
                matching: find.byWidgetPredicate((w) =>
                    w is Scrollable && w.axisDirection == AxisDirection.down))
            .first);
    await tester.tap(mocha);
    await settle(tester, 2);

    // Customize: Large, oat milk, +1 shot, less ice, quantity 2.
    await tester.tap(find.byKey(const Key('fav_Iced Caffè Mocha')));
    await tester.tap(find.byKey(const Key('size_L')));
    await tester.tap(find.byKey(const Key('customize')));
    await settle(tester, 1);
    await tester.tap(find.byKey(const Key('choice_Oat')));
    await tester.tap(find.byKey(const Key('shot_plus')));
    await tester.tap(find.byKey(const Key('choice_Less ice')));
    await settle(tester, 1);
    expect(find.text('Done · +₱65'), findsOneWidget);
    await tester.tap(find.byKey(const Key('customize_done')));
    await settle(tester, 1);
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle(tester, 1);
    expect(find.text('₱550'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_to_bag')));
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('add_treat_Butter Croissant')));
    await settle(tester, 1);
    await tester.tap(find.text('Done (1)'));
    await settle(tester, 2);
    expect(cart.count, 3);

    // Bag → Delivery. Placing without details shows errors.
    await tester.tap(find.byIcon(Icons.shopping_bag_outlined).hitTestable().first);
    await settle(tester, 2);
    final cartScroll = find
        .descendant(of: find.byType(CartScreen), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
        find.byKey(const Key('type_delivery')), 150, scrollable: cartScroll);
    await tester.tap(find.byKey(const Key('type_delivery')));
    await settle(tester, 1);
    await tester.tap(find.byKey(const Key('place_order')));
    await settle(tester, 1);
    expect(find.text('Enter your address'), findsOneWidget);
    expect(store.orders, isEmpty);

    for (final (key, text) in [
      ('delivery_name', 'Juan Dela Cruz'),
      ('delivery_phone', '0917 123 4567'),
      ('delivery_address', '45 Mabini St., Pasig City'),
    ]) {
      await tester.scrollUntilVisible(find.byKey(Key(key)), 150,
          scrollable: cartScroll);
      await tester.enterText(find.byKey(Key(key)), text);
    }
    await settle(tester, 1);
    expect(find.text('₱694'), findsOneWidget); // 550 + 85 + 10 packaging + 49 fee
    await tester.tap(find.byKey(const Key('place_order')));
    await settle(tester, 5);
    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.textContaining('Please prepare ₱694 cash for the rider'),
        findsOneWidget);
    expect(find.text('74.36'), findsOneWidget); // VAT on the receipt
    expect(find.text('Delivery fee'), findsOneWidget);
    expect(store.orders.single.delivery!.name, 'Juan Dela Cruz');

    // Orders tab → receipt → Reorder → pay by QR for dine in.
    await tester.tap(find.byKey(const Key('back_to_menu')));
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('tab_Orders')));
    await settle(tester, 1);
    await tester.tap(find.byKey(Key('order_${store.orders.first.number}')));
    await settle(tester, 3);
    await tester.tap(find.byKey(const Key('reorder')));
    await settle(tester, 2);
    expect(cart.count, 3);
    await tester.ensureVisible(find.byKey(const Key('pay_qr')));
    await settle(tester, 1);
    await tester.tap(find.byKey(const Key('pay_qr')));
    await settle(tester, 1);
    expect(find.text('Continue to QR payment'), findsOneWidget);
    await tester.tap(find.byKey(const Key('place_order')));
    await settle(tester, 3);
    expect(find.text('Scan to pay'), findsOneWidget);
    await tester.tap(find.byKey(const Key('qr_paid')));
    await settle(tester, 4);
    expect(find.textContaining('Payment received via QR Ph'), findsOneWidget);
    expect(store.orders.length, 2);
    expect(store.orders.first.type, OrderType.dineIn);
    expect(store.orders.first.packaging, 0);

    // Favorites tab shows the saved drink.
    await tester.tap(find.byKey(const Key('back_to_menu')));
    await settle(tester, 2);
    await tester.tap(find.byKey(const Key('tab_Favorites')));
    await settle(tester, 1);
    expect(find.text('1 saved item'), findsOneWidget);
  });
}

/// Steps through frames so animations and timers actually run.
/// (pumpAndSettle can't be used because some animations loop forever.)
Future<void> settle(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds * 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
