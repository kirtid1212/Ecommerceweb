import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';
import '../models/cart_models.dart';
import '../Services/cart_api_service.dart';
import '../Services/token_storage.dart';

class CartManager {
  // ================= SINGLETON =================
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal();

  // ================= STATE =================
  final ValueNotifier<Cart?> cartNotifier = ValueNotifier<Cart?>(null);

  // ================= GETTERS =================
  int get cartCount => cartNotifier.value?.items.length ?? 0;

  double get cartTotal =>
      cartNotifier.value?.items.fold(
        0.0,
        (sum, item) => sum! + (item.price * item.qty),
      ) ??
      0.0;

  // ================= LOAD CART =================
  Future<void> loadCart() async {
    try {
      final token = await TokenStorage.getAccessToken();

      if (token != null) {
        // User is logged in, load server cart and merge with local cart
        final serverCart = await CartApiService.getCart();
        final localCart = await _loadLocalCart();

        if (localCart.items.isNotEmpty) {
          // Merge local cart items into server cart
          final mergedCart = await _mergeCarts(serverCart, localCart);
          cartNotifier.value = mergedCart;
          // Clear local cart after merging
          await _clearLocalCart();
        } else {
          cartNotifier.value = serverCart;
        }
      } else {
        // User is not logged in, load local cart
        final localCart = await _loadLocalCart();
        cartNotifier.value = localCart;
      }

      debugPrint('Cart loaded: ${cartNotifier.value?.items.length ?? 0} items');
    } catch (e) {
      debugPrint('Error loading cart: $e');
      // Fallback to local cart if server fails
      try {
        final localCart = await _loadLocalCart();
        cartNotifier.value = localCart;
      } catch (localError) {
        debugPrint('Error loading local cart: $localError');
      }
    }
  }

  // ================= REFRESH CART =================
  Future<void> refreshCart() async {
    try {
      final cart = await CartApiService.getCart();
      cartNotifier.value = cart;
      debugPrint('Cart refreshed successfully');
    } catch (e) {
      debugPrint('Error refreshing cart: $e');
    }
  }

  // ================= ADD TO CART =================
  Future<void> addToCart({
    required Product product,
    String? variantId,
    required int quantity,
    String? size,
    String? color,
  }) async {
    try {
      final token = await TokenStorage.getAccessToken();

      if (token != null) {
        // User is logged in, use API
        final cart = await CartApiService.addToCart(
          productId: product.id,
          variantId: variantId ?? '',
          qty: quantity,
        );
        cartNotifier.value = cart;
      } else {
        // User is not logged in, use local storage
        await _addToLocalCart(product, variantId, quantity);
      }

      debugPrint('Added to cart: ${product.name}');
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      rethrow;
    }
  }

  // ================= UPDATE QUANTITY =================
  Future<void> updateQuantity(String itemId, int qty) async {
    if (qty < 1) {
      throw Exception('Quantity must be at least 1');
    }

    try {
      final token = await TokenStorage.getAccessToken();

      if (token != null) {
        // User is logged in, use API
        final cart = await CartApiService.updateCartItem(itemId, qty);
        cartNotifier.value = cart;
      } else {
        // User is not logged in, update local cart
        await _updateLocalCartQuantity(itemId, qty);
      }

      debugPrint('Quantity updated for item: $itemId');
    } catch (e) {
      debugPrint('Error updating quantity: $e');
      rethrow;
    }
  }

  // ================= REMOVE ITEM =================
  Future<void> removeItem(String itemId) async {
    try {
      final token = await TokenStorage.getAccessToken();

      if (token != null) {
        // User is logged in, use API
        final cart = await CartApiService.removeCartItem(itemId);
        cartNotifier.value = cart;
      } else {
        // User is not logged in, remove from local cart
        await _removeFromLocalCart(itemId);
      }

      debugPrint('Item removed: $itemId');
    } catch (e) {
      debugPrint('Error removing item: $e');
      rethrow;
    }
  }

  // ================= CLEAR CART =================
  Future<void> clearCart() async {
    try {
      await CartApiService.clearCart();
      cartNotifier.value = Cart(items: [], totalPrice: 0);
      debugPrint('Cart cleared');
    } catch (e) {
      debugPrint('Error clearing cart: $e');
    }
  }

