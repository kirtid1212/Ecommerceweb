import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:eco/screens/product_details.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../data/dummy_data.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_app_bar.dart';
import '../models/product.dart';
import '../Services/catalog_api_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _searchResults = [];
  List<Product> _allProducts = [];
  bool _isSearching = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllProducts();
  }

  Future<void> _loadAllProducts() async {
    try {
      // Try to fetch from API first
      try {
        final apiProducts = await CatalogApiService.getProducts();
        setState(() {
          _allProducts = apiProducts;
          _searchResults = apiProducts;
          _isLoading = false;
        });
      } catch (e) {
        // Fallback to dummy data if API fails
        debugPrint('API fetch failed, using dummy data: $e');
        setState(() {
          _allProducts = [
            ...DummyData.featuredProducts,
            ...DummyData.newArrivals,
            ...DummyData.bestSellers,
            ...DummyData.springCollection,
          ];
          _searchResults = _allProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
      setState(() => _isLoading = false);
    }
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = _allProducts;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults = _allProducts.where((product) {
        final queryLower = query.toLowerCase();
        return product.name.toLowerCase().contains(queryLower) ||
            (product.category?.toLowerCase() ?? '').contains(queryLower) ||
            product.description.toLowerCase().contains(queryLower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 800
        ? 3
        : 2;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) => NavUtils.onNavTap(context, category),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Text(
                    _isSearching ? 'Search Results' : 'All Products',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_searchResults.isNotEmpty)
                    Text(
                      '${_searchResults.length} products found',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  const SizedBox(height: 30),
                  // Search Bar
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _performSearch,
                      style: GoogleFonts.poppins(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Search for sarees, lehengas, etc...',
                        hintStyle: GoogleFonts.poppins(
                          color: AppColors.textLight,
                        ),
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_searchResults.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    _searchController.text.isEmpty
                        ? 'No products available'
                        : 'No products found matching "${_searchController.text}"',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textLight,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailScreen(
                            product: _searchResults[index],
                          ),
                        ),
                      );
                    },
                    child: ProductCard(product: _searchResults[index]),
                  );
                }, childCount: _searchResults.length),
              ),
            ),
        ],
      ),
    );
  }
}
