import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/bookmark_provider.dart';

/// Round bookmark button from Lab 5, now connected to BookmarkProvider.
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(
      product.id,
    );

    return IconButton(
      onPressed: () {
        context.read<BookmarkProvider>().toggle(product);
      },
      tooltip: isBookmarked ? 'Remove bookmark' : 'Add bookmark',
      style: IconButton.styleFrom(backgroundColor: Colors.white),
      icon: Icon(
        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
        color: isBookmarked ? Colors.deepOrange : Colors.black,
      ),
    );
  }
}
