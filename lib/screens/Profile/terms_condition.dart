import 'package:eco/constants/app_colors.dart';
import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: isWide ? 650 : double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white, // ✅ white container
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Terms of Use',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'By accessing or using this application, you agree to be bound by the following terms and conditions.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textLight,
                  ),
                ),

                SizedBox(height: 30),

                _TermsSection(
                  title: '1. User Responsibilities',
                  body:
                      'Users must provide accurate information and must not misuse the platform or violate any applicable laws.',
                ),

                _TermsSection(
                  title: '2. Orders & Payments',
                  body:
                      'All orders are subject to availability. Payments must be completed using the supported payment methods.',
                ),

                _TermsSection(
                  title: '3. Shipping & Delivery',
                  body:
                      'Delivery timelines may vary based on location and product availability.',
                ),

                _TermsSection(
                  title: '4. Returns & Refunds',
                  body:
                      'Returns and refunds are governed by product-specific policies and eligibility conditions.',
                ),

                _TermsSection(
                  title: '5. Intellectual Property',
                  body:
                      'All content, images, designs, and trademarks belong to Ethnic Elegance and may not be used without permission.',
                ),

                _TermsSection(
                  title: '6. Account Termination',
                  body:
                      'We reserve the right to suspend or terminate user accounts that violate these terms.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final String title;
  final String body;

  const _TermsSection({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}