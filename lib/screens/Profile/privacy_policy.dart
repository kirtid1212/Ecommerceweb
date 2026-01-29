import 'package:eco/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          'Privacy Policy',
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
                  'Your Privacy Matters',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'We value your trust and are committed to protecting your personal information.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textLight,
                  ),
                ),

                SizedBox(height: 30),

                _PolicySection(
                  title: '1. Information We Collect',
                  body:
                      'We collect personal details such as your name, email address, phone number, delivery address, and payment details when you place an order or use our services.',
                ),

                _PolicySection(
                  title: '2. How We Use Your Information',
                  body:
                      'Your information is used to process orders, deliver products, provide customer support, improve our services, and communicate important updates.',
                ),

                _PolicySection(
                  title: '3. Data Protection & Security',
                  body:
                      'We use secure technologies and follow industry best practices to protect your personal data from unauthorized access or misuse.',
                ),

                _PolicySection(
                  title: '4. Third-Party Services',
                  body:
                      'We may share limited information with trusted partners for payment processing, delivery, and customer service purposes only.',
                ),

                _PolicySection(
                  title: '5. Policy Updates',
                  body:
                      'This Privacy Policy may be updated from time to time. Continued use of our app indicates acceptance of the updated policy.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({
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
