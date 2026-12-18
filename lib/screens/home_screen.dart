import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/cart_badge.dart';
import '../widgets/category_chips.dart';
import '../widgets/message_view.dart';
import '../widgets/product_card.dart';

/// Screen A: the catalog with search, categories and the cart badge.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final updated = await context.read<ProductProvider>().refresh();

    if (!updated) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not refresh. Check the internet.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<ProductProvider>().status;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sneaker Store'),
        actions: [
          IconButton(
            onPressed: () => context.push('/bookmarks'),
            tooltip: 'Bookmarks',
            icon: const Icon(Icons.bookmark_border),
          ),
          const CartBadge(),
          IconButton(
            onPressed: () => context.push('/settings'),
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        // The three UI states: loading, error with Retry, success.
        child: switch (status) {
          ProductStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          ProductStatus.error => MessageView(
            icon: Icons.wifi_off,
            message: 'Could not load products.\nCheck your internet.',
            buttonText: 'Retry',
            onPressed: () => context.read<ProductProvider>().loadProducts(),
          ),
          ProductStatus.success => RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: const _Catalog(),
          ),
        },
      ),
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog();

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().visibleProducts;

    return CustomScrollView(
      // Pull-to-refresh must work even when the list is short.
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(
            child: TextField(
              onChanged: (text) => context.read<ProductProvider>().search(text),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search by name or brand',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: CategoryChips()),
        if (products.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: Icons.search_off,
              message: 'Nothing found',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.builder(
              gridDelegate: productGridDelegate(context),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(product: products[index]);
              },
            ),
          ),
      ],
    );
  }
}
