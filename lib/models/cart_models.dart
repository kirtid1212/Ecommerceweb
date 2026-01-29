import 'package:flutter/foundation.dart';
import 'product.dart';

class CartItem {
  final String id;

  
  final Product? product;

  final String productId;

  /// Variant support (optional)
  final Variant? variant;
  final String variantId;

  final int qty;
  final double price;

  CartItem({
    required this.id,
    this.product,
    required this.productId,
    required this.variantId,
    this.variant,
    required this.qty,
    required this.price,
  });

  int get quantity => qty;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    
    final productJson = json['product_id'];
    Product? parsedProduct;

    try {
      if (productJson != null && productJson is Map<String, dynamic>) {
        parsedProduct = Product.fromJson(productJson);
      }
    } catch (e) {
      debugPrint(' Error parsing product_id: $e');
    }

    // 🔹 Backend sends `variant_id` (can be null)
    final variantJson = json['variant_id'];
    Variant? parsedVariant;

    try {
      if (variantJson != null && variantJson is Map<String, dynamic>) {
        parsedVariant = Variant.fromJson(variantJson);
      }
    } catch (e) {
      debugPrint(' Error parsing variant_id: $e');
    }

    return CartItem(
      id: json['_id'] ?? '',
      product: parsedProduct,
      productId: parsedProduct?.id ?? '',
      variant: parsedVariant,
      variantId: parsedVariant?.id ?? '',
      qty: json['qty'] ?? 1,
      price: (json['price'] ?? parsedProduct?.price ?? 0).toDouble(),
    );
  }
}

class Cart {
  final List<CartItem> items;

  final double totalPrice;

  Cart({
    required this.items,
    required this.totalPrice,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List? ?? [])
        .map((e) => CartItem.fromJson(e))
        .toList();

    return Cart(
      items: itemsList,
      totalPrice: 0, 
    );
  }
}
