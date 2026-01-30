import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../constants/app_colors.dart';
import '../widgets/safe_image.dart';
import '../managers/wishlist_manager.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final bool isLarge;

  const ProductCard({
    super.key,
    required this.product,
    this.isLarge = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;
  late final WishlistManager _wishlistManager = WishlistManager();

  @override
  Widget build(BuildContext context) {
    double averageRating =
        widget.product.ratings != null && widget.product.ratings!.isNotEmpty
            ? widget.product.ratings!.reduce((a, b) => a + b) /
                widget.product.ratings!.length
            : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ================= PRODUCT IMAGE (FIXED SIZE) =================
            AspectRatio(
              aspectRatio: widget.isLarge ? 1 / 2.1 : 3 / 4.0,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SafeImage(
                        url: widget.product.effectiveImageUrl,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.circular(8),
                      ),

                      /// Hover overlay
                      AnimatedOpacity(
                        opacity: _isHovered ? 1 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          color: Colors.black.withOpacity(0.2),
                          child: const Center(
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 22,
                              child: Icon(Icons.shopping_cart_outlined),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8), // ⬅ reduced

            /// ================= PRODUCT DETAILS =================
            Flexible( // ✅ prevents overflow
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// Product name
                    Text(
                      widget.product.name,
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 2),

                    /// Price
                    Text(
                      '₹${widget.product.price.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 15, // ⬅ slightly reduced
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 4),

                    /// Rating + Wishlist + Share
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < averageRating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              size: 14, // ⬅ smaller icons
                              color: Colors.amber,
                            );
                          }),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          averageRating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                        const Spacer(),

                        /// Wishlist
                        ValueListenableBuilder<List<Product>>(
                          valueListenable:
                              _wishlistManager.wishlistNotifier,
                          builder: (context, wishlist, child) {
                            final isInWishlist =
                                _wishlistManager.isInWishlist(widget.product);
                            return IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                isInWishlist
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 16,
                                color: isInWishlist
                                    ? Colors.red
                                    : AppColors.textLight,
                              ),
                              onPressed: () async {
                                try {
                                  await _wishlistManager
                                      .toggleWishlist(widget.product);
                                } catch (_) {}
                              },
                            );
                          },
                        ),

                        const SizedBox(width: 6),

                        /// Share
                        Icon(
                          Icons.share,
                          size: 16,
                          color: AppColors.textLight,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}