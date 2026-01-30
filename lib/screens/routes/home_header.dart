import 'package:eco/constants/app_colors.dart';
import 'package:eco/screens/Profile/help_center.dart';
import 'package:eco/screens/Profile/track_order.dart';
import 'package:eco/screens/buy/orderplacedscreen.dart';
import 'package:eco/screens/card_screen.dart';
import 'package:eco/screens/notifications_screen.dart';
import 'package:eco/screens/profile_screen.dart';
import 'package:eco/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class HomeHeader extends StatelessWidget {
  final bool isDesktop;
  final bool isMobile;
  final bool isLoggedIn;
  final String userName;
  final TextEditingController searchController;

  final VoidCallback onLogout;
  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final ValueChanged<String> onSearch;

  const HomeHeader({
    super.key,
    required this.isDesktop,
    required this.isMobile,
    required this.isLoggedIn,
    required this.userName,
    required this.searchController,
    required this.onLogout,
    required this.onLogin,
    required this.onSignup,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : isDesktop ? 40 : 24,
        vertical: isMobile ? 12 : 20,
      ),
      child: isMobile
          ? Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLogo(),
                    _buildCartButton(context, isMobile),
                  ],
                ),
                const SizedBox(height: 12),
                _buildSearchField(isMobile),
                const SizedBox(height: 12),
                _buildProfileSection(context, isMobile),
              ],
            )
          : Row(
              children: [
                _buildLogo(),
                const SizedBox(width: 40),
                Expanded(child: _buildSearchField(isMobile)),
                const SizedBox(width: 30),
                _buildProfileSection(context, isMobile),
                const SizedBox(width: 20),
                _buildCartButton(context, isMobile),
              ],
            ),
    );
  }

  /// LOGO
  Widget _buildLogo() {
    return Text(
      'Ethnic Elegance',
      style: GoogleFonts.playfairDisplay(
        fontSize: isMobile ? 22 : 28,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        letterSpacing: isMobile ? 1 : 1.2,
      ),
    );
  }

  /// SEARCH FIELD
  Widget _buildSearchField(bool isMobile) {
    return Container(
      height: isMobile ? 44 : 48,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: onSearch,
        style: GoogleFonts.montserrat(
          fontSize: isMobile ? 12 : 14,
          color: AppColors.textDark,
        ),
        decoration: InputDecoration(
          hintText: 'Search for products and more...',
          hintStyle: GoogleFonts.montserrat(
            fontSize: isMobile ? 12 : 13,
            color: AppColors.textLight,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.primary,
            size: isMobile ? 20 : 22,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isMobile ? 10 : 12,
            vertical: isMobile ? 10 : 12,
          ),
        ),
      ),
    );
  }

  /// PROFILE DROPDOWN
  Widget _buildProfileSection(BuildContext context, bool isMobile) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'profile':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
            break;
          case 'orders':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrderPlacedScreen()),
            );
            break;
          case 'wishlist':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WishlistScreen()),
            );
            break;
          case 'notifications':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            );
            break;
          case 'logout':
            onLogout();
            break;
          case 'login':
            onLogin();
            break;
          case 'signup':
            onSignup();
            break;
          case 'help':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
            );
            break;
          case 'track_order':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TrackOrderScreen()),
            );
            break;
        }
      },
      itemBuilder: (context) {
        if (isLoggedIn) {
          return [
            _menuItem(Icons.person, 'My Profile'),
            _menuItem(Icons.shopping_bag, 'Orders'),
            _menuItem(Icons.favorite, 'Wishlist'),
            _menuItem(Icons.notifications, 'Notifications'),
            const PopupMenuDivider(),
            _menuItem(Icons.logout, 'Logout', isLogout: true),
          ];
        } else {
          return [
            _menuItem(Icons.login, 'Login'),
            _menuItem(Icons.person_add, 'Sign Up'),
            _menuItem(Icons.help, 'Help'),
            _menuItem(Icons.track_changes, 'Track Order'),
          ];
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 16,
          vertical: isMobile ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_outline,
              color: AppColors.primary,
              size: isMobile ? 20 : 22,
            ),
            const SizedBox(width: 8),
            Text(
              isLoggedIn ? userName : 'Login',
              style: GoogleFonts.montserrat(
                fontSize: isMobile ? 12 : 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: AppColors.primary,
              size: isMobile ? 18 : 20,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    IconData icon,
    String text, {
    bool isLogout = false,
  }) {
    return PopupMenuItem<String>(
      value: text.toLowerCase().replaceAll(' ', '_'),
      child: Row(
        children: [
          Icon(
            icon,
            color: isLogout ? Colors.red : AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: isLogout ? Colors.red : AppColors.textDark,
              fontWeight: isLogout ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  /// CART BUTTON
  Widget _buildCartButton(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: isLoggedIn ? AppColors.primary : Colors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        onTap: isLoggedIn
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              }
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              color: Colors.white,
              size: isMobile ? 18 : 20,
            ),
            const SizedBox(width: 6),
            Text(
              'Cart',
              style: GoogleFonts.montserrat(
                fontSize: isMobile ? 12 : 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
