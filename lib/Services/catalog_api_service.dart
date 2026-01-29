import 'package:flutter/foundation.dart' show debugPrint;
import '../models/category.dart';
import '../models/product.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class CatalogApiService {
  static Future<List<Category>> getCategories() async {
    final response = await BaseApiService.get(ApiConstants.categories);
    final List data = response['data'] ?? [];
    return data.map((e) => Category.fromJson(e)).toList();
  }

  static Future<List<Product>> getProducts({String? categoryId, String? sort}) async {
    String url = ApiConstants.products;
    List<String> params = [];
    if (categoryId != null) params.add('categoryId=$categoryId');
    if (sort != null) params.add('sort=$sort');
    if (params.isNotEmpty) url += '?' + params.join('&');

    final response = await BaseApiService.get(url);
    final List data = response['data'] ?? [];
    return data.map((e) => Product.fromJson(e)).toList();
  }

  static Future<List<Product>> getHomeProducts({String section = 'featured', int limit = 8}) async {
    final response = await BaseApiService.get('${ApiConstants.homeProducts}?section=$section&limit=$limit');
    final List data = response['data'] ?? [];
    return data.map((e) => Product.fromJson(e)).toList();
  }

  static Future<Product> getProductDetails(String productId) async {
    try {
      final response = await BaseApiService.get('${ApiConstants.products}/$productId');
      final data = response['data'];
      
      // Handle case where data is a List (get first item)
      if (data is List && data.isNotEmpty) {
        debugPrint('Product data is a list, extracting first item');
        return Product.fromJson(data[0] as Map<String, dynamic>);
      }
      
      // Handle normal case where data is a Map
      if (data is Map<String, dynamic>) {
        return Product.fromJson(data);
      }
      
      throw Exception('Invalid product data format: ${data.runtimeType}');
    } catch (e) {
      debugPrint('Error parsing product details: $e');
      rethrow;
    }
  }

  static Future<List<Product>> getRelatedProducts(String productId) async {
    final response = await BaseApiService.get('${ApiConstants.products}/$productId/related');
    final List data = response['data'] ?? [];
    return data.map((e) => Product.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> getProductAvailability(String productId, {String? size, String? color}) async {
    String url = '${ApiConstants.products}/$productId/availability';
    List<String> params = [];
    if (size != null) params.add('size=$size');
    if (color != null) params.add('color=$color');
    if (params.isNotEmpty) url += '?' + params.join('&');

    final response = await BaseApiService.get(url);
    return response['data'];
  }

  static Future<Category> getCategoryDetails(String categoryId) async {
    final response = await BaseApiService.get('${ApiConstants.categories}/$categoryId');
    return Category.fromJson(response['data']);
  }
}