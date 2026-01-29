import 'package:eco/screens/Home/featured_collection_section.dart';
import 'package:eco/screens/Home/new_arrival.dart';
import 'package:eco/screens/Home/slider.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:eco/managers/wishlist_manager.dart';
import 'package:eco/Services/token_storage.dart';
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
        // Load cart and wishlist for authenticated users
        await CartManager().loadCart();
        await WishlistManager().loadWishlist();
      }
    } catch (e) {
      debugPrint('Error initializing user data: $e');
    }
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        CatalogApiService.getCategories(),
        CatalogApiService.getHomeProducts(section: 'featured'),
        CatalogApiService.getHomeProducts(section: 'new'), // Assuming 'new' section exists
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
        // Fallback or show error
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount =
        screenWidth > 1200 ? 4 : screenWidth > 800 ? 3 : 2;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: !isDesktop ? const SharedDrawer() : null,
      floatingActionButton: const FloatingCartButton(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          /// APP BAR
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) => NavUtils.onNavTap(context, category),
            ),
          ),

          /// HERO SECTION
          const SliverToBoxAdapter(
            child: HeroSection(),
          ),

          /// NAVIGATION CATEGORIES
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.cream,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _categories.isNotEmpty 
                  ? _categories.take(5).map((cat) => InkWell(
                      onTap: () => NavUtils.onNavTap(context, cat.name),
                      child: Text(
                        cat.name.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                        ),
                      ),
                    )).toList()
                  : DummyData.navItems.map((item) {
                      return InkWell(
                        onTap: () => NavUtils.onNavTap(context, item),
                        child: Text(
                          item,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1,
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
          ),

          /// SHOP BY CATEGORY
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Text(
                    'Shop By Category',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 30,
                    runSpacing: 30,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var category in (_categories.isNotEmpty ? _categories : DummyData.categories))
                        InkWell(
                          onTap: () =>
                              NavUtils.onNavTap(context, category),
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
              products: _featuredProducts.isNotEmpty ? _featuredProducts : DummyData.featuredProducts,
            ),
          ),

          /// NEW ARRIVALS (SEPARATE FILE)
          SliverToBoxAdapter(
            child: NewArrivalsSection(
              isDesktop: isDesktop,
              crossAxisCount: crossAxisCount,
              products: _newArrivals.isNotEmpty ? _newArrivals : DummyData.newArrivals,
            ),
          ),


          /// WHY CHOOSE US
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.all(isDesktop ? 60 : 30),
              color: Colors.white,
              child: Column(
                children: [
                  Text(
                    'Why Choose Us?',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isDesktop ? 42 : 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 50),
                  Wrap(
                    spacing: 30,
                    runSpacing: 30,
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
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: GoogleFonts.poppins(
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