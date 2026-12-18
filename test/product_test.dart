import 'package:flutter_test/flutter_test.dart';
import 'package:sneaker_store/models/product.dart';

void main() {
  test('fromJson accepts an int price and missing fields', () {
    final product = Product.fromJson({'id': 1, 'title': 'Ball', 'price': 130});

    expect(product.price, 130.0);
    expect(product.brand, 'No brand');
    expect(product.images, isEmpty);
    expect(product.coverImage, '');
  });

  test('toJson and fromJson keep the same data', () {
    final json = {
      'id': 88,
      'title': 'Nike',
      'description': 'Text',
      'category': 'mens-shoes',
      'brand': 'Nike',
      'price': 149.99,
      'rating': 4.77,
      'images': ['a', 'b'],
    };

    expect(Product.fromJson(json).toJson(), json);
  });
}
