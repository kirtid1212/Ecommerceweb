import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../Services/wishlist_api_service.dart';
import '../Services/token_storage.dart';

class WishlistManager {
  // Singleton pattern
  static final WishlistManager _instance = WishlistManager._internal();
  factory WishlistManager() => _instance;
  WishlistManager._internal();

  // Wishlist notifier
  final ValueNotifier<List<Product>> wishlistNotifier = ValueNotifier([]);

  // Get wishlist count
  int get wishlistCount => wishlistNotifier.value.length;

  // Load wishlist from local storage
  Future<void> loadWishlist() async {
    try {
      final items = await WishlistApiService.getWishlist();
      wishlistNotifier.value = items;
    } catch (e) {
      debugPrint('Error loading wishlist: $e');
    }
  }

  // Add product to wishlist (requires login)
  Future<void> addToWishlist(Product product) async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token == null) {
        throw Exception('Login required to add items to wishlist');
      }

      // Add to local storage
      WishlistApiService.addToLocalWishlist(product);

      final wishlist = List<Product>.from(wishlistNotifier.value);
      if (!wishlist.any((item) => item.id == product.id)) {
        wishlist.add(product);
        wishlistNotifier.value = wishlist;
      }
    } catch (e) {
      debugPrint('Error adding to wishlist: $e');
      rethrow;
    }
  }

  // Remove product from wishlist (local logic)
  Future<void> removeFromWishlist(Product product) async {
    try {
      // Remove from local storage
      WishlistApiService.removeFromLocalWishlist(product.id);
      
      final wishlist = List<Product>.from(wishlistNotifier.value);
      wishlist.removeWhere((item) => item.id == product.id);
      wishlistNotifier.value = wishlist;
    } catch (e) {
      debugPrint('Error removing from wishlist: $e');
      rethrow;
    }
  }

  // Toggle wishlist status (local logic)
  Future<void> toggleWishlist(Product product) async {
    if (isInWishlist(product)) {
      await removeFromWishlist(product);
    } else {
      await addToWishlist(product);
    }
  }

  // Check if product is in wishlist (local logic)
  bool isInWishlist(Product product) {
    return wishlistNotifier.value.any((item) => item.id == product.id);
  }

  // Clear entire wishlist (local logic)
  Future<void> clearWishlist() async {
    try {
      WishlistApiService.clearWishlist();
      wishlistNotifier.value = [];
    } catch (e) {
      debugPrint('Error clearing wishlist: $e');
      rethrow;
    }
  }

  // Get all wishlist items
  List<Product> getWishlistItems() {
    return List<Product>.from(wishlistNotifier.value);
  }
}