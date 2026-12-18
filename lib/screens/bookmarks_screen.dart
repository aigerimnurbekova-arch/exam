import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bookmark_provider.dart';
import '../widgets/cart_badge.dart';
import '../widgets/message_view.dart';
import '../widgets/product_card.dart';

/// Saved products. Works without internet.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<BookmarkProvider>().products;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        actions: const [CartBadge()],
      ),
      body: SafeArea(
        child: products.isEmpty
            ? const MessageView(
                icon: Icons.bookmark_border,
                message: 'No bookmarks yet',
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: productGridDelegate(context),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: products[index]);
                },
              ),
      ),
    );
  }
}
