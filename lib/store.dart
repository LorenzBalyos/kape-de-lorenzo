import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// Everything the app remembers between launches: order history,
/// favorites and the last delivery address.
class AppStore extends ChangeNotifier {
  static const _ordersKey = 'orders';
  static const _favoritesKey = 'favorites';
  static const _deliveryKey = 'delivery';

  final List<Order> orders = []; // newest first
  final Set<String> _favorites = {};
  DeliveryInfo lastDelivery = const DeliveryInfo();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawOrders = prefs.getString(_ordersKey);
      if (rawOrders != null) {
        orders
          ..clear()
          ..addAll([
            for (final o in jsonDecode(rawOrders) as List)
              Order.fromJson(Map<String, dynamic>.from(o as Map)),
          ]);
      }
      _favorites
        ..clear()
        ..addAll(prefs.getStringList(_favoritesKey) ?? const []);
      final rawDelivery = prefs.getString(_deliveryKey);
      if (rawDelivery != null) {
        lastDelivery = DeliveryInfo.fromJson(
            Map<String, dynamic>.from(jsonDecode(rawDelivery) as Map));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load saved data: $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _ordersKey, jsonEncode(orders.map((o) => o.toJson()).toList()));
      await prefs.setStringList(_favoritesKey, _favorites.toList());
      await prefs.setString(_deliveryKey, jsonEncode(lastDelivery.toJson()));
    } catch (e) {
      debugPrint('Could not save data: $e');
    }
  }

  // ── Orders ──

  void addOrder(Order order) {
    orders.insert(0, order);
    if (order.delivery != null) lastDelivery = order.delivery!;
    notifyListeners();
    _save();
  }

  int get totalSpent => orders.fold(0, (s, o) => s + o.total);

  // ── Favorites ──

  bool isFavorite(MenuItem item) => _favorites.contains(item.name);

  List<MenuItem> get favorites =>
      menu.where((m) => _favorites.contains(m.name)).toList();

  void toggleFavorite(MenuItem item) {
    if (!_favorites.remove(item.name)) _favorites.add(item.name);
    notifyListeners();
    _save();
  }
}

/// Shared store for the whole app.
final store = AppStore();
