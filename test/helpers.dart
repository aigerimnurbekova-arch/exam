import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sneaker_store/app.dart';
import 'package:sneaker_store/models/product.dart';
import 'package:sneaker_store/providers/bookmark_provider.dart';
import 'package:sneaker_store/providers/cart_provider.dart';
import 'package:sneaker_store/providers/product_provider.dart';
import 'package:sneaker_store/providers/theme_provider.dart';
import 'package:sneaker_store/services/product_api_service.dart';

const Product jordan = Product(
  id: 88,
  title: 'Nike Air Jordan 1 Red And Black',
  description: 'Iconic basketball sneaker with a very long description.',
  category: 'mens-shoes',
  brand: 'Nike',
  price: 149.99,
  rating: 4.77,
  images: ['https://example.com/1.webp', 'https://example.com/2.webp'],
);

const Product heels = Product(
  id: 186,
  title: 'Calvin Klein Heel Shoes',
  description: 'Elegant shoes.',
  category: 'womens-shoes',
  brand: 'Calvin Klein',
  price: 80,
  rating: 4,
  images: [],
);

ProductApiService fakeApi({bool Function()? isOnline}) {
  return ProductApiService(
    client: MockClient((request) async {
      if (isOnline != null && !isOnline()) {
        throw http.ClientException('No internet');
      }
      final products = [jordan.toJson(), heels.toJson()];
      return http.Response(jsonEncode({'products': products}), 200);
    }),
  );
}

/// The same provider tree as in main(), but with a fake API.
Future<Widget> buildTestApp({ProductApiService? api}) async {
  final prefs = await SharedPreferences.getInstance();

  return MultiProvider(
    key: UniqueKey(),
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
      ChangeNotifierProvider(create: (_) => CartProvider(prefs)),
      ChangeNotifierProvider(create: (_) => BookmarkProvider(prefs)),
      ChangeNotifierProvider(
        create: (_) => ProductProvider(api ?? fakeApi())..loadProducts(),
      ),
    ],
    child: const SneakerStoreApp(),
  );
}
