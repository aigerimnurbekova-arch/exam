import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_api_service.dart';

/// The three states of the catalog screen.
enum ProductStatus { loading, success, error }

/// Loads the catalog and filters it by category and search text.
class ProductProvider extends ChangeNotifier {
  ProductProvider(this._api);

  /// Chip title -> category in the API.
  static const Map<String, String> categories = {
    'Men': 'mens-shoes',
    'Women': 'womens-shoes',
    'Shirts': 'mens-shirts',
    'Dresses': 'tops',
    'Sport': 'sports-accessories',
  };

  static const String allCategories = 'All';
  static const Duration searchDelay = Duration(milliseconds: 400);

  final ProductApiService _api;

  List<Product> _products = [];
  ProductStatus _status = ProductStatus.loading;
  String _selectedCategory = allCategories;
  String _query = '';
  Timer? _searchTimer;

  ProductStatus get status => _status;
  String get selectedCategory => _selectedCategory;

  /// Products that match the chip and the search text.
  /// The order of [categories] puts shoes first.
  List<Product> get visibleProducts {
    final selected = categories[_selectedCategory];
    final apiCategories = selected == null ? categories.values : [selected];

    return [
      for (final category in apiCategories)
        ..._products.where(
          (product) => product.category == category && _matchesQuery(product),
        ),
    ];
  }

  bool _matchesQuery(Product product) {
    final brand = product.brand == Product.noBrand ? '' : product.brand;
    return '${product.title} $brand'.toLowerCase().contains(_query);
  }

  Product? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// First load and the Retry button: spinner -> feed or error.
  Future<void> loadProducts() async {
    _status = ProductStatus.loading;
    notifyListeners();

    try {
      _products = await _api.fetchProducts();
      _status = ProductStatus.success;
    } catch (error) {
      debugPrint('Products were not loaded: $error');
      _status = ProductStatus.error;
    }
    notifyListeners();
  }

  /// Pull-to-refresh. Keeps the old list on the screen if it fails.
  Future<bool> refresh() async {
    try {
      _products = await _api.fetchProducts();
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('Refresh failed: $error');
      return false;
    }
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Debounce: the filter runs only when the user stops typing.
  void search(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, () {
      _query = text.trim().toLowerCase();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }
}
