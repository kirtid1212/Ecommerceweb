import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../screens/shop_screen.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500,
      decoration: BoxDecoration(
        color: AppColors.background,
        image: DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1445205170230-053b83016050?w=600&h=500&fit=crop',
          ),
          alignment: Alignment.centerRight,
          fit: BoxFit.contain,
        ),
      ),
      child: Stack(
        children: [
          // Camera icons removed
          // Main content
          Padding(
            padding: const EdgeInsets.only(left: 80, top: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Elevate',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 72,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                Text(
                  'your style!',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 72,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'ELEVATE YOUR WEAR STYLE!',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    _buildButton('SHOP NOW', AppColors.accent, context), // Add onClick logic here
                    //const SizedBox(width: 20),
                    // _buildButton('SHOP NOW', AppColors.accent),
                  ],
                ),
              ],
            ),
          ),
          // Decorative flowers
          Positioned(
            left: 50,
            bottom: 40,
            child: Image.network(
              'https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=150&h=150&fit=crop',
              width: 150,
              errorBuilder: (context, error, stackTrace) {
                return Container(); // Hide if image not found
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, Color color, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ShopScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(0),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
