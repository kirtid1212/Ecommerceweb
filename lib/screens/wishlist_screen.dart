import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:eco/widgets/custom_app_bar.dart';
import 'package:eco/screens/product_details.dart';
import 'package:eco/screens/complete_home_screen.dart';
import 'package:eco/managers/wishlist_manager.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/product_card.dart';
import '../models/product.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    _initializeWishlist();
  }

  Future<void> _initializeWishlist() async {
    try {
      await WishlistManager().loadWishlist();
    } catch (e) {
      debugPrint('Error loading wishlist: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 800
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: WishlistManager().wishlistNotifier,
        builder: (context, wishlistItems, child) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: CustomAppBar(
                  onNavTap: (category) => NavUtils.onNavTap(context, category),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Wishlist',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      if (wishlistItems.isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearAllWishlist,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          label: Text(
                            'Clear All',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (wishlistItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 100,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Your wishlist is empty',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            color: AppColors.textLight,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Save your favorite items here',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textLight,
                          ),
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const HomeScreen(),
                              ),
                              (route) => false, // Remove all previous routes
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 15,
                            ),
                          ),
                          child: Text(
                            'START SHOPPING',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${wishlistItems.length} Item${wishlistItems.length > 1 ? 's' : ''}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: _moveAllToCart,
                          child: Text(
                            'Move All to Cart',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.textDark,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Stack(
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailScreen(
                                      product: wishlistItems[index],
                                    ),
                                  ),
                                );
                              },
                              child: ProductCard(
                                product: wishlistItems[index],
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    _removeFromWishlist(wishlistItems[index]);
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.buttonGold,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    _addToCart(wishlistItems[index]);
                                  },
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                      childCount: wishlistItems.length,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _removeFromWishlist(Product product) {
    WishlistManager().removeFromWishlist(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Removed from wishlist',
          style: GoogleFonts.poppins(),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearAllWishlist() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Clear Wishlist',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove all items from your wishlist?',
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
                await WishlistManager().clearWishlist();
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Wishlist cleared',
                        style: GoogleFonts.poppins(),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error clearing wishlist: $e')),
                  );
                }
              }
            },
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(Product product) async {
    // Find variantId
    String variantId = '';
    if (product.variants != null && product.variants!.isNotEmpty) {
      variantId = product.variants!.first.id;
    }

    try {
      await CartManager().addToCart(
        product: product,
        variantId: variantId,
        quantity: 1,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Added to cart',
            style: GoogleFonts.poppins(),
          ),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add to cart: $e')),
      );
    }
  }

  void _moveAllToCart() {
    final wishlistItems = WishlistManager().wishlistNotifier.value;

    if (wishlistItems.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Move All to Cart',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Move all ${wishlistItems.length} item${wishlistItems.length > 1 ? 's' : ''} to your cart?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () async {
              for (var product in wishlistItems) {
                // Find variantId
                String variantId = '';
                if (product.variants != null && product.variants!.isNotEmpty) {
                  variantId = product.variants!.first.id;
                }

                await CartManager().addToCart(
                  product: product,
                  variantId: variantId,
                  quantity: 1,
                );
              }

              // Ask user if they want to remove items from wishlist
              if (mounted) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(
                      'Remove from Wishlist?',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    content: Text(
                      'Do you want to remove these items from your wishlist?',
                      style: GoogleFonts.poppins(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Keep in Wishlist', style: GoogleFonts.poppins()),
                      ),
                      TextButton(
                        onPressed: () async {
                          await WishlistManager().clearWishlist();
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Remove All',
                          style: GoogleFonts.poppins(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              }

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'All items moved to cart',
                    style: GoogleFonts.poppins(),
                  ),
                  action: SnackBarAction(
                    label: 'View Cart',
                    onPressed: () {
                      Navigator.pushNamed(context, '/cart');
                    },
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            child: Text(
              'Move All',
              style: GoogleFonts.poppins(color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}










// import 'package:eco/utils/nav_utils.dart';
// import 'package:eco/widgets/shared_drawer.dart';
// import 'package:eco/widgets/custom_app_bar.dart';
// import 'package:eco/screens/product_details.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../constants/app_colors.dart';
// import '../widgets/product_card.dart';
// import '../data/dummy_data.dart';

// class WishlistScreen extends StatefulWidget {
//   const WishlistScreen({super.key});

//   @override
//   State<WishlistScreen> createState() => _WishlistScreenState();
// }

// class _WishlistScreenState extends State<WishlistScreen> {
//   List<dynamic> wishlistItems = [];

//   @override
//   void initState() {
//     super.initState();
//     // Sample wishlist items
//     wishlistItems = [
//       DummyData.featuredProducts[0],
//       DummyData.newArrivals[1],
//       DummyData.bestSellers[2],
//     ];
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final crossAxisCount = screenWidth > 1200
//         ? 4
//         : screenWidth > 800
//         ? 3
//         : 2;

//     return Scaffold(
//       backgroundColor: AppColors.background,
//       drawer: const SharedDrawer(),
//       body: CustomScrollView(
//         slivers: [
//           SliverToBoxAdapter(
//             child: CustomAppBar(
//               onNavTap: (category) => NavUtils.onNavTap(context, category),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'My Wishlist',
//                     style: GoogleFonts.playfairDisplay(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w700,
//                       color: Colors.black,
//                     ),
//                   ),
//                   if (wishlistItems.isNotEmpty)
//                     TextButton.icon(
//                       onPressed: () {
//                         setState(() {
//                           wishlistItems.clear();
//                         });
//                       },
//                       icon: const Icon(Icons.delete_outline, color: Colors.red),
//                       label: Text(
//                         'Clear All',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           color: Colors.red,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//           if (wishlistItems.isEmpty)
//             SliverFillRemaining(
//               hasScrollBody: false,
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.favorite_border,
//                       size: 100,
//                       color: AppColors.textLight,
//                     ),
//                     const SizedBox(height: 20),
//                     Text(
//                       'Your wishlist is empty',
//                       style: GoogleFonts.poppins(
//                         fontSize: 20,
//                         color: AppColors.textLight,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       'Save your favorite items here',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: AppColors.textLight,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     ElevatedButton(
//                       onPressed: () => Navigator.pop(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.textDark,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 40,
//                           vertical: 15,
//                         ),
//                       ),
//                       child: Text(
//                         'START SHOPPING',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                           letterSpacing: 2,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else ...[
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       '${wishlistItems.length} Items',
//                       style: GoogleFonts.poppins(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     TextButton(
//                       onPressed: () {},
//                       child: Text(
//                         'Move All to Cart',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           color: AppColors.textDark,
//                           decoration: TextDecoration.underline,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SliverPadding(
//               padding: const EdgeInsets.all(20),
//               sliver: SliverGrid(
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: crossAxisCount,
//                   childAspectRatio: 0.65,
//                   crossAxisSpacing: 20,
//                   mainAxisSpacing: 20,
//                 ),
//                 delegate: SliverChildBuilderDelegate((context, index) {
//                   return Stack(
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => ProductDetailScreen(
//                                 product: wishlistItems[index],
//                               ),
//                             ),
//                           );
//                         },
//                         child: ProductCard(product: wishlistItems[index]),
//                       ),
//                       Positioned(
//                         top: 10,
//                         right: 10,
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             shape: BoxShape.circle,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.1),
//                                 blurRadius: 5,
//                               ),
//                             ],
//                           ),
//                           child: IconButton(
//                             icon: const Icon(Icons.favorite, color: Colors.red),
//                             onPressed: () {
//                               setState(() {
//                                 wishlistItems.removeAt(index);
//                               });
//                             },
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 }, childCount: wishlistItems.length),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
