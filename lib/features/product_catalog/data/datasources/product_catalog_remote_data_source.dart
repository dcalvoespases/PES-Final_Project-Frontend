import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/utils/logger.dart';
import '../models/product_category_model.dart';

abstract class ProductCatalogRemoteDataSource {
  Future<List<ProductCategoryModel>> getAllProducts();
  Future<List<ProductCategoryModel>> searchProducts(String query);
}

class ProductCatalogRemoteDataSourceImpl implements ProductCatalogRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ProductCatalogRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
  });

  @override
  Future<List<ProductCategoryModel>> getAllProducts() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/recycling-guide/all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> categories = data['data'];
          return categories
              .map((json) => ProductCategoryModel.fromJson(json))
              .toList();
        }
      }
      
      throw Exception('Failed to load products');
    } catch (e) {
      logger.e('Error fetching all products: $e');
      rethrow;
    }
  }

  @override
  Future<List<ProductCategoryModel>> searchProducts(String query) async {
    try {
      final uri = query.isEmpty
          ? Uri.parse('$baseUrl/api/recycling-guide/search')
          : Uri.parse('$baseUrl/api/recycling-guide/search?q=$query');
      
      final response = await client.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> categories = data['data'];
          return categories
              .map((json) => ProductCategoryModel.fromJson(json))
              .toList();
        }
      }
      
      throw Exception('Failed to search products');
    } catch (e) {
      logger.e('Error searching products: $e');
      rethrow;
    }
  }
}
