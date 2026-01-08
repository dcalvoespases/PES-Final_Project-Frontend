import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/utils/logger.dart';
import '../models/product_category_model.dart';

abstract class ProductCatalogRemoteDataSource {
  Future<List<ProductCategoryModel>> getAllProducts(String languageCode);
  Future<List<ProductCategoryModel>> searchProducts(String query, String languageCode);
}

class ProductCatalogRemoteDataSourceImpl implements ProductCatalogRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ProductCatalogRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
  });

  @override
  Future<List<ProductCategoryModel>> getAllProducts(String languageCode) async {
    try {
      final url = '$baseUrl/api/recycling-guide/all?lang=$languageCode';
      logger.i('🌐 Fetching products with URL: $url');
      logger.i('🗣️ Language code: $languageCode');
      
      final response = await client.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      logger.i('📡 Response status: ${response.statusCode}');
      logger.i('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> categories = data['data'];
          logger.i('✅ Successfully loaded ${categories.length} products');
          
          // Log first product to see structure
          if (categories.isNotEmpty) {
            logger.i('📝 First product sample: ${categories.first}');
          }
          
          return categories
              .map((json) => ProductCategoryModel.fromJson(json))
              .toList();
        }
      }
      
      throw Exception('Failed to load products');
    } catch (e) {
      logger.e('❌ Error fetching all products: $e');
      rethrow;
    }
  }

  @override
  Future<List<ProductCategoryModel>> searchProducts(String query, String languageCode) async {
    try {
      final uri = query.isEmpty
          ? Uri.parse('$baseUrl/api/recycling-guide/search?lang=$languageCode')
          : Uri.parse('$baseUrl/api/recycling-guide/search?q=$query&lang=$languageCode');
      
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
