import 'package:eco/screens/Home/featured_collection_section.dart';
import 'package:eco/screens/Home/new_arrival.dart';
import 'package:eco/screens/Home/slider.dart';
import 'package:eco/managers/cart_manager.dart';
import 'package:eco/managers/wishlist_manager.dart';
import 'package:eco/Services/token_storage.dart';
import 'package:eco/screens/Profile/help_center.dart';
import 'package:eco/screens/Profile/track_order.dart';
import 'package:eco/screens/footer.dart';
import 'package:eco/screens/routes/home_header.dart';
import 'package:eco/screens/routes/why_choose_us.dart';
import 'package:eco/screens/shop_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../data/dummy_data.dart';
import '../../utils/nav_utils.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/hero_section.dart';
import '../../widgets/category_card.dart';
import '../../widgets/shared_drawer.dart';
import '../../widgets/floating_cart_button.dart';
import '../../models/category.dart' as model;
import '../../models/product.dart' as model;
import '../../Services/catalog_api_service.dart';
import '../../widgets/login.dart' as login;
import '../../widgets/signup.dart' as signup;
import '../../screens/profile_screen.dart';
import '../../screens/wishlist_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/buy/orderplacedscreen.dart';
import '../../screens/card_screen.dart';
import '../../screens/product_details.dart';
import '../../widgets/product_card.dart';

class LehengaScreen extends StatefulWidget {
  final String? categoryId;
  const LehengaScreen({super.key, this.categoryId});

  @override
  State<LehengaScreen> createState() => _LehengaScreenState();
}

class _LehengaScreenState extends State<LehengaScreen> {
  final ScrollController _scrollController = ScrollController();

  List<model.Category> _categories = [];
  List<model.Product> _featuredProducts = [];
  List<model.Product> _newArrivals = [];
  List<model.Product> _products = [];

  bool _isLoading = true;
  bool _isLoggedIn = false;
  String _userName = '';

  String selectedSort = 'Newest';
  String? _categoryId;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _categoryId = widget.categoryId;
    _loadData();
    _initializeUserData();
    _fetchProducts();
  }

  Future<void> _initializeUserData() async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null) {
        _isLoggedIn = true;
        await CartManager().loadCart();
        await WishlistManager().loadWishlist();
        setState(() {
          _userName = 'User';
        });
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
        CatalogApiService.getHomeProducts(section: 'new'),
      ]);

      setState(() {
        _categories = results[0] as List<model.Category>;
        _featuredProducts = results[1] as List<model.Product>;
        _newArrivals = results[2] as List<model.Product>;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      if (_categoryId == null) {
        final categories = await CatalogApiService.getCategories();
        final cat = categories.firstWhere(
          (c) => c.name.toLowerCase().contains('lehenga'),
        );
        _categoryId = cat.id;
      }

      final products = await CatalogApiService.getProducts(
        categoryId: _categoryId,
        sort: selectedSort.toLowerCase().replaceAll(' ', '_'),
      );

      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching lehenga products: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;
    final isMobile = screenWidth <= 600;

    final crossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 800
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      floatingActionButton: const FloatingCartButton(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [

          /// 🔹 HOME HEADER (NEW)
          // SliverToBoxAdapter(
          //   child: HomeHeader(
          //     isMobile: isMobile,
          //     isLoggedIn: _isLoggedIn,
          //     userName: _userName,
          //     onSearch: (v) {},
          //     onCartTap: () {
          //       Navigator.push(
          //         context,
          //         MaterialPageRoute(builder: (_) => const CartScreen()),
          //       );
          //     },
          //     onProfileTap: () {},
          //   ),
          // ),

          /// 🔹 EXISTING CUSTOM APP BAR (UNCHANGED)
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) =>
                  NavUtils.onNavTap(context, category),
            ),
          ),

          /// BREADCRUMB
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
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
                  Text(' / ',
                      style: GoogleFonts.poppins(
                        color: AppColors.textLight,
                      )),
                  Text(
                    'Lehengas',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),

          /// PRODUCTS GRID
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverPadding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = _products[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                      child: ProductCard(product: product),
                    );
                  },
                  childCount: _products.length,
                ),
              ),
            ),

          /// 🔹 WHY CHOOSE US (NEW)
          SliverToBoxAdapter(
            child: WhyChooseUsSection(isMobile: isMobile),
          ),

          /// 🔹 FOOTER (NEW)
          SliverToBoxAdapter(
            child: AppFooter(isDesktop: isDesktop),
          ),
        ],
      ),
    );
  }
}