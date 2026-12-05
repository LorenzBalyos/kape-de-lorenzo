import 'package:flutter/material.dart';

// ───────────────────────── Menu models ─────────────────────────

enum Category {
  hot('Hot Coffee', 'HOT COFFEE', Icons.local_cafe_rounded),
  iced('Iced Coffee', 'ICED COFFEE', Icons.ac_unit_rounded),
  nonCoffee('Non-Coffee', 'NON-COFFEE', Icons.emoji_food_beverage_rounded),
  pastries('Pastries', 'PASTRIES', Icons.bakery_dining_rounded),
  toast('Toast', 'TOAST', Icons.breakfast_dining_rounded),
  desserts('Desserts', 'DESSERTS', Icons.icecream_rounded);

  const Category(this.label, this.boardTitle, this.icon);
  final String label;
  final String boardTitle;
  final IconData icon;

  bool get isDrink => index <= Category.nonCoffee.index;
}

class MenuItem {
  const MenuItem({
    required this.name,
    required this.category,
    required this.price,
    required this.kcal,
    required this.description,
    required this.accent,
    required this.photo,
    this.cold,
    this.hasMilk = true,
  });

  final String name;
  final Category category;

  /// Price in pesos, VAT-inclusive (like real PH menus).
  final int price;
  final int kcal;
  final String description;
  final Color accent;

  /// Cut-out photo in assets/photos (background removed).
  final String photo;

  /// Served cold (shows ice options). Iced coffees are always cold.
  final bool? cold;
  final bool hasMilk;

  bool get isDrink => category.isDrink;
  bool get isCold => cold ?? category == Category.iced;
  bool get isCoffee =>
      category == Category.hot || category == Category.iced;
  String get heroTag => 'art-$name';
}

enum CupSize {
  small('S', 'Small', '12 oz', 0, 0.86),
  medium('M', 'Regular', '16 oz', 20, 1.0),
  large('L', 'Large', '22 oz', 35, 1.1);

  const CupSize(this.label, this.title, this.oz, this.extra, this.scale);
  final String label;
  final String title;
  final String oz;
  final int extra;
  final double scale;
}

// ───────────────────────── Drink customization ─────────────────────────

enum IceLevel {
  less('Less ice'),
  regular('Regular ice'),
  extra('Extra ice');

  const IceLevel(this.label);
  final String label;
}

enum Sugar {
  zero('0%'),
  quarter('25%'),
  half('50%'),
  threeQuarters('75%'),
  full('100%');

  const Sugar(this.label);
  final String label;
}

enum MilkType {
  whole('Whole', 0),
  oat('Oat', 35),
  almond('Almond', 35),
  soy('Soy', 25);

  const MilkType(this.label, this.price);
  final String label;
  final int price;
}

enum Syrup {
  none('None', 0),
  vanilla('Vanilla', 25),
  caramel('Caramel', 25),
  hazelnut('Hazelnut', 25),
  brownSugar('Brown Sugar', 25);

  const Syrup(this.label, this.price);
  final String label;
  final int price;
}

const int kShotPrice = 30;
const int kWhipPrice = 20;
const int kMaxShots = 3;

/// How the customer wants their drink made.
@immutable
class Customization {
  const Customization({
    this.ice = IceLevel.regular,
    this.sugar = Sugar.full,
    this.milk = MilkType.whole,
    this.syrup = Syrup.none,
    this.shots = 0,
    this.whip = false,
  });

  final IceLevel ice;
  final Sugar sugar;
  final MilkType milk;
  final Syrup syrup;
  final int shots;
  final bool whip;

  int get price =>
      milk.price + syrup.price + shots * kShotPrice + (whip ? kWhipPrice : 0);

  bool get isDefault => this == const Customization();

  /// Only the changes from the default, e.g. ["Less ice", "Sugar 50%"].
  List<String> get labels => [
        if (ice != IceLevel.regular) ice.label,
        if (sugar != Sugar.full) 'Sugar ${sugar.label}',
        if (milk != MilkType.whole) '${milk.label} milk',
        if (shots > 0) '+$shots espresso shot${shots > 1 ? 's' : ''}',
        if (syrup != Syrup.none) '${syrup.label} syrup',
        if (whip) 'Whipped cream',
      ];

  Customization copyWith({
    IceLevel? ice,
    Sugar? sugar,
    MilkType? milk,
    Syrup? syrup,
    int? shots,
    bool? whip,
  }) =>
      Customization(
        ice: ice ?? this.ice,
        sugar: sugar ?? this.sugar,
        milk: milk ?? this.milk,
        syrup: syrup ?? this.syrup,
        shots: shots ?? this.shots,
        whip: whip ?? this.whip,
      );

  Map<String, dynamic> toJson() => {
        'ice': ice.name,
        'sugar': sugar.name,
        'milk': milk.name,
        'syrup': syrup.name,
        'shots': shots,
        'whip': whip,
      };

  static Customization fromJson(Map<String, dynamic>? j) {
    if (j == null) return const Customization();
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    return Customization(
      ice: pick(IceLevel.values, j['ice'], IceLevel.regular),
      sugar: pick(Sugar.values, j['sugar'], Sugar.full),
      milk: pick(MilkType.values, j['milk'], MilkType.whole),
      syrup: pick(Syrup.values, j['syrup'], Syrup.none),
      shots: j['shots'] as int? ?? 0,
      whip: j['whip'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Customization &&
      other.ice == ice &&
      other.sugar == sugar &&
      other.milk == milk &&
      other.syrup == syrup &&
      other.shots == shots &&
      other.whip == whip;

  @override
  int get hashCode => Object.hash(ice, sugar, milk, syrup, shots, whip);
}

// ───────────────────────── The menu ─────────────────────────

const _p = 'assets/photos';

const List<MenuItem> menu = [
  // ── Hot coffee ──
  MenuItem(
    name: 'Caramel Macchiato',
    category: Category.hot,
    price: 165,
    kcal: 240,
    accent: Color(0xFFE8C9A0),
    photo: '$_p/caramel_macchiato.webp',
    description:
        'Velvety steamed milk marked with a bold espresso shot and finished with a buttery caramel drizzle.',
  ),
  MenuItem(
    name: 'Cappuccino',
    category: Category.hot,
    price: 140,
    kcal: 130,
    accent: Color(0xFFF0DC8A),
    photo: '$_p/cappuccino.webp',
    description:
        'Equal parts rich espresso and silky milk under a thick, cloud-like crown of foam.',
  ),
  MenuItem(
    name: 'Spanish Latte',
    category: Category.hot,
    price: 160,
    kcal: 210,
    accent: Color(0xFFEAD3B5),
    photo: '$_p/spanish_latte.webp',
    description:
        'Sweet condensed milk swirled with espresso and steamed milk. Creamy, cozy and a little indulgent.',
  ),
  MenuItem(
    name: 'Vanilla Latte',
    category: Category.hot,
    price: 150,
    kcal: 200,
    accent: Color(0xFFF1E1B8),
    photo: '$_p/vanilla_latte.webp',
    description:
        'Smooth espresso and steamed milk sweetened with real Madagascar vanilla bean syrup.',
  ),
  MenuItem(
    name: 'Caffè Mocha',
    category: Category.hot,
    price: 160,
    kcal: 290,
    accent: Color(0xFFD2B19B),
    photo: '$_p/caffe_mocha.webp',
    description:
        'Espresso, dark chocolate and steamed milk, poured with a delicate rosetta on top.',
  ),
  MenuItem(
    name: 'Flat White',
    category: Category.hot,
    price: 145,
    kcal: 110,
    accent: Color(0xFFE5D2BC),
    photo: '$_p/flat_white.webp',
    description:
        'A double ristretto with a thin layer of velvety micro-foam. Strong, smooth and balanced.',
  ),
  MenuItem(
    name: 'Americano',
    category: Category.hot,
    price: 110,
    kcal: 15,
    accent: Color(0xFFCDB49C),
    photo: '$_p/americano.webp',
    hasMilk: false,
    description:
        'Two shots of our house espresso lengthened with hot water. Clean, bold and beautifully simple.',
  ),

  // ── Iced coffee ──
  MenuItem(
    name: 'Iced Caffè Mocha',
    category: Category.iced,
    price: 175,
    kcal: 320,
    accent: Color(0xFFC9A58C),
    photo: '$_p/iced_mocha.webp',
    description:
        'Summertime treat! Espresso and bittersweet mocha sauce poured over ice and topped with cocoa crumble.',
  ),
  MenuItem(
    name: 'Iced Caramel Latte',
    category: Category.iced,
    price: 170,
    kcal: 250,
    accent: Color(0xFFE7C79A),
    photo: '$_p/iced_caramel_latte.webp',
    description:
        'Golden caramel syrup, chilled milk and espresso layered over ice. The perfect afternoon pick-me-up.',
  ),
  MenuItem(
    name: 'Iced Spanish Latte',
    category: Category.iced,
    price: 170,
    kcal: 230,
    accent: Color(0xFFE3CBAB),
    photo: '$_p/iced_spanish_latte.webp',
    description:
        'Our best-seller: condensed milk, cold milk and espresso over ice. Sweet, creamy, iconic.',
  ),
  MenuItem(
    name: 'Iced Vanilla Latte',
    category: Category.iced,
    price: 160,
    kcal: 210,
    accent: Color(0xFFF1E1B8),
    photo: '$_p/iced_vanilla_latte.webp',
    description:
        'Vanilla bean syrup and milk topped with a slow pour of espresso for that beautiful layered look.',
  ),
  MenuItem(
    name: 'Java Chip Frappé',
    category: Category.iced,
    price: 185,
    kcal: 440,
    accent: Color(0xFFD8C2AE),
    photo: '$_p/java_chip_frappe.webp',
    description:
        'Coffee, milk and chocolate chips blended with ice, swirled with mocha and crowned with whipped cream.',
  ),
  MenuItem(
    name: 'Caramel Frappé',
    category: Category.iced,
    price: 180,
    kcal: 380,
    accent: Color(0xFFEBCFA8),
    photo: '$_p/caramel_frappe.webp',
    description:
        'Buttery caramel blended with coffee, milk and ice, finished with whipped cream and caramel drizzle.',
  ),
  MenuItem(
    name: 'Cold Brew',
    category: Category.iced,
    price: 150,
    kcal: 10,
    accent: Color(0xFFBFA08A),
    photo: '$_p/cold_brew.webp',
    hasMilk: false,
    description:
        'Steeped slowly for 18 hours for a naturally sweet, ultra-smooth coffee with chocolatey notes.',
  ),

  // ── Non-coffee ──
  MenuItem(
    name: 'Brown Sugar Milk Tea',
    category: Category.nonCoffee,
    price: 140,
    kcal: 330,
    accent: Color(0xFFE2C29E),
    photo: '$_p/milk_tea.webp',
    cold: true,
    description:
        'Black tea and fresh milk with chewy tapioca pearls simmered in dark brown sugar syrup.',
  ),
  MenuItem(
    name: 'Matcha Latte',
    category: Category.nonCoffee,
    price: 160,
    kcal: 190,
    accent: Color(0xFFCFE0B4),
    photo: '$_p/matcha_latte.webp',
    description:
        'Ceremonial-grade Japanese matcha whisked with steamed milk for a calm, earthy and creamy cup.',
  ),
  MenuItem(
    name: 'Iced Matcha Latte',
    category: Category.nonCoffee,
    price: 170,
    kcal: 200,
    accent: Color(0xFFC5DDA6),
    photo: '$_p/iced_matcha_latte.webp',
    cold: true,
    description:
        'Vibrant matcha shaken with cold milk and poured over ice. Refreshing, grassy and lightly sweet.',
  ),
  MenuItem(
    name: 'Ube Latte',
    category: Category.nonCoffee,
    price: 165,
    kcal: 230,
    accent: Color(0xFFD6C6EA),
    photo: '$_p/ube_latte.webp',
    description:
        'Real purple yam steamed with milk and finished with latte art. A proudly Filipino favorite.',
  ),
  MenuItem(
    name: 'Chai Latte',
    category: Category.nonCoffee,
    price: 150,
    kcal: 180,
    accent: Color(0xFFE6CBA8),
    photo: '$_p/chai_latte.webp',
    description:
        'Black tea simmered with cinnamon, cardamom, ginger and clove, then topped with steamed milk.',
  ),
  MenuItem(
    name: 'Hot Chocolate',
    category: Category.nonCoffee,
    price: 140,
    kcal: 280,
    accent: Color(0xFFB9CCD3),
    photo: '$_p/hot_chocolate.webp',
    description:
        'Rich Belgian chocolate melted into steamed milk. Like a warm hug on a rainy day.',
  ),
  MenuItem(
    name: 'Strawberry Milk',
    category: Category.nonCoffee,
    price: 150,
    kcal: 210,
    accent: Color(0xFFF6D5DD),
    photo: '$_p/strawberry_milk.webp',
    cold: true,
    description:
        'Homemade strawberry compote blended with fresh cold milk. Sweet, pink and happy.',
  ),
  MenuItem(
    name: 'Mango Smoothie',
    category: Category.nonCoffee,
    price: 155,
    kcal: 240,
    accent: Color(0xFFF7D98A),
    photo: '$_p/mango_smoothie.webp',
    cold: true,
    hasMilk: false,
    description:
        'Sweet Philippine carabao mangoes blended with ice until silky smooth. Sunshine in a glass.',
  ),
  MenuItem(
    name: 'Cookies & Cream',
    category: Category.nonCoffee,
    price: 175,
    kcal: 460,
    accent: Color(0xFFDADADA),
    photo: '$_p/cookies_cream.webp',
    cold: true,
    description:
        'Vanilla milkshake blended with chocolate sandwich cookies, topped with whipped cream and fudge.',
  ),

  // ── Pastries ──
  MenuItem(
    name: 'Butter Croissant',
    category: Category.pastries,
    price: 85,
    kcal: 270,
    accent: Color(0xFFF0D2A0),
    photo: '$_p/croissant.webp',
    description:
        'Twenty-seven flaky, golden layers of pure butter pastry, baked fresh every morning.',
  ),
  MenuItem(
    name: 'Chocolate Glazed Donut',
    category: Category.pastries,
    price: 75,
    kcal: 300,
    accent: Color(0xFFD9BBA3),
    photo: '$_p/choco_donut.webp',
    description:
        'Pillowy yeast donut dipped in dark chocolate glaze and showered with rainbow sprinkles.',
  ),
  MenuItem(
    name: 'Strawberry Donut',
    category: Category.pastries,
    price: 75,
    kcal: 290,
    accent: Color(0xFFF6D5DD),
    photo: '$_p/strawberry_donut.webp',
    description:
        'Soft, fluffy and finished with a pink strawberry glaze and a pop of colorful sprinkles.',
  ),
  MenuItem(
    name: 'Cinnamon Roll',
    category: Category.pastries,
    price: 95,
    kcal: 380,
    accent: Color(0xFFE8C9A0),
    photo: '$_p/cinnamon_roll.webp',
    description:
        'Buttery swirls of brown sugar and cinnamon, finished with a thick cream-cheese icing.',
  ),
  MenuItem(
    name: 'Blueberry Muffin',
    category: Category.pastries,
    price: 90,
    kcal: 350,
    accent: Color(0xFFD5D2EA),
    photo: '$_p/blueberry_muffin.webp',
    description:
        'Moist, tender and bursting with juicy blueberries under a crisp sugared top.',
  ),
  MenuItem(
    name: 'Choco Chip Cookie',
    category: Category.pastries,
    price: 65,
    kcal: 220,
    accent: Color(0xFFE5C9A6),
    photo: '$_p/cookie.webp',
    description:
        'Crispy edges, chewy center and loaded with melty dark chocolate chunks.',
  ),
  MenuItem(
    name: 'Ensaymada',
    category: Category.pastries,
    price: 70,
    kcal: 310,
    accent: Color(0xFFF3E2C0),
    photo: '$_p/ensaymada.webp',
    description:
        'Soft, buttery Filipino brioche coiled and topped with butter, sugar and grated cheese.',
  ),

  // ── Toast ──
  MenuItem(
    name: 'Cheese Toast',
    category: Category.toast,
    price: 120,
    kcal: 340,
    accent: Color(0xFFF3D98F),
    photo: '$_p/cheese_toast.webp',
    description:
        'Thick-cut brioche toasted with garlic butter and a bubbly blanket of melted cheese.',
  ),
  MenuItem(
    name: 'Butter & Jam Toast',
    category: Category.toast,
    price: 95,
    kcal: 260,
    accent: Color(0xFFF6CFD2),
    photo: '$_p/jam_toast.webp',
    description:
        'Golden toast spread with salted butter and our homemade mixed-berry jam.',
  ),
  MenuItem(
    name: 'Avocado Toast',
    category: Category.toast,
    price: 165,
    kcal: 320,
    accent: Color(0xFFD5E3B5),
    photo: '$_p/avocado_toast.webp',
    description:
        'Smashed avocado on toasted sourdough with lemon, chili flakes and a pinch of sea salt.',
  ),
  MenuItem(
    name: 'Ham & Cheese Toastie',
    category: Category.toast,
    price: 150,
    kcal: 420,
    accent: Color(0xFFF0D3B3),
    photo: '$_p/ham_cheese_toast.webp',
    description:
        'Smoked ham and melted cheddar pressed between buttery slices until crisp and golden.',
  ),
  MenuItem(
    name: 'French Toast',
    category: Category.toast,
    price: 145,
    kcal: 390,
    accent: Color(0xFFEFD0A6),
    photo: '$_p/french_toast.webp',
    description:
        'Brioche soaked in vanilla custard, pan-fried and dusted with powdered sugar and berries.',
  ),

  // ── Desserts ──
  MenuItem(
    name: 'Chocolate Cake',
    category: Category.desserts,
    price: 145,
    kcal: 450,
    accent: Color(0xFFD2B4A2),
    photo: '$_p/chocolate_cake.webp',
    description:
        'Three layers of moist dark chocolate sponge with silky chocolate ganache frosting.',
  ),
  MenuItem(
    name: 'Cheesecake',
    category: Category.desserts,
    price: 160,
    kcal: 410,
    accent: Color(0xFFF2E3C6),
    photo: '$_p/cheesecake.webp',
    description:
        'Creamy New York-style cheesecake on a buttery graham crust, topped with fruit.',
  ),
  MenuItem(
    name: 'Affogato',
    category: Category.desserts,
    price: 135,
    kcal: 210,
    accent: Color(0xFFE6D3BD),
    photo: '$_p/affogato.webp',
    description:
        'A scoop of vanilla gelato "drowned" in a hot shot of our house espresso.',
  ),
  MenuItem(
    name: 'Ube Cupcake',
    category: Category.desserts,
    price: 80,
    kcal: 300,
    accent: Color(0xFFF5D4DE),
    photo: '$_p/cupcake.webp',
    description:
        'Moist chocolate cupcake swirled high with sweet, creamy ube buttercream.',
  ),
  MenuItem(
    name: 'Macarons',
    category: Category.desserts,
    price: 120,
    kcal: 240,
    accent: Color(0xFFE7D7F0),
    photo: '$_p/macarons.webp',
    description:
        'A box of crisp, chewy French almond cookies in assorted flavors with ganache filling.',
  ),
  MenuItem(
    name: 'Mochi',
    category: Category.desserts,
    price: 110,
    kcal: 190,
    accent: Color(0xFFF0E3E8),
    photo: '$_p/mochi.webp',
    description:
        'Soft, chewy Japanese rice cakes filled with sweet red bean and ice cream.',
  ),
];

/// A Barista's Favorite shown on the Home carousel, with a note from the bar.
class BaristaPick {
  const BaristaPick(this.name, this.note);
  final String name;
  final String note;

  MenuItem get item => menu.firstWhere((m) => m.name == name);
}

/// Barista's Favorites shown on the Home carousel.
const List<BaristaPick> baristaPicks = [
  BaristaPick('Caramel Macchiato', 'Our most-ordered cup, three years running.'),
  BaristaPick('Iced Spanish Latte', 'Sweet, creamy and dangerously easy to finish.'),
  BaristaPick('Ube Latte', 'A proudly Filipino favorite we love to make.'),
  BaristaPick('Java Chip Frappé', 'Dessert and coffee in one tall glass.'),
  BaristaPick('Brown Sugar Milk Tea', 'Pearls simmered fresh every two hours.'),
  BaristaPick('Matcha Latte', 'Calm, earthy and just lightly sweet.'),
  BaristaPick('Cinnamon Roll', 'Pair it with an Americano. Trust us.'),
  BaristaPick('Cheesecake', 'Creamy, rich and perfect with any coffee.'),
];

// ───────────────────────── Cart ─────────────────────────

class CartLine {
  CartLine({
    required this.item,
    this.size,
    this.custom = const Customization(),
    this.qty = 1,
  });

  final MenuItem item;
  final CupSize? size;
  final Customization custom;
  int qty;

  int get unitPrice => item.price + (size?.extra ?? 0) + custom.price;
  int get total => unitPrice * qty;

  /// e.g. "Large · 22 oz · Less ice · Oat milk"
  String get details {
    final parts = <String>[
      if (size != null) '${size!.title} · ${size!.oz}',
      ...custom.labels,
    ];
    if (parts.isEmpty) {
      return item.category == Category.pastries ? 'Freshly baked' : 'Freshly made';
    }
    return parts.join(' · ');
  }

  CartLine copy() => CartLine(item: item, size: size, custom: custom, qty: qty);

  Map<String, dynamic> toJson() => {
        'item': item.name,
        'size': size?.name,
        'custom': custom.toJson(),
        'qty': qty,
      };

  /// Returns null if the item no longer exists on the menu.
  static CartLine? fromJson(Map<String, dynamic> json) {
    final item = menu.where((m) => m.name == json['item']).firstOrNull;
    if (item == null) return null;
    return CartLine(
      item: item,
      size: CupSize.values.where((s) => s.name == json['size']).firstOrNull,
      custom: Customization.fromJson(
          (json['custom'] as Map?)?.cast<String, dynamic>()),
      qty: json['qty'] as int? ?? 1,
    );
  }
}

class CartModel extends ChangeNotifier {
  final List<CartLine> lines = [];

  int get count => lines.fold(0, (sum, l) => sum + l.qty);
  int get subtotal => lines.fold(0, (sum, l) => sum + l.total);
  int get drinkCount =>
      lines.where((l) => l.item.isDrink).fold(0, (sum, l) => sum + l.qty);

  void add(MenuItem item, CupSize? size, int qty,
      {Customization custom = const Customization()}) {
    final existing = lines
        .where((l) => l.item == item && l.size == size && l.custom == custom)
        .firstOrNull;
    if (existing != null) {
      existing.qty += qty;
    } else {
      lines.add(CartLine(item: item, size: size, custom: custom, qty: qty));
    }
    notifyListeners();
  }

  void changeQty(CartLine line, int delta) {
    line.qty += delta;
    notifyListeners();
  }

  void remove(CartLine line) {
    lines.remove(line);
    notifyListeners();
  }

  void clear() {
    lines.clear();
    notifyListeners();
  }
}

/// Shared cart for the whole app.
final cart = CartModel();

// ───────────────────────── Orders & receipt ─────────────────────────

enum OrderType {
  dineIn('Dine in', Icons.chair_alt_rounded),
  takeOut('Take out', Icons.takeout_dining_rounded),
  delivery('Delivery', Icons.delivery_dining_rounded);

  const OrderType(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PaymentMethod {
  counter('Over the counter', 'Counter', Icons.storefront_rounded),
  cod('Cash on delivery', 'Cash', Icons.payments_outlined),
  qr('QR Ph', 'QR', Icons.qr_code_2_rounded);

  const PaymentMethod(this.label, this.short, this.icon);
  final String label;
  final String short;
  final IconData icon;

  /// Which payment methods make sense for each order type.
  static List<PaymentMethod> forType(OrderType type) => type == OrderType.delivery
      ? const [PaymentMethod.cod, PaymentMethod.qr]
      : const [PaymentMethod.counter, PaymentMethod.qr];
}

/// Customer details for delivery orders.
class DeliveryInfo {
  const DeliveryInfo({
    this.name = '',
    this.phone = '',
    this.address = '',
    this.notes = '',
  });

  final String name;
  final String phone;
  final String address;
  final String notes;

  bool get isComplete =>
      name.trim().isNotEmpty &&
      phone.replaceAll(RegExp(r'\D'), '').length >= 10 &&
      address.trim().isNotEmpty;

  Map<String, dynamic> toJson() =>
      {'name': name, 'phone': phone, 'address': address, 'notes': notes};

  static DeliveryInfo fromJson(Map<String, dynamic>? j) => DeliveryInfo(
        name: j?['name'] as String? ?? '',
        phone: j?['phone'] as String? ?? '',
        address: j?['address'] as String? ?? '',
        notes: j?['notes'] as String? ?? '',
      );
}

/// Philippine VAT rate.
const double kVatRate = 0.12;

/// Fee per drink for take-out cups, lids and carriers.
const int kPackagingFee = 5;

/// Flat delivery fee.
const int kDeliveryFee = 49;

class Order {
  Order({
    required this.number,
    required this.invoiceNo,
    required this.lines,
    required this.type,
    required this.payment,
    required this.time,
    this.delivery,
  });

  final int number;
  final int invoiceNo;
  final List<CartLine> lines;
  final OrderType type;
  final PaymentMethod payment;
  final DateTime time;
  final DeliveryInfo? delivery;

  String get invoiceLabel => invoiceNo.toString().padLeft(8, '0');

  /// QR payments get a reference number, like GCash/Maya receipts.
  String get qrReference => 'QRPH${(invoiceNo * 7919 % 100000000).toString().padLeft(8, '0')}';

  int get itemCount => lines.fold(0, (s, l) => s + l.qty);
  int get subtotal => lines.fold(0, (s, l) => s + l.total);
  int get packaging => type == OrderType.dineIn
      ? 0
      : lines.where((l) => l.item.isDrink).fold(0, (s, l) => s + l.qty) *
          kPackagingFee;
  int get deliveryFee => type == OrderType.delivery ? kDeliveryFee : 0;

  /// Amount due. Menu prices already include 12% VAT, as in real PH stores.
  int get total => subtotal + packaging + deliveryFee;

  /// VAT breakdown, printed on the receipt as required by the BIR.
  double get vatableSales => total / (1 + kVatRate);
  double get vat => total - vatableSales;

  Map<String, dynamic> toJson() => {
        'number': number,
        'invoiceNo': invoiceNo,
        'lines': lines.map((l) => l.toJson()).toList(),
        'type': type.name,
        'payment': payment.name,
        'time': time.toIso8601String(),
        if (delivery != null) 'delivery': delivery!.toJson(),
      };

  static Order fromJson(Map<String, dynamic> json) => Order(
        number: json['number'] as int,
        invoiceNo: json['invoiceNo'] as int,
        lines: [
          for (final l in json['lines'] as List)
            ?CartLine.fromJson(Map<String, dynamic>.from(l as Map)),
        ],
        type: OrderType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => OrderType.dineIn,
        ),
        payment: PaymentMethod.values.firstWhere(
          (p) => p.name == json['payment'],
          orElse: () => PaymentMethod.counter,
        ),
        time: DateTime.parse(json['time'] as String),
        delivery: json['delivery'] == null
            ? null
            : DeliveryInfo.fromJson(
                Map<String, dynamic>.from(json['delivery'] as Map)),
      );
}
