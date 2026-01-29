import 'package:eco/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';//import '../constants/app_colors.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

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
          'Help Center',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: isWide ? 500 : double.infinity,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _searchBar(),
                const SizedBox(height: 25),

                _sectionTitle('Quick Help'),
                const SizedBox(height: 12),
                _quickHelpGrid(),

                const SizedBox(height: 30),
                _sectionTitle('Frequently Asked Questions'),
                const SizedBox(height: 12),
                _faqItem(
                  'How can I track my order?',
                  'Go to Profile → Orders → Track Order to see real-time updates.',
                ),
                _faqItem(
                  'What payment methods are supported?',
                  'We support Card, UPI, Google Pay, and PayPal.',
                ),
                _faqItem(
                  'Can I return or exchange products?',
                  'Returns depend on the product category and seller policy.',
                ),

                const SizedBox(height: 30),
                _sectionTitle('Need More Help?'),
                const SizedBox(height: 12),
                _contactOptions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= SEARCH =================
  Widget _searchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search help topics...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: AppColors.cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ================= SECTION TITLE =================
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    );
  }

  // ================= QUICK HELP GRID =================
  Widget _quickHelpGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _quickHelpCard(Icons.local_shipping, 'Order Issues'),
        _quickHelpCard(Icons.payment, 'Payment Issues'),
        _quickHelpCard(Icons.swap_horiz, 'Returns'),
        _quickHelpCard(Icons.person, 'Account Help'),
      ],
    );
  }

  Widget _quickHelpCard(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.accent,
            child: Icon(icon, color: AppColors.textDark),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ================= FAQ ITEM =================
  Widget _faqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              answer,
              style: const TextStyle(color: AppColors.textLight),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CONTACT OPTIONS =================
  Widget _contactOptions() {
    return Row(
      children: [
        Expanded(
          child: _contactCard(Icons.call, 'Call Us', 'call'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _contactCard(Icons.email, 'Email Us', 'email'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _contactCard(Icons.chat, 'Chat', 'whatsapp'),
        ),
      ],
    );
  }

  Widget _contactCard(IconData icon, String title, String type) {
    return GestureDetector(
      onTap: () {
        _launchContact(type);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.buttonGold,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.black),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchContact(String type) async {
    try {
      if (type == 'call') {
        final Uri phoneUri = Uri(scheme: 'tel', path: '+919699060204'); // Replace with actual phone number
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
        }
      } else if (type == 'email') {
        final Uri emailUri = Uri(
          scheme: 'mailto',
          path: 'rutujahinge999@gmail.com.com', // Replace with actual email
        );
        if (await canLaunchUrl(emailUri)) {
          await launchUrl(emailUri);
        }
      } else if (type == 'whatsapp') {
        final String phoneNumber = '+919699060204'; // Replace with actual WhatsApp number
        final Uri whatsappUri = Uri.parse('https://wa.me/$phoneNumber');
        if (await canLaunchUrl(whatsappUri)) {
          await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      debugPrint('Error launching contact: $e');
    }
  }
}