import 'package:eco/constants/app_colors.dart';
import 'package:eco/screens/product_details.dart';
import 'package:eco/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
//import '../constants/app_colors.dart';
import '../../models/product.dart' as model;

class FeaturedCollectionSection extends StatelessWidget {
  final bool isDesktop;
  final int crossAxisCount;
  final List<model.Product> products;

  const FeaturedCollectionSection({
    super.key,
    required this.isDesktop,
    required this.crossAxisCount,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 40),
          //color: Colors.white,
          child: Column(
            children: [
              Text(
                'Featured Collection',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isDesktop ? 42 : 32,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'HANDPICKED DESIGNS FOR YOU',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  letterSpacing: 2,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
        _grid(context, products),
      ],
    );
  }

  Widget _grid(BuildContext context, List products) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40 : 20,
        vertical: 20,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: 0.65,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailScreen(product: products[index]),
                ),
              );
            },
            child: ProductCard(product: products[index]),
          );
        },
      ),
    );
  }
}
