import 'package:flutter/material.dart';

/// Network image with a loading spinner and a fallback icon.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
      errorBuilder: (context, error, stackTrace) {
        return const Center(
          child: Icon(Icons.shopping_bag, size: 48, color: Colors.grey),
        );
      },
    );
  }
}
