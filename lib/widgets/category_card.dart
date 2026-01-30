import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category.dart';
import '../constants/app_colors.dart';
import '../widgets/safe_image.dart';

class CategoryCard extends StatefulWidget {
  final Category category;

  const CategoryCard({super.key, required this.category});

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()..scale(_isHovered ? 1.05 : 1.0),
        child: Column(
          children: [
            /// Decorative icon
            // Container(
            //   width: 100,
            //   height: 100,
            //   decoration: BoxDecoration(
            //     border: Border.all(color: AppColors.accent, width: 2),
            //     shape: BoxShape.circle,
            //   ),
            //   child: const Icon(
            //     Icons.energy_savings_leaf_outlined,
            //     size: 28,
            //     color: AppColors.textDark,
            //   ),
            // ),

           // const SizedBox(height: 15),

            /// Category name
           

            const SizedBox(height: 6),

            /// Subtitle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              // decoration: BoxDecoration(
              //   border: Border.all(color: AppColors.textDark),
              // ),
              child: Text(
                widget.category.subtitle ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2,
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// Category Image (SAFE)
            Container(
              width: 200,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: SafeImage(
                url: widget.category.imageUrl,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height:10),
             Text(
              widget.category.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
