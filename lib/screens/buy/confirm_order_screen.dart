import 'package:eco/constants/app_colors.dart';
import 'package:eco/models/product.dart';
import 'package:eco/models/order_models.dart';
import 'package:eco/screens/buy/checkout_screen.dart';
import 'package:flutter/material.dart';

class ConfirmOrderScreen extends StatelessWidget {
  final Product product;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;

  const ConfirmOrderScreen({
    super.key,
    required this.product,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final double total = product.price * quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Confirm Order'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                   
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.effectiveImageUrl,
                        height: 250,
                        width: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 20),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text('Size: ${selectedSize ?? "N/A"}'),
                          const SizedBox(height: 8),
                          Text('Color: ${selectedColor ?? "N/A"}'),
                          const SizedBox(height: 8),
                          Text('Quantity: $quantity'),
                          const Divider(height: 30),
                          Text(
                            'Total: \$${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    
                    String variantId = '';
                    final variants = product.variants ?? [];
                    if (variants.isNotEmpty) {
                      final variant = variants.firstWhere(
                        (v) => (selectedSize == null || v.size == selectedSize) &&
                               (selectedColor == null || v.color == selectedColor),
                        orElse: () => variants.first,
                      );
                      variantId = variant.id;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutScreen(
                          directItem: OrderItem(
                            productId: product.id,
                            variantId: variantId,
                            qty: quantity,
                            price: product.price,
                          ),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'PROCEED TO PAYMENT',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Colors.black12),
                  ),
                  child: const Text(
                    'CANCEL ORDER',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
