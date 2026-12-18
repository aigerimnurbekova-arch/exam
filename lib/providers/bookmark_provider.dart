import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

/// Saved products. The full product is stored, so the list opens offline.
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._prefs) {
    _load();
  }

  static const String storageKey = 'bookmarks';

  final SharedPreferences _prefs;
  final Map<int, Product> _products = {};

  List<Product> get products => _products.values.toList();

  bool isBookmarked(int productId) => _products.containsKey(productId);

  Product? findById(int productId) => _products[productId];

  void toggle(Product product) {
    if (isBookmarked(product.id)) {
      _products.remove(product.id);
    } else {
      _products[product.id] = product;
    }
    notifyListeners();

    final list = products.map((product) => product.toJson()).toList();
    _prefs.setString(storageKey, jsonEncode(list));
  }

  void _load() {
    final saved = _prefs.getString(storageKey);
    if (saved == null) return;

    try {
      for (final json in jsonDecode(saved) as List<dynamic>) {
        final product = Product.fromJson(json as Map<String, dynamic>);
        _products[product.id] = product;
      }
    } catch (error) {
      debugPrint('Bookmarks were not restored: $error');
      _products.clear();
    }
  }
}
