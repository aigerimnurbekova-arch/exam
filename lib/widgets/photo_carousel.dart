import 'package:flutter/material.dart';

import 'product_image.dart';

/// Swipeable product photos with dots. The first photo flies from the
/// catalog card with a Hero animation.
class PhotoCarousel extends StatefulWidget {
  const PhotoCarousel({super.key, required this.images, required this.heroTag});

  final List<String> images;
  final String heroTag;

  @override
  State<PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<PhotoCarousel> {
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Without photos one empty page shows the fallback icon.
    final images = widget.images.isEmpty ? [''] : widget.images;

    return Stack(
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (page) {
            setState(() {
              currentPage = page;
            });
          },
          itemBuilder: (context, index) {
            final image = ProductImage(url: images[index]);
            if (index > 0) return image;
            return Hero(tag: widget.heroTag, child: image);
          },
        ),
        if (images.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == currentPage ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == currentPage ? colors.primary : Colors.grey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
