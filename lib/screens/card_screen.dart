import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_app_bar.dart';
import '../managers/cart_manager.dart';
import '../models/cart_models.dart';
import 'buy/checkout_screen.dart';
import 'product_details.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    _initializeCart();
  }

  Future<void> _initializeCart() async {
    try {
      // Load cart to ensure latest data and enrichment
      await CartManager().loadCart();
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: ValueListenableBuilder<Cart?>(
        valueListenable: CartManager().cartNotifier,
        builder: (context, cart, child) {
          if (cart == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final cartItems = cart.items;
          double subtotal = cartItems.fold(
            0,
            (sum, item) => sum + (item.price * item.quantity),
          );
          double shipping = subtotal > 999 || subtotal == 0 ? 0 : 99;
          double tax = subtotal * 0.18;
          double total = subtotal + shipping + tax;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: CustomAppBar(
                  onNavTap: (category) => NavUtils.onNavTap(context, category),
                ),
              ),

              // Breadcrumb
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'Home',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                      Text(
                        ' / ',
                        style: GoogleFonts.poppins(color: AppColors.textLight),
                      ),
                      Text(
                        'Shopping Cart',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Page Title
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Shopping Cart',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 30)),

              // Cart Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: cartItems.isEmpty
                      ? _buildEmptyCart()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth > 800) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cart Items
                                  Expanded(
                                    flex: 7,
                                    child: Column(
                                      children: cartItems.map((item) {
                                        return _buildCartItem(item);
                                      }).toList(),
                                    ),
                                  ),

                                  const SizedBox(width: 30),

                                  // Order Summary
                                  Expanded(
                                    flex: 3,
                                    child: _buildOrderSummary(
                                      cartItems,
                                      subtotal,
                                      shipping,
                                      tax,
                                      total,
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              return Column(
                                children: [
                                  // Cart Items
                                  Column(
                                    children: cartItems.map((item) {
                                      return _buildCartItem(item);
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 30),
                                  // Order Summary
                                  _buildOrderSummary(
                                    cartItems,
                                    subtotal,
                                    shipping,
                                    tax,
                                    total,
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 60)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          // Product Image - Made clickable
          GestureDetector(
            onTap: () {
              if (item.product != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailScreen(product: item.product!),
                  ),
                );
              }
            },
            child: Container(
              width: 120,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(8),
                image: (item.product?.effectiveImageUrl != null &&
                        item.product!.effectiveImageUrl.isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(item.product!.effectiveImageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (item.product?.effectiveImageUrl == null ||
                      item.product!.effectiveImageUrl.isEmpty)
                  ? const Icon(
                      Icons.image_not_supported_outlined,
                      size: 50,
                      color: Colors.grey,
                    )
                  : null,
            ),
          ),

          const SizedBox(width: 20),

          // Product Details - Made clickable
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (item.product != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(product: item.product!),
                    ),
                  );
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product?.name ?? 'Unknown Product',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Variant ID: ${item.variantId}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${item.price}',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quantity Controls
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cream),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () async {
                    try {
                      if (item.quantity > 1) {
                        await CartManager().updateQuantity(item.id, item.quantity - 1);
                      } else {
                        _showRemoveDialog(item);
                      }
                    } catch (e) {
                      _showErrorSnackbar('Failed to update quantity');
                    }
                  },
                ),
                Text(
                  '${item.quantity}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    try {
                      await CartManager().updateQuantity(item.id, item.quantity + 1);
                    } catch (e) {
                      _showErrorSnackbar('Failed to update quantity');
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          // Remove Button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () {
              _showRemoveDialog(item);
            },
          ),
        ],
      ),
    );
  }

  void _showRemoveDialog(CartItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Remove Item',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove "${item.product?.name ?? 'this item'}" from your cart?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () async {
              try {
                await CartManager().removeItem(item.id);
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Item removed from cart',
                      style: GoogleFonts.poppins(),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                Navigator.pop(context);
                _showErrorSnackbar('Failed to remove item');
              }
            },
            child: Text(
              'Remove',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(
    List<CartItem> cartItems,
    double subtotal,
    double shipping,
    double tax,
    double total,
  ) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),
          _buildSummaryRow('Subtotal', subtotal),
          const SizedBox(height: 15),
          _buildSummaryRow('Shipping', shipping),
          if (shipping == 0)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                'Free shipping on orders over ₹999',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ),
          const SizedBox(height: 15),
          _buildSummaryRow('Tax (18%)', tax),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (cartItems.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckoutScreen(cartItems: cartItems),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonGold,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'PROCEED TO CHECKOUT',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                side: BorderSide(color: AppColors.textDark),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'CONTINUE SHOPPING',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textLight),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          Text(
            'Your cart is empty',
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Add items to get started',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGold,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            ),
            child: Text(
              'START SHOPPING',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}