import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../data/dummy_data.dart';
import '../screens/card_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/contact.dart';
import '../screens/search_screen.dart';
import '../screens/notifications_screen.dart';
import '../managers/cart_manager.dart';
import '../managers/wishlist_manager.dart';
import '../models/cart_models.dart';
import '../models/product.dart';

class CustomAppBar extends StatelessWidget {
  final Function(String)? onNavTap;
  const CustomAppBar({super.key, this.onNavTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 800;

        // ================= MOBILE =================
        if (!isDesktop) {
          return Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                    ),
                    Expanded(
                      child: Text(
                        'ETHNIC ELEGANCE',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _buildBadgedIconButton(context, Icons.shopping_bag_outlined, 'cart', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildIconButton(context, Icons.search, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SearchScreen(),
                        ),
                      );
                    }),
                    _buildIconButton(context, Icons.person_outline, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    }),
                    _buildBadgedIconButton(context, Icons.favorite_border, 'wishlist', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WishlistScreen(),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          );
        }

        // ================= DESKTOP =================
        return Container(
          color: AppColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          child: Column(
            children: [
              // 🔹 TOP NAV BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Navigation Items
                  ...DummyData.navItems.map(
                    (item) => _buildNavItem(context, item),
                  ),

                  const SizedBox(width: 20),

                  // Icons (Search & Notification moved HERE)
                  _buildIconButton(context, Icons.phone, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ContactUsScreen(),
                      ),
                    );
                  }),
                  _buildBadgedIconButton(context, Icons.shopping_bag_outlined, 'cart', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  }),
                  _buildIconButton(context, Icons.person_outline, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  }),
                  _buildBadgedIconButton(context, Icons.favorite_border, 'wishlist', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WishlistScreen(),
                      ),
                    );
                  }),
                  _buildIconButton(context, Icons.search, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  }),
                  _buildIconButton(context, Icons.notifications_outlined, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  }),
                ],
              ),

              const SizedBox(height: 20),

              // 🔹 TITLE ROW (icons removed from here)
              Row(
                children: [
                  Text(
                    'ETHNIC ELEGANCE',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: InkWell(
        onTap: onNavTap != null ? () => onNavTap!(text) : () {},
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildBadgedIconButton(
    BuildContext context,
    IconData icon,
    String type,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        onTap: onPressed,
        child: Stack(
          children: [
            Icon(icon, size: 20),
            if (type == 'cart')
              ValueListenableBuilder<Cart?>(
                valueListenable: CartManager().cartNotifier,
                builder: (context, cart, child) {
                  final count = cart?.items.fold<int>(0, (sum, item) => sum + item.quantity) ?? 0;
                  if (count == 0) return const SizedBox.shrink();
                  return Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.buttonGold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        '$count',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              )
              else if (type == 'wishlist')
              ValueListenableBuilder<List<Product>>(
                valueListenable: WishlistManager().wishlistNotifier,
                builder: (context, wishlist, child) {
                  if (wishlist.isEmpty) return const SizedBox.shrink();
                  return Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.buttonGold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        '${wishlist.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(onTap: onPressed, child: Icon(icon, size: 20)),
    );
  }
}