  // ================= LOCAL CART METHODS =================
  Future<void> _addToLocalCart(Product product, String? variantId, int quantity) async {
    final currentItems = List<CartItem>.from(cartNotifier.value?.items ?? []);

    // Check if item already exists
    final existingIndex = currentItems.indexWhere(
      (item) => item.productId == product.id && item.variantId == (variantId ?? ''),
    );

    if (existingIndex != -1) {
      // Update quantity - create new item with updated qty
      final existingItem = currentItems[existingIndex];
      currentItems[existingIndex] = CartItem(
        id: existingItem.id,
        product: existingItem.product,
        productId: existingItem.productId,
        variantId: existingItem.variantId,
        variant: existingItem.variant,
        qty: existingItem.qty + quantity,
        price: existingItem.price,
      );
    } else {
      // Add new item
      final newItem = CartItem(
        id: '${product.id}_${variantId ?? ''}_${DateTime.now().millisecondsSinceEpoch}',
        product: product,
        productId: product.id,
        variantId: variantId ?? '',
        qty: quantity,
        price: product.price,
      );
      currentItems.add(newItem);
    }

    // Calculate total price
    final totalPrice = currentItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.qty),
    );

    final newCart = Cart(items: currentItems, totalPrice: totalPrice);
    cartNotifier.value = newCart;
    await _saveLocalCart(newCart);
  }

  Future<void> _updateLocalCartQuantity(String itemId, int qty) async {
    final currentItems = List<CartItem>.from(cartNotifier.value?.items ?? []);

    // Find the item by id
    final itemIndex = currentItems.indexWhere((item) => item.id == itemId);

    if (itemIndex != -1) {
      // Update quantity
      final existingItem = currentItems[itemIndex];
      currentItems[itemIndex] = CartItem(
        id: existingItem.id,
        product: existingItem.product,
        productId: existingItem.productId,
        variantId: existingItem.variantId,
        variant: existingItem.variant,
        qty: qty,
        price: existingItem.price,
      );

      // Calculate total price
      final totalPrice = currentItems.fold(
        0.0,
        (sum, item) => sum + (item.price * item.qty),
      );

      final newCart = Cart(items: currentItems, totalPrice: totalPrice);
      cartNotifier.value = newCart;
      await _saveLocalCart(newCart);
    }
  }

  Future<void> _removeFromLocalCart(String itemId) async {
    final currentItems = List<CartItem>.from(cartNotifier.value?.items ?? []);

    // Remove the item by id
    currentItems.removeWhere((item) => item.id == itemId);

    // Calculate total price
    final totalPrice = currentItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.qty),
    );

    final newCart = Cart(items: currentItems, totalPrice: totalPrice);
    cartNotifier.value = newCart;
    await _saveLocalCart(newCart);
  }

  Future<void> _saveLocalCart(Cart cart) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = {
        'items': cart.items.map((item) => {
          'id': item.id,
          'productId': item.productId,
          'variantId': item.variantId,
          'qty': item.qty,
          'price': item.price,
          'product': item.product != null ? {
            'id': item.product!.id,
            'name': item.product!.name,
            'description': item.product!.description,
            'price': item.product!.price,
            'imageUrl': item.product!.imageUrl,
            'images': item.product!.images,
            'brand': item.product!.brand,
            'category': item.product!.category,
            'sizes': item.product!.sizes,
            'colors': item.product!.colors,
          } : null,
        }).toList(),
        'totalPrice': cart.totalPrice,
      };
      await prefs.setString('local_cart', jsonEncode(cartData));
      debugPrint('Local cart saved with ${cart.items.length} items');
    } catch (e) {
      debugPrint('Error saving local cart: $e');
    }
  }

  Future<Cart> _loadLocalCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartString = prefs.getString('local_cart');
      if (cartString != null) {
        final cartData = jsonDecode(cartString);
        final items = (cartData['items'] as List).map((itemData) {
          final productData = itemData['product'];
          Product? product;
          if (productData != null) {
            product = Product(
              id: productData['id'],
              name: productData['name'],
              description: productData['description'] ?? '',
              price: productData['price'].toDouble(),
              imageUrl: productData['imageUrl'],
              images: _parseStringList(productData['images']),
              brand: productData['brand'],
              category: productData['category'],
              sizes: _parseStringList(productData['sizes']),
              colors: _parseStringList(productData['colors']),
            );
          }
          return CartItem(
            id: itemData['id'],
            product: product,
            productId: itemData['productId'],
            variantId: itemData['variantId'],
            qty: itemData['qty'],
            price: itemData['price'].toDouble(),
          );
        }).toList();
        final totalPrice = cartData['totalPrice'].toDouble();
        debugPrint('Local cart loaded with ${items.length} items');
        return Cart(items: items, totalPrice: totalPrice);
      }
    } catch (e) {
      debugPrint('Error loading local cart: $e');
    }
    return Cart(items: [], totalPrice: 0);
  }

  Future<Cart> _mergeCarts(Cart serverCart, Cart localCart) async {
    final mergedItems = List<CartItem>.from(serverCart.items);

    for (final localItem in localCart.items) {
      final existingIndex = mergedItems.indexWhere(
        (item) => item.productId == localItem.productId && item.variantId == localItem.variantId,
      );

      if (existingIndex != -1) {
        // Update quantity in server cart
        final existingItem = mergedItems[existingIndex];
        final newQty = existingItem.qty + localItem.qty;
        try {
          final updatedCart = await CartApiService.updateCartItem(existingItem.id, newQty);
          mergedItems[existingIndex] = updatedCart.items.firstWhere((item) => item.id == existingItem.id);
        } catch (e) {
          debugPrint('Error updating cart item quantity: $e');
        }
      } else {
        // Add new item to server cart
        try {
          final updatedCart = await CartApiService.addToCart(
            productId: localItem.productId,
            variantId: localItem.variantId,
            qty: localItem.qty,
          );
          // Find the newly added item
          final newItem = updatedCart.items.firstWhere(
            (item) => item.productId == localItem.productId && item.variantId == localItem.variantId,
            orElse: () => localItem,
          );
          mergedItems.add(newItem);
        } catch (e) {
          debugPrint('Error adding local cart item to server: $e');
        }
      }
    }

    final totalPrice = mergedItems.fold(0.0, (sum, item) => sum + (item.price * item.qty));
    return Cart(items: mergedItems, totalPrice: totalPrice);
  }

  Future<void> _clearLocalCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('local_cart');
      debugPrint('Local cart cleared');
    } catch (e) {
      debugPrint('Error clearing local cart: $e');
    }
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }
}
