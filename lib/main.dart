import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/bookmark_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'services/product_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Saved data is loaded before runApp(), so the first frame
  // already has the right theme and the right cart badge.
  final prefs = await SharedPreferences.getInstance();
  final themeProvider = ThemeProvider(prefs);
  final cartProvider = CartProvider(prefs);
  final bookmarkProvider = BookmarkProvider(prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: bookmarkProvider),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductApiService())..loadProducts(),
        ),
      ],
      child: const SneakerStoreApp(),
    ),
  );
}
