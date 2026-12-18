import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// The cart of the whole app. Every change is saved to disk as JSON.
class CartProvider extends ChangeNotifier {
  CartProvider(this._prefs) {
    _load();
  }

  static const String storageKey = 'cart_items';

  final SharedPreferences _prefs;

  /// Product id -> cart item.
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  /// Number of pieces, shown on the badge.
  int get totalCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.values.fold(0, (sum, item) => sum + item.total);
  }

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  Product? findById(int productId) => _items[productId]?.product;

  void add(Product product) {
    final item = CartItem(
      product: product,
      quantity: quantityOf(product.id) + 1,
    );
    _items[product.id] = item;
    _saveAndNotify();
  }

  void removeOne(int productId) {
    final item = _items[productId];
    if (item == null) return;

    if (item.quantity == 1) {
      _items.remove(productId);
    } else {
      _items[productId] = item.copyWith(quantity: item.quantity - 1);
    }
    _saveAndNotify();
  }

  void removeAll(int productId) {
    _items.remove(productId);
    _saveAndNotify();
  }

  void clear() {
    _items.clear();
    _saveAndNotify();
  }

  void _saveAndNotify() {
    notifyListeners();
    final list = items.map((item) => item.toJson()).toList();
    _prefs.setString(storageKey, jsonEncode(list));
  }

  void _load() {
    final saved = _prefs.getString(storageKey);
    if (saved == null) return;

    try {
      for (final json in jsonDecode(saved) as List<dynamic>) {
        final item = CartItem.fromJson(json as Map<String, dynamic>);
        _items[item.product.id] = item;
      }
    } catch (error) {
      // Broken data must not crash the app, start with an empty cart.
      debugPrint('Cart was not restored: $error');
      _items.clear();
    }
  }
}
