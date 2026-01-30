import 'package:eco/constants/app_colors.dart';
import 'package:eco/screens/product_details.dart';
import 'package:eco/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart' as model;

class FeaturedCollectionSection extends StatefulWidget {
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
  State<FeaturedCollectionSection> createState() =>
      _FeaturedCollectionSectionState();
}

class _FeaturedCollectionSectionState
    extends State<FeaturedCollectionSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFAFAFA),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: widget.isDesktop ? 40 : 16,
              vertical: 40,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: widget.isDesktop ? 40 : 16,
              vertical: 40,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _header(),
                const SizedBox(height: 30),
                _grid(context, widget.products),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Column(
      children: [
        Text(
          'Featured Collection',
          style: GoogleFonts.playfairDisplay(
            fontSize: widget.isDesktop ? 26 : 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textLight,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'HANDPICKED DESIGNS FOR YOU',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textLight,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _grid(BuildContext context, List<model.Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        childAspectRatio: widget.isDesktop ? 0.68 : 0.65,
        crossAxisSpacing: widget.isDesktop ? 24 : 16,
        mainAxisSpacing: widget.isDesktop ? 24 : 16,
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
          child: SizedBox(
            height: widget.isDesktop ? 420 : 360, // ✅ fixed item height
            child: ProductCard(product: products[index]),
          ),
        );
      },
    );
  }
}
