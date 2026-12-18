import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';

/// Category ChoiceChips from Lab 5, now they filter the catalog.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCategory = context.watch<ProductProvider>().selectedCategory;
    final colors = Theme.of(context).colorScheme;
    final titles = [
      ProductProvider.allCategories,
      ...ProductProvider.categories.keys,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final title in titles)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(title),
                selected: title == selectedCategory,
                showCheckmark: false,
                selectedColor: colors.inverseSurface,
                labelStyle: TextStyle(
                  color: title == selectedCategory
                      ? colors.onInverseSurface
                      : colors.onSurface,
                ),
                onSelected: (_) {
                  context.read<ProductProvider>().selectCategory(title);
                },
              ),
            ),
        ],
      ),
    );
  }
}
