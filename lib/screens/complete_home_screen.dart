import 'package:eco/screens/Home/featured_collection_section.dart';
import 'package:eco/screens/Home/new_arrival.dart';
import 'package:eco/screens/Home/slider.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:eco/managers/wishlist_manager.dart';
import 'package:eco/Services/token_storage.dart';
import 'package:eco/screens/Profile/help_center.dart';
import 'package:eco/screens/Profile/track_order.dart';
import 'package:eco/screens/shop_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../data/dummy_data.dart';
import '../utils/nav_utils.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/hero_section.dart';
import '../widgets/category_card.dart';
import '../widgets/shared_drawer.dart';
import '../widgets/floating_cart_button.dart';
import '../screens/footer.dart';
import '../models/category.dart' as model;
import '../models/product.dart' as model;
import '../Services/catalog_api_service.dart';
import '../widgets/login.dart' as login;
import '../widgets/signup.dart' as signup;
import '../screens/profile_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/buy/orderplacedscreen.dart';
import '../screens/card_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  List<model.Category> _categories = [];
  List<model.Product> _featuredProducts = [];
  List<model.Product> _newArrivals = [];
  bool _isLoading = true;
  String _userName = '';
  bool _isLoggedIn = false;
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null) {
        _isLoggedIn = true;
        // Load cart and wishlist for authenticated users
        await CartManager().loadCart();
        await WishlistManager().loadWishlist();
        // TODO: Fetch user name from API/local storage
        setState(() {
          _userName = 'User'; // Replace with actual user name
        });
      } else {
        setState(() {
          _isLoggedIn = false;
        });
      }
    } catch (e) {
      debugPrint('Error initializing user data: $e');
      setState(() {
        _isLoggedIn = false;
      });
    }
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        CatalogApiService.getCategories(),
        CatalogApiService.getHomeProducts(section: 'featured'),
        CatalogApiService.getHomeProducts(section: 'new'),
      ]);

      setState(() {
        _categories = results[0] as List<model.Category>;
        _featuredProducts = results[1] as List<model.Product>;
        _newArrivals = results[2] as List<model.Product>;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading home data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleLogout() {
    // TODO: Implement logout logic
    setState(() {
      _isLoggedIn = false;
      _userName = '';
    });
  }

  void _showLoginDialog(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const login.LoginScreen()),
    );
    _initializeUserData();
  }

  void _showSignupDialog(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const signup.SignupScreen()),
    );
    _initializeUserData();
  }

  void _handleSearch(String query) {
    // TODO: Implement search functionality
    debugPrint('Search query: $query');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final crossAxisCount = screenWidth > 1200
              ? 4
              : screenWidth > 800
                  ? 3
                  : screenWidth > 600
                      ? 2
                      : 1;
          final isDesktop = screenWidth > 800;
          final isMobile = screenWidth <= 600;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              /// CUSTOM APP BAR WITH LOGO, SEARCH, PROFILE, CART
              SliverToBoxAdapter(
                child: _buildCustomAppBar(
                  context,
                  isDesktop: isDesktop,
                  isMobile: isMobile,
                ),
              ),

              /// HERO SECTION
              const SliverToBoxAdapter(
                child: HeroSection(),
              ),

              

              /// SHOP BY CATEGORY
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Column(
                    children: [
                      Text(
                        'Shop By Category',
                        style: GoogleFonts.playfairDisplay(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        letterSpacing: 1,
                      ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 30,
                        runSpacing: 30,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var category in (_categories.isNotEmpty
                              ? _categories.where((cat) => !['SAREES', 'LEHENGA', 'KURTIS', 'JEWELLERY'].contains(cat.name.toUpperCase()))
                              : DummyData.categories.where((cat) => !['SAREES', 'LEHENGA', 'KURTIS', 'JEWELLERY'].contains(cat.name.toUpperCase()))))
                            InkWell(
                              onTap: () => NavUtils.onNavTap(context, category),
                              child: CategoryCard(category: category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// SLIDER (SEPARATE FILE)
              SliverToBoxAdapter(
                child: HomeSlider(isDesktop: isDesktop),
              ),

              /// FEATURED COLLECTION (SEPARATE FILE)
              SliverToBoxAdapter(
                child: FeaturedCollectionSection(
                  isDesktop: isDesktop,
                  crossAxisCount: crossAxisCount,
                  products: _featuredProducts.isNotEmpty
                      ? _featuredProducts
                      : DummyData.featuredProducts,
                ),
              ),

              /// NEW ARRIVALS (SEPARATE FILE)
              SliverToBoxAdapter(
                child: NewArrivalsSection(
                  isDesktop: isDesktop,
                  crossAxisCount: crossAxisCount,
                  products: _newArrivals.isNotEmpty
                      ? _newArrivals
                      : DummyData.newArrivals,
                ),
              ),

              /// WHY CHOOSE US
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.all(isDesktop ? 60 : isMobile ? 20 : 30),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Text(
                        'Why Choose Us?',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: isDesktop ? 42 : isMobile ? 28 : 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: isMobile ? 30 : 50),
                      Wrap(
                        spacing: isMobile ? 20 : 30,
                        runSpacing: isMobile ? 20 : 30,
                        alignment: WrapAlignment.center,
                        children: const [
                          _WhyCard(
                            icon: Icons.verified,
                            title: 'Authentic Products',
                            desc: '100% genuine ethnic wear',
                          ),
                          _WhyCard(
                            icon: Icons.local_shipping,
                            title: 'Free Shipping',
                            desc: 'On orders above ₹999',
                          ),
                          _WhyCard(
                            icon: Icons.support_agent,
                            title: '24/7 Support',
                            desc: 'Always here to help',
                          ),
                          _WhyCard(
                            icon: Icons.currency_rupee,
                            title: 'Easy Returns',
                            desc: '7-day return policy',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// FOOTER (SEPARATE FILE)
              SliverToBoxAdapter(
                child: AppFooter(isDesktop: isDesktop),
              ),
            ],
          );
        },
      ),
    );
  }

  /// CUSTOM APP BAR WITH LOGO, SEARCH, PROFILE, AND CART
  Widget _buildCustomAppBar(
    BuildContext context, {
    required bool isDesktop,
    required bool isMobile,
  }) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : isDesktop ? 40 : 24,
        vertical: isMobile ? 12 : 20,
      ),
      child: isMobile
          ? Column(
              children: [
                // First Row: Logo and Cart Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo / Brand Name
                    Text(
                      'Ethnic Elegance',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 1,
                      ),
                    ),
                    // Cart Button
                    _buildCartButton(isMobile: true),
                  ],
                ),
                const SizedBox(height: 12),
                // Second Row: Search Field
                _buildSearchField(isMobile: true),
                const SizedBox(height: 12),
                // Third Row: Profile Dropdown
                _buildProfileSection(isMobile: true),
              ],
            )
          : Row(
              children: [
                // Logo / Brand Name
                Text(
                  'Ethnic Elegance',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 40),
                // Search Field (Expanded)
                Expanded(
                  child: _buildSearchField(isMobile: false),
                ),
                const SizedBox(width: 30),
                // Profile Dropdown
                _buildProfileSection(isMobile: false),
                const SizedBox(width: 20),
                // Cart Button
                _buildCartButton(isMobile: false),
              ],
            ),
    );
  }

  /// BUILD SEARCH FIELD
  Widget _buildSearchField({required bool isMobile}) {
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
        controller: _searchController,
        onChanged: _handleSearch,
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

  /// BUILD PROFILE SECTION WITH DROPDOWN
  Widget _buildProfileSection({required bool isMobile}) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'profile':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
            break;
          case 'orders':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OrderPlacedScreen()),
            );
            break;
          case 'wishlist':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const WishlistScreen()),
            );
            break;
          case 'addresses':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()), // Assuming addresses are in profile
            );
            break;
          case 'notifications':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
            break;
          case 'logout':
            _handleLogout();
            break;
          case 'login':
            _showLoginDialog(context);
            break;
          case 'signup':
            _showSignupDialog(context);
            break;
          case 'help':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HelpCenterScreen()),
            );
            break;
          case 'track_order':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TrackOrderScreen()),
            );
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        if (_isLoggedIn) {
          return [
            PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'My Profile',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'orders',
              child: Row(
                children: [
                  Icon(Icons.shopping_bag, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Orders',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'wishlist',
              child: Row(
                children: [
                  Icon(Icons.favorite, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Wishlist',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'notifications',
              child: Row(
                children: [
                  Icon(Icons.notifications, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Notifications',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
      
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ];
        } else {
          return [
            PopupMenuItem<String>(
              value: 'login',
              child: Row(
                children: [
                  Icon(Icons.login, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Login',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'signup',
              child: Row(
                children: [
                  Icon(Icons.person_add, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Sign Up',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'help',
              child: Row(
                children: [
                  Icon(Icons.help, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Help',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'track_order',
              child: Row(
                children: [
                  Icon(Icons.track_changes, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Track Order',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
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
              _isLoggedIn ? _userName : 'Login',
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

  /// BUILD CART BUTTON
  Widget _buildCartButton({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: _isLoggedIn ? AppColors.primary : Colors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        onTap: _isLoggedIn ? () {
          // Navigate to cart page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartScreen()),
          );
        } : null,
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

/// WHY CHOOSE US CARD
class _WhyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _WhyCard({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColors.cream,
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
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: AppColors.textDark),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: AppColors.textLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}