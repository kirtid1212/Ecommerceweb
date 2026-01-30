import 'package:eco/constants/app_colors.dart';
import 'package:eco/screens/product_details.dart';
import 'package:eco/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/product.dart' as model;

class NewArrivalsSection extends StatelessWidget {
  final bool isDesktop;
  final int crossAxisCount;
  final List<model.Product> products;

  const NewArrivalsSection({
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
          color: AppColors.secondary,
          child: Column(
            children: [
              Text(
                'New Arrivals',
                style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textLight,
                        letterSpacing: 1,
                      ),
              ),
              const SizedBox(height: 10),
              Text(
                'LATEST TRENDS IN ETHNIC WEAR',
                style: GoogleFonts.playfairDisplay(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textLight,
                        letterSpacing: 1,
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
          crossAxisSpacing: 24,
          mainAxisSpacing: 32,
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
