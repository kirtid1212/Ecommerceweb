import 'package:eco/constants/app_colors.dart';
import 'package:eco/utils/nav_utils.dart';
import 'package:eco/widgets/custom_app_bar.dart';
import 'package:eco/widgets/shared_drawer.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const SharedDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CustomAppBar(
              onNavTap: (category) => NavUtils.onNavTap(context, category),
            ),
          ),

          // Hero Section
          SliverToBoxAdapter(
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'About Us',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 64,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Crafting Elegance Since 2020',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        color: Colors.white70,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Our Story Section
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 800;
                return Container(
                  padding: EdgeInsets.all(isDesktop ? 80 : 20),
                  color: Colors.white,
                  child: isDesktop
                      ? Row(
                          children: [
                            Expanded(child: _buildStoryText()),
                            const SizedBox(width: 60),
                            Expanded(child: _buildStoryImage()),
                          ],
                        )
                      : Column(
                          children: [
                            _buildStoryText(),
                            const SizedBox(height: 40),
                            _buildStoryImage(),
                          ],
                        ),
                );
              },
            ),
          ),

          // Values Section
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 800;
                return Container(
                  padding: EdgeInsets.all(isDesktop ? 80 : 30),
                  color: AppColors.secondary,
                  child: Column(
                    children: [
                      Text(
                        'Our Values',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: isDesktop ? 42 : 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 60),
                      Wrap(
                        spacing: 30,
                        runSpacing: 30,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildValueCard(
                            Icons.verified,
                            'Authenticity',
                            'Every piece is crafted with genuine materials and traditional techniques',
                          ),
                          _buildValueCard(
                            Icons.palette,
                            'Craftsmanship',
                            'We collaborate with skilled artisans to create masterpieces',
                          ),
                          _buildValueCard(
                            Icons.eco,
                            'Sustainability',
                            'Committed to ethical practices and sustainable fashion',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Team Section
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 800;
                return Container(
                  padding: EdgeInsets.all(isDesktop ? 80 : 30),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Text(
                        'Meet Our Team',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: isDesktop ? 42 : 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 60),
                      Wrap(
                        spacing: 40,
                        runSpacing: 40,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildTeamMember('Priya Sharma', 'Founder & CEO'),
                          _buildTeamMember('Anjali Patel', 'Creative Director'),
                          _buildTeamMember('Rahul Verma', 'Operations Head'),
                          _buildTeamMember('Meera Singh', 'Customer Relations'),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Mission Statement
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(80),
              color: AppColors.textDark,
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Our Mission',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Text(
                        'To empower women through fashion that celebrates Indian heritage while embracing contemporary style. We strive to create a platform where tradition meets innovation, quality meets affordability, and every customer feels valued.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          height: 1.8,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(IconData icon, String title, String description) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textLight,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMember(String name, String role) {
    return Column(
      children: [
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.cream,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, size: 80, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        Text(
          name,
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        Text(
          role,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textLight),
        ),
      ],
    );
  }

  Widget _buildStoryText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Story',
          style: GoogleFonts.playfairDisplay(
            fontSize: 42,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 30),
        Text(
          'Ethnic Elegance was born from a passion for preserving the rich heritage of Indian ethnic wear while embracing contemporary fashion. We believe that every woman deserves to feel beautiful and confident in attire that celebrates her culture and individuality.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            height: 1.8,
            color: AppColors.textLight,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Our journey began with a simple vision: to make authentic, high-quality ethnic wear accessible to women everywhere. Today, we work with skilled artisans across India to bring you exquisite collections that blend tradition with modern aesthetics.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            height: 1.8,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStoryImage() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(
        child: Icon(Icons.image, size: 100, color: Colors.grey),
      ),
    );
  }
}
