import 'package:eco/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class WhyChooseUsSection extends StatelessWidget {
  final bool isMobile;

  const WhyChooseUsSection({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 60,
        vertical: isMobile ? 30 : 60,
      ),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            'Why Choose Us?',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 26 : 38,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 40),

          /// ONE LINE ON DESKTOP, WRAPS ON MOBILE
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
                desc: 'Orders above ₹999',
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
    );
  }
}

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
    return InkWell(
      onTap: () {}, // clickable
      child: Container(
        width: 240, // fixed width = one line on desktop
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
