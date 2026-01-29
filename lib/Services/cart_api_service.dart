import 'package:flutter/foundation.dart';
import '../models/cart_models.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class CartApiService {
  // ================= GET CART =================
  static Future<Cart> getCart() async {
    try {
      final response = await BaseApiService.get(ApiConstants.cart);
      final cart = Cart.fromJson(response['data']);
      debugPrint('Cart fetched: ${cart.items.length} items');
      return cart;
    } catch (e) {
      debugPrint('Get cart error: $e');
      rethrow;
    }
  }

  // ================= ADD TO CART =================
  static Future<Cart> addToCart({
    required String productId,
    String? variantId,
    required int qty,
  }) async {
    try {
      debugPrint(
        'Adding to cart → productId=$productId, variantId=$variantId, qty=$qty',
      );

      final response = await BaseApiService.post(
        ApiConstants.cartItems,
        {
          'productId': productId,
          'variantId': variantId,
          'qty': qty,
        },
      );

      final cart = Cart.fromJson(response['data']);
      debugPrint('Cart updated after add: ${cart.items.length} items');
      return cart;
    } catch (e) {
      debugPrint('Add to cart error: $e');
      rethrow;
    }
  }

  // ================= UPDATE CART ITEM =================
  static Future<Cart> updateCartItem(String itemId, int qty) async {
    try {
      final response = await BaseApiService.patch(
        '${ApiConstants.cartItems}/$itemId',
        {'qty': qty},
      );

      final cart = Cart.fromJson(response['data']);
      debugPrint('Cart item updated: itemId=$itemId, qty=$qty');
      return cart;
    } catch (e) {
      debugPrint('Update cart item error: $e');
      rethrow;
    }
  }

  // ================= REMOVE CART ITEM =================
  static Future<Cart> removeCartItem(String itemId) async {
    try {
      final response = await BaseApiService.delete(
        '${ApiConstants.cartItems}/$itemId',
      );

      final cart = Cart.fromJson(response['data']);
      debugPrint('Cart item removed: itemId=$itemId');
      return cart;
    } catch (e) {
      debugPrint('Remove cart item error: $e');
      rethrow;
    }
  }

  // ================= CLEAR CART =================
  static Future<void> clearCart() async {
    try {
      await BaseApiService.delete(ApiConstants.cart);
      debugPrint('Cart cleared successfully');
    } catch (e) {
      debugPrint('Clear cart error: $e');
      rethrow;
    }
  }
}















// import 'package:flutter/foundation.dart';
// import '../models/cart_models.dart';
// import '../core/api_constants.dart';
// import 'base_api_service.dart';

// class CartApiService {
//   static Future<Cart> getCart() async {
//     final response = await BaseApiService.get(ApiConstants.cart);
//     return Cart.fromJson(response['data']);
//   }

//   static Future<Cart> addToCart({
//     required String productId,
//     required String variantId,
//     required int qty,
//   }) async {
//     final response = await BaseApiService.post(
//       ApiConstants.cartItems,
//       {
//         'productId': productId,
//         'variantId': variantId,
//         'qty': qty,
//       },
//     );
//     return Cart.fromJson(response['data']);
//   }

//   static Future<Cart> updateCartItem(String itemId, int qty) async {
//     final response = await BaseApiService.patch(
//       '${ApiConstants.cartItems}/$itemId',
//       {'qty': qty},
//     );
//     return Cart.fromJson(response['data']);
//   }

//   static Future<Cart> removeCartItem(String itemId) async {
//     final response = await BaseApiService.delete(
//       '${ApiConstants.cartItems}/$itemId',
//     );
//     return Cart.fromJson(response['data']);
//   }

//   static Future<void> clearCart() async {
//     await BaseApiService.delete(ApiConstants.cart);
//   }
// }





























