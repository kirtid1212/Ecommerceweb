import '../models/product.dart';

class WishlistApiService {
  // Local wishlist storage
  static final List<Product> _localWishlist = [];

  static Future<List<Product>> getWishlist() async {
    // Return local wishlist
    return Future.value(List<Product>.from(_localWishlist));
  }

  static Future<void> addToWishlist(String productId) async {
    // Add product to local wishlist (logic handled in manager)
    return Future.value();
  }

  static Future<void> removeFromWishlist(String productId) async {
    // Remove product from local wishlist (logic handled in manager)
    return Future.value();
  }

  static Future<void> clearWishlist() async {
    // Clear local wishlist
    _localWishlist.clear();
    return Future.value();
  }

  // Helper methods for local operations
  static void addToLocalWishlist(Product product) {
    if (!_localWishlist.any((item) => item.id == product.id)) {
      _localWishlist.add(product);
    }
  }

  static void removeFromLocalWishlist(String productId) {
    _localWishlist.removeWhere((item) => item.id == productId);
  }

  static bool isInLocalWishlist(String productId) {
    return _localWishlist.any((item) => item.id == productId);
  }
}
