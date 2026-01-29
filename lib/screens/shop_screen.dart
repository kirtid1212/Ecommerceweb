import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:eco/screens/product_details.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../Services/catalog_api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_app_bar.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String _selectedCategory = 'All';
  String _sortBy = 'Featured';
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  final List<String> _sortOptions = [
    'Featured',
    'Price: Low to High',
    'Price: High to Low',
    'Newest',
    'Name: A-Z',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        CatalogApiService.getCategories(),
        CatalogApiService.getProducts(),
      ]);

      setState(() {
        _categories = results[0] as List<Category>;
        _allProducts = results[1] as List<Product>;
        _isLoading = false;
      });
      _updateFilteredProducts();
    } catch (e) {
      debugPrint('Error loading shop data: $e');
      setState(() {
        _isLoading = false;
        // Fallback to dummy data if API fails
        _allProducts = DummyData.springCollection;
        _categories = DummyData.categories;
      });
      _updateFilteredProducts();
    }
  }

  void _updateFilteredProducts() {
    setState(() {
      // Filter by category
      if (_selectedCategory == 'All') {
        _filteredProducts = List.from(_allProducts);
      } else {
        _filteredProducts = _allProducts
            .where((product) =>
                (product.category?.toLowerCase() ?? '') ==
                _selectedCategory.toLowerCase())
            .toList();
      }

      // Sort products
      switch (_sortBy) {
        case 'Price: Low to High':
          _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'Price: High to Low':
          _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'Name: A-Z':
          _filteredProducts.sort((a, b) => a.name.compareTo(b.name));
          break;
        case 'Newest':
          // Reverse the list to show newest first
          _filteredProducts = _filteredProducts.reversed.toList();
          break;
        case 'Featured':
        default:
          // Keep default order
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 800
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) => NavUtils.onNavTap(context, category),
            ),
          ),

          // Filters and Sorting
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              color: Colors.white,
              child: screenWidth > 600
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shop All Products',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${_filteredProducts.length} products found',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _buildCategoryDropdown(
                              'Category',
                              _selectedCategory,
                              _categories,
                              (val) {
                                setState(() => _selectedCategory = val!);
                                _updateFilteredProducts();
                              },
                            ),
                            const SizedBox(width: 20),
                            _buildDropdown(
                              'Sort By',
                              _sortBy,
                              _sortOptions,
                              (val) {
                                setState(() => _sortBy = val!);
                                _updateFilteredProducts();
                              },
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shop All Products',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${_filteredProducts.length} products found',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textLight,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: _buildCategoryDropdown(
                                'Category',
                                _selectedCategory,
                                _categories,
                                (val) {
                                  setState(() => _selectedCategory = val!);
                                  _updateFilteredProducts();
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDropdown(
                                'Sort By',
                                _sortBy,
                                _sortOptions,
                                (val) {
                                  setState(() => _sortBy = val!);
                                  _updateFilteredProducts();
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),

          // Products Grid
          if (_filteredProducts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'No products found',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Try adjusting your filters',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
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
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              product: _filteredProducts[index],
                            ),
                          ),
                        );
                      },
                      child: ProductCard(
                        product: _filteredProducts[index],
                      ),
                    );
                  },
                  childCount: _filteredProducts.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.textLight),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButton<String>(
        value: value,
        underline: Container(),
        items: items.map((String item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildCategoryDropdown(
    String label,
    String value,
    List<Category> categories,
    Function(String?) onChanged,
  ) {
    final List<String> categoryNames = ['All', ...categories.map((c) => c.name)];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.textLight),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButton<String>(
        value: value,
        underline: Container(),
        items: categoryNames.map((String item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}











// import 'package:eco/utils/nav_utils.dart';
// import 'package:eco/widgets/shared_drawer.dart';
// import 'package:eco/screens/product_details.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../constants/app_colors.dart';
// import '../data/dummy_data.dart';
// import '../widgets/product_card.dart';
// import '../widgets/custom_app_bar.dart';

// class ShopScreen extends StatefulWidget {
//   const ShopScreen({super.key});

//   @override
//   State<ShopScreen> createState() => _ShopScreenState();
// }

// class _ShopScreenState extends State<ShopScreen> {
//   String _selectedCategory = 'All';
//   String _sortBy = 'Featured';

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
//           // Custom App Bar
//           SliverToBoxAdapter(
//             child: CustomAppBar(
//               onNavTap: (category) => NavUtils.onNavTap(context, category),
//             ),
//           ),

//           // Filters and Sorting
//           SliverToBoxAdapter(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
//               color: Colors.white,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Shop All Products',
//                     style: GoogleFonts.playfairDisplay(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       _buildDropdown('Category', _selectedCategory, (val) {
//                         setState(() => _selectedCategory = val!);
//                       }),
//                       const SizedBox(width: 20),
//                       _buildDropdown('Sort By', _sortBy, (val) {
//                         setState(() => _sortBy = val!);
//                       }),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // Products Grid
//           SliverPadding(
//             padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
//             sliver: SliverGrid(
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: crossAxisCount,
//                 childAspectRatio: 0.65,
//                 crossAxisSpacing: 20,
//                 mainAxisSpacing: 20,
//               ),
//               delegate: SliverChildBuilderDelegate((context, index) {
//                 return InkWell(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => ProductDetailScreen(
//                           product:
//                               DummyData.springCollection[index %
//                                   DummyData.springCollection.length],
//                         ),
//                       ),
//                     );
//                   },
//                   child: ProductCard(
//                     product:
//                         DummyData.springCollection[index %
//                             DummyData.springCollection.length],
//                   ),
//                 );
//               }, childCount: DummyData.springCollection.length),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDropdown(
//     String label,
//     String value,
//     Function(String?) onChanged,
//   ) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         border: Border.all(color: AppColors.textLight),
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: DropdownButton<String>(
//         value: value,
//         underline: Container(),
//         items: [value].map((String item) {
//           return DropdownMenuItem(
//             value: item,
//             child: Text(item, style: GoogleFonts.poppins(fontSize: 12)),
//           );
//         }).toList(),
//         onChanged: onChanged,
//       ),
//     );
//   }
// }
