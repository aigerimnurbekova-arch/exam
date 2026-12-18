import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'screens/bookmarks_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_screen.dart';
import 'screens/settings_screen.dart';

/// All screens are children of '/', so a screen opened by a deep link
/// (narxoz://store/product/88) still has a Back button to the catalog.
GoRouter createRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'product/:id',
            builder: (context, state) => ProductScreen(
              // A new id makes a new screen, the carousel starts from photo 1.
              key: ValueKey(state.pathParameters['id']),
              // tryParse: a wrong link shows "not found", not a crash.
              productId: int.tryParse(state.pathParameters['id'] ?? ''),
            ),
          ),
          GoRoute(
            path: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: 'bookmarks',
            builder: (context, state) => const BookmarksScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
    // Unknown address -> catalog.
    onException: (context, state, router) => router.go('/'),
  );
}
