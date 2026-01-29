import 'address_models.dart';
import 'product.dart';

class OrderItem {
  final Product? product;
  final String productId;
  final String variantId;
  final Variant? variant;
  final int qty;
  final double price;

  OrderItem({
    this.product,
    required this.productId,
    required this.variantId,
    this.variant,
    required this.qty,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
      productId: json['productId'] ?? '',
      variantId: json['variantId'] ?? '',
      variant: json['variant'] != null ? Variant.fromJson(json['variant']) : null,
      qty: json['qty'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'qty': qty,
      'price': price,
    };
  }
}

class Order {
  final String id;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final String paymentStatus;
  final AddressModel? shippingAddress;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    this.shippingAddress,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? json['id'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((e) => OrderItem.fromJson(e))
          .toList(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentMethod: json['paymentMethod'] ?? 'COD',
      paymentStatus: json['paymentStatus'] ?? 'pending',
      shippingAddress: json['shippingAddress'] != null 
          ? AddressModel.fromJson(json['shippingAddress']) 
          : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }
}
