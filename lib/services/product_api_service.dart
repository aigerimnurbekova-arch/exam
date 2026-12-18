import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Loads products from the real REST API https://dummyjson.com.
class ProductApiService {
  ProductApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String endpoint = 'https://dummyjson.com/products?limit=0';

  final http.Client _client;

  Future<List<Product>> fetchProducts() async {
    final response = await _client
        .get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = body['products'] as List<dynamic>;

    return items
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
