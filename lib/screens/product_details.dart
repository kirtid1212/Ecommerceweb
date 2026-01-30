import 'package:eco/screens/buy/confirm_order_screen.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:eco/managers/wishlist_manager.dart';
import 'package:eco/Services/catalog_api_service.dart';
import 'package:eco/Services/token_storage.dart';
import 'package:eco/widgets/safe_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../models/cart_models.dart';
import '../constants/app_colors.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;
  bool _isInWishlist = false;
  List<Product> _relatedProducts = [];
  bool _isLoadingRelated = true;

  @override
  void initState() {
    super.initState();
    _checkWishlistStatus();
    _fetchRelatedProducts();

    if (widget.product.sizes != null && widget.product.sizes!.isNotEmpty) {
      _selectedSize = widget.product.sizes!.first;
    }
    if (widget.product.colors != null && widget.product.colors!.isNotEmpty) {
      _selectedColor = widget.product.colors!.first;
    }
  }

  void _checkWishlistStatus() {
    _isInWishlist = WishlistManager().isInWishlist(widget.product);
  }

  Future<void> _fetchRelatedProducts() async {
    try {
      final related = await CatalogApiService.getRelatedProducts(widget.product.id);
      if (mounted) {
        setState(() {
          _relatedProducts = related;
          _isLoadingRelated = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching related products: $e');
      if (mounted) {
        setState(() => _isLoadingRelated = false);
      }
    }
  }

  Future<bool> _checkLogin() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Login Required', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: Text('Please login to continue with your purchase.', style: GoogleFonts.poppins()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/login');
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                child: Text('Login', style: GoogleFonts.poppins(color: Colors.white)),
              ),
            ],
          ),
        );
      }
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 1000;
          final isTablet = constraints.maxWidth > 600 && constraints.maxWidth <= 1000;
          final isMobile = constraints.maxWidth <= 600;

          return SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(isDesktop ? 40 : isMobile ? 16 : 24),
                  child: isDesktop
                      ? _buildDesktopLayout()
                      : isTablet
                          ? _buildTabletLayout()
                          : _buildMobileLayout(),
                ),
                _buildSimilarProductsSection(isMobile),
              ],
            ),
          );
        },
      ),
    );
  }

  /// DESKTOP LAYOUT (>1000px) - Side by side
  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// LEFT SIDE - PRODUCT IMAGE (NO OUTER CONTAINER)
        Expanded(
          flex: 1,
          child: SafeImage(
            url: widget.product.effectiveImageUrl,
            height: 550,
            fit: BoxFit.contain,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        const SizedBox(width: 60),

        /// RIGHT SIDE - PRODUCT DETAILS
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            child: _buildProductDetailsSection(),
          ),
        ),
      ],
    );
  }

  /// TABLET LAYOUT (600-1000px) - Stacked with side-by-side buttons
  Widget _buildTabletLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PRODUCT IMAGE (NO OUTER CONTAINER)
        SafeImage(
          url: widget.product.effectiveImageUrl,
          height: 400,
          fit: BoxFit.contain,
          borderRadius: BorderRadius.circular(16),
        ),
        const SizedBox(height: 32),

        /// PRODUCT DETAILS
        _buildProductDetailsSection(),
      ],
    );
  }

  /// MOBILE LAYOUT (≤600px) - Full stack
  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PRODUCT IMAGE (NO OUTER CONTAINER)
        SafeImage(
          url: widget.product.effectiveImageUrl,
          height: 350,
          fit: BoxFit.contain,
          borderRadius: BorderRadius.circular(16),
        ),
        const SizedBox(height: 24),

        /// PRODUCT DETAILS
        _buildProductDetailsSection(),
      ],
    );
  }

  /// PRODUCT DETAILS SECTION
  Widget _buildProductDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PRODUCT NAME (NO CATEGORY TAG)
        Text(
          widget.product.name,
          style: GoogleFonts.playfairDisplay(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 20),

        /// PRICE SECTION
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.buttonGold.withOpacity(0.1),
                AppColors.buttonGold.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.buttonGold.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Text(
            '₹${widget.product.price.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: AppColors.buttonGold,
            ),
          ),
        ),
        const SizedBox(height: 24),

        /// DESCRIPTION SECTION
        _buildDescriptionSection(),
        const SizedBox(height: 24),

        /// REVIEWS SECTION (NEW)
        if (widget.product.ratings != null && widget.product.ratings!.isNotEmpty)
          _buildReviewsSection(),

        /// ADDRESS SECTION (NEW)
        if (widget.product.address != null && widget.product.address!.isNotEmpty)
          _buildAddressSection(),

        /// SIZE SELECTION
        if (widget.product.sizes != null && widget.product.sizes!.isNotEmpty) ...[
          _buildSizeSelection(),
          const SizedBox(height: 24),
        ],

        /// COLOR SELECTION
        if (widget.product.colors != null && widget.product.colors!.isNotEmpty) ...[
          _buildColorSelection(),
          const SizedBox(height: 24),
        ],

        /// QUANTITY SELECTOR
        _buildQuantitySelector(),
        const SizedBox(height: 32),

        /// ACTION BUTTONS
        _buildActionButtons(),
      ],
    );
  }

  /// DESCRIPTION SECTION
  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.product.description,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textLight,
            height: 1.6,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// REVIEWS SECTION
  Widget _buildReviewsSection() {
    double averageRating = 0;
    if (widget.product.ratings != null && widget.product.ratings!.isNotEmpty) {
      averageRating = widget.product.ratings!.reduce((a, b) => a + b) / widget.product.ratings!.length;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Reviews',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.amber.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < averageRating.floor() ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 20,
                  );
                }),
              ),
              const SizedBox(width: 12),
              Text(
                '${averageRating.toStringAsFixed(1)} out of 5',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${widget.product.ratings!.length} reviews)',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// ADDRESS SECTION
  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cream.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Seller Address',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.product.address ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textLight,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// SIZE SELECTION
  Widget _buildSizeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Size',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.product.sizes!.map((size) {
            final isSelected = _selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = size),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.buttonGold : Colors.white,
                  border: Border.all(
                    color: isSelected ? AppColors.buttonGold : AppColors.accent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  size,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// COLOR SELECTION
  Widget _buildColorSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Color',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.product.colors!.map((color) {
            final isSelected = _selectedColor == color;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = color),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.buttonGold : Colors.white,
                  border: Border.all(
                    color: isSelected ? AppColors.buttonGold : AppColors.accent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  color,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// QUANTITY SELECTOR
  Widget _buildQuantitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quantity',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.accent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  if (_quantity > 1) {
                    setState(() => _quantity--);
                  }
                },
                color: AppColors.textLight,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$_quantity',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => setState(() => _quantity++),
                color: AppColors.textLight,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// ACTION BUTTONS
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _outlineButton('ADD TO CART', _addToCart),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _filledButton(
            'BUY NOW',
            AppColors.buttonGold,
            onTap: _buyNow,
          ),
        ),
      ],
    );
  }

  /// APP BAR WITH WISHLIST AND CART
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        /// WISHLIST BUTTON
        IconButton(
          icon: Icon(
            _isInWishlist ? Icons.favorite : Icons.favorite_border,
            color: _isInWishlist ? Colors.red : AppColors.textDark,
            size: 24,
          ),
          onPressed: _toggleWishlist,
          tooltip: 'Add to Wishlist',
        ),

        /// CART BUTTON WITH BADGE
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: ValueListenableBuilder<Cart?>(
            valueListenable: CartManager().cartNotifier,
            builder: (context, cart, child) {
              final itemsCount = cart?.items.length ?? 0;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.textDark,
                      size: 24,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/cart');
                    },
                    tooltip: 'View Cart',
                  ),
                  if (itemsCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '$itemsCount',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// SIMILAR PRODUCTS SECTION
  Widget _buildSimilarProductsSection(bool isMobile) {
    if (_isLoadingRelated) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_relatedProducts.isEmpty) return const SizedBox.shrink();

    return Container(
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You May Also Like',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 24 : 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _relatedProducts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final product = _relatedProducts[index];
                return _buildSimilarProductCard(product);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// SIMILAR PRODUCT CARD
  Widget _buildSimilarProductCard(Product product) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                color: AppColors.cream,
              ),
              child: SafeImage(
                url: product.effectiveImageUrl,
                height: 160,
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${product.price.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.buttonGold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// HELPER METHODS

  void _toggleWishlist() async {
    try {
      if (_isInWishlist) {
        await WishlistManager().removeFromWishlist(widget.product);
        _showSnackbar('Removed from wishlist');
        setState(() {
          _isInWishlist = false;
        });
      } else {
        final token = await TokenStorage.getAccessToken();
        if (token == null) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(
                  'Login Required',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                ),
                content: Text(
                  'Please login to add items to your wishlist.',
                  style: GoogleFonts.poppins(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: Text(
                      'Login',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }
          return;
        }

        await WishlistManager().addToWishlist(widget.product);
        _showSnackbar('Added to wishlist');
        setState(() {
          _isInWishlist = true;
        });
      }
    } catch (e) {
      _showSnackbar('Error: ${e.toString()}');
    }
  }

  void _addToCart() async {
    try {
      await CartManager().addToCart(
        product: widget.product,
        quantity: _quantity,
        size: _selectedSize,
        color: _selectedColor,
      );
      _showSnackbar('Item added to cart!');

      if (mounted) {
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.pushNamed(context, '/cart');
        });
      }
    } catch (e) {
      _showSnackbar('Error adding to cart: ${e.toString()}');
      debugPrint('Add to cart error: $e');
    }
  }

  void _buyNow() async {
    if (!await _checkLogin()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmOrderScreen(
          product: widget.product,
          quantity: _quantity,
        ),
      ),
    );
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// BUTTON WIDGETS

  Widget _filledButton(String text, Color color, {VoidCallback? onTap}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 4,
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _outlineButton(String text, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(
          color: AppColors.textDark,
          width: 2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: AppColors.textDark,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}