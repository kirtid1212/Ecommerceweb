import 'package:eco/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class AppFooter extends StatelessWidget {
  final bool isDesktop;

  const AppFooter({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.textDark,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 20,
        vertical: 30,
      ),
      child: isDesktop ? _desktopFooter() : _mobileFooter(),
    );
  }

  /// DESKTOP → ONE LINE
  Widget _desktopFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _brand(),
        _links(),
        _copyright(),
      ],
    );
  }

  /// MOBILE → STACKED
  Widget _mobileFooter() {
    return Column(
      children: [
        _brand(),
        const SizedBox(height: 16),
        _links(),
        const SizedBox(height: 16),
        _copyright(),
      ],
    );
  }

  Widget _brand() {
    return Text(
      'Ethnic Elegance',
      style: GoogleFonts.playfairDisplay(
        fontSize: 22,
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _links() {
    return Wrap(
      spacing: 20,
      alignment: WrapAlignment.center,
      children: [
        _footerLink('About'),
        _footerLink('Contact'),
        _footerLink('Privacy'),
        _footerLink('Terms'),
      ],
    );
  }

  Widget _footerLink(String text) {
    return InkWell(
      onTap: () {}, // clickable
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontSize: 13,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _copyright() {
    return Text(
      '© 2026 Ethnic Elegance',
      style: GoogleFonts.montserrat(
        fontSize: 12,
        color: Colors.white54,
      ),
    );
  }
}
