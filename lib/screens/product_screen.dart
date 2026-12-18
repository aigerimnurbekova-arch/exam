import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/bookmark_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/cart_badge.dart';
import '../widgets/message_view.dart';
import '../widgets/photo_carousel.dart';

/// Screen B: the product page from Lab 5 with real data.
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.productId});

  final int? productId;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  Product? _product;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductProvider>();
    final bookmarks = context.watch<BookmarkProvider>();
    final cart = context.watch<CartProvider>();
    final id = widget.productId;

    // Without internet the product is taken from saved bookmarks or the cart.
    // The last value stays, so the page is not lost when the user removes
    // the product from them.
    if (id != null) {
      _product =
          catalog.findById(id) ??
          bookmarks.findById(id) ??
          cart.findById(id) ??
          _product;
    }
    final product = _product;

    return Scaffold(
      appBar: AppBar(actions: const [CartBadge()]),
      body: SafeArea(
        child: product != null
            ? _ProductBody(product: product)
            : switch (catalog.status) {
                // A deep link can open this screen before the catalog is ready.
                ProductStatus.loading => const Center(
                  child: CircularProgressIndicator(),
                ),
                ProductStatus.error => MessageView(
                  icon: Icons.wifi_off,
                  message: 'Could not load the product.',
                  buttonText: 'Retry',
                  onPressed: () {
                    context.read<ProductProvider>().loadProducts();
                  },
                ),
                ProductStatus.success => MessageView(
                  icon: Icons.search_off,
                  message: 'Product not found',
                  buttonText: 'Open catalog',
                  onPressed: () => context.go('/'),
                ),
              },
      ),
    );
  }
}

class _ProductBody extends StatelessWidget {
  const _ProductBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      // 300 like in Lab 5, but smaller on low screens.
                      height: min(300, screenHeight * 0.5),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: PhotoCarousel(
                        images: product.images,
                        heroTag: 'product-${product.id}',
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: BookmarkButton(product: product),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(product.rating.toStringAsFixed(1)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(label: Text(product.brand)),
                    Chip(label: Text(product.category)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Product Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        _CartBar(product: product),
      ],
    );
  }
}

/// Bottom bar from Lab 5: minus, counter and Add to Cart.
class _CartBar extends StatelessWidget {
  const _CartBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().quantityOf(product.id);
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (count > 0) ...[
            IconButton(
              onPressed: () {
                context.read<CartProvider>().removeOne(product.id);
              },
              tooltip: 'Remove one item',
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '$count',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                context.read<CartProvider>().add(product);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: colors.inverseSurface,
                foregroundColor: colors.onInverseSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
