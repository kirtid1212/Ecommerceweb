import 'package:eco/Services/catalog_api_service.dart';
import 'package:eco/models/product.dart' as model;
import 'package:eco/constants/app_colors.dart';
import 'package:eco/screens/product_details.dart';
import 'package:eco/widgets/custom_app_bar.dart';
import 'package:eco/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/shared_drawer.dart';
import '../../widgets/floating_cart_button.dart';

class SareesScreen extends StatefulWidget {
  final String? categoryId;
  const SareesScreen({super.key, this.categoryId});

  @override
  State<SareesScreen> createState() => _SareesScreenState();
}

class _SareesScreenState extends State<SareesScreen> {
  //String selectedFilter = 'All';
  String selectedSort = 'Newest';
  List<model.Product> _products = [];
  bool _isLoading = true;
  String? _categoryId;

  // final List<String> filters = [
  //   'All',
  //   'Silk',
  //   'Cotton',
  //   'Georgette',
  //   'Banarasi',
  //   'Designer',
  // ];
  // final List<String> sortOptions = [
  //   'Featured',
  //   'Price: Low to High',
  //   'Price: High to Low',
  //   'Newest',
  // ];

  @override
  void initState() {
    super.initState();
    _categoryId = widget.categoryId;
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      if (_categoryId == null) {
        // Find categoryId for "Sarees"
        final categories = await CatalogApiService.getCategories();
        final sareeCat = categories.firstWhere(
          (c) => c.name.toLowerCase() == 'sarees' || c.name.toLowerCase() == 'saree',
          orElse: () => categories.isNotEmpty ? categories.first : throw Exception('No categories found'),
        );
        _categoryId = sareeCat.id;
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
      debugPrint('Error fetching sarees: $e');
      setState(() => _isLoading = false);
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
      floatingActionButton: const FloatingCartButton(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) => NavUtils.onNavTap(context, category),
            ),
          ),

          // Breadcrumb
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
                  Text(
                    ' / ',
                    style: GoogleFonts.poppins(color: AppColors.textLight),
                  ),
                  Text(
                    'Sarees',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hero Banner
          SliverToBoxAdapter(
            child: Container(
              height: 300,
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'SAREES',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 56,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'TIMELESS ELEGANCE IN EVERY DRAPE',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white70,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),








          // // Filter and Sort Bar
          // SliverToBoxAdapter(
          //   child: Container(
          //     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          //     color: Colors.white,
          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //       children: [
          //         // Filters
          //         Expanded(
          //           child: Wrap(
          //             spacing: 10,
          //             runSpacing: 10,
          //             children: filters.map((filter) {
          //               return FilterChip(
          //                 label: Text(filter),
          //                 selected: selectedFilter == filter,
          //                 onSelected: (selected) {
          //                   setState(() {
          //                     selectedFilter = filter;
          //                   });
          //                   // Filter logic could be added here if API supports it
          //                 },
          //                 backgroundColor: AppColors.cream,
          //                 selectedColor: AppColors.primary,
          //                 labelStyle: GoogleFonts.poppins(
          //                   fontSize: 13,
          //                   color: selectedFilter == filter
          //                       ? Colors.white
          //                       : AppColors.textDark,
          //                 ),
          //               );
          //             }).toList(),
          //           ),
          //         ),

          //         // Sort Dropdown
          //         Row(
          //           children: [
          //             Text(
          //               'Sort by: ',
          //               style: GoogleFonts.poppins(fontSize: 14),
          //             ),
          //             DropdownButton<String>(
          //               value: selectedSort,
          //               underline: Container(),
          //               items: sortOptions.map((option) {
          //                 return DropdownMenuItem(
          //                   value: option,
          //                   child: Text(
          //                     option,
          //                     style: GoogleFonts.poppins(fontSize: 14),
          //                   ),
          //                 );
          //               }).toList(),
          //               onChanged: (value) {
          //                 setState(() {
          //                   selectedSort = value!;
          //                 });
          //                 _fetchProducts();
          //               },
          //             ),
          //           ],
          //         ),
          //       ],
          //     ),
          //   ),
          // ),

          // const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Products Grid
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_products.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  'No sarees found in this category.',
                  style: GoogleFonts.poppins(fontSize: 18),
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
                  final product = _products[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailScreen(product: product),
                        ),
                      );
                    },
                    child: ProductCard(product: product),
                  );
                }, childCount: _products.length),
              ),
            ),

          // Pagination
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {},
                  ),
                  ...List.generate(5, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      child: TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          backgroundColor: index == 0
                              ? AppColors.primary
                              : AppColors.cream,
                          minimumSize: const Size(40, 40),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.poppins(
                            color: index == 0
                                ? Colors.white
                                : AppColors.textDark,
                          ),
                        ),
                      ),
                    );
                  }),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
