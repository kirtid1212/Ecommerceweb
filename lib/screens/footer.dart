import 'package:eco/screens/Profile/myorder.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/nav_utils.dart';

// Screens
import '../screens/aboutus.dart';
import '../screens/contact.dart';
import '../screens/Profile/privacy_policy.dart';
import '../screens/Profile/terms_condition.dart';
import '../screens/Profile/feedback.dart';
import '../screens/Profile/help_center.dart';
//import '../screens/Profile/track_order.dart';
import '../screens/Profile/return_refund.dart';

class AppFooter extends StatelessWidget {
  final bool isDesktop;

  const AppFooter({
    super.key,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cream,
      padding: EdgeInsets.all(isDesktop ? 40 : 20),
      child: Column(
        children: [
          Wrap(
            spacing: isDesktop ? 30 : 20,
            runSpacing: 30,
            alignment: WrapAlignment.spaceEvenly,
            children: [
              _footerItem(Icons.credit_card, 'SECURE\nPAYMENT'),
              _footerItem(Icons.local_shipping, 'FREE SHOPPING\nABOVE ₹999'),
              _footerItem(Icons.swap_horiz, 'EASY\nRETURNS'),
              _footerItem(Icons.headset_mic, '24/7\nSUPPORT'),
              _footerItem(Icons.verified_user, 'AUTHENTIC\nPRODUCTS'),
            ],
          ),

          const SizedBox(height: 40),
          const Divider(),
          const SizedBox(height: 20),

          Wrap(
            spacing: isDesktop ? 50 : 30,
            runSpacing: 30,
            alignment:
                isDesktop ? WrapAlignment.spaceEvenly : WrapAlignment.start,
            children: [
              _footerColumn(context, 'QUICK LINKS', [
                'About Us',
                'Contact Us',
                'Privacy Policy',
                'Terms & Conditions',
              ]),
              _footerColumn(context, 'CUSTOMER CARE', [
                'My Order',
                'Return & Refund',
                'Help Center',
                'Feedback',
              ]),
              _footerColumn(context, 'CATEGORIES', [
                'Sarees',
                'Lehenga',
                'Kurtis',
                'Jewellery',
              ]),
              _footerColumn(context, 'FOLLOW US', [
                'Facebook',
                'Instagram',
                'Pinterest',
                'YouTube',
              ]),
            ],
          ),

          const SizedBox(height: 30),

          Text(
            '© 2024 Ethnic Elegance. All Rights Reserved.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ---------------- FOOTER ITEM ----------------
  Widget _footerItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // ---------------- FOOTER COLUMN ----------------
  Widget _footerColumn(
    BuildContext context,
    String title,
    List<String> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 15),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                // -------- CATEGORY NAVIGATION --------
                if (item == 'Sarees') {
                  NavUtils.onNavTap(context, 'Sarees');
                } else if (item == 'Lehenga') {
                  NavUtils.onNavTap(context, 'Lehenga');
                } else if (item == 'Kurtis') {
                  NavUtils.onNavTap(context, 'Kurtis');
                } else if (item == 'Jewellery') {
                  NavUtils.onNavTap(context, 'Jewellery');
                }

                // -------- QUICK LINKS --------
                else if (item == 'About Us') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AboutUsScreen(),
                    ),
                  );
                } else if (item == 'Contact Us') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContactUsScreen(),
                    ),
                  );
                } else if (item == 'Privacy Policy') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                } else if (item == 'Terms & Conditions') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsConditionsScreen(),
                    ),
                  );
                }

                // -------- CUSTOMER CARE --------
                else if (item == 'My Order') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyOrdersScreen(),
                    ),
                  );
                } else if (item == 'Return & Refund') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReturnsRefundsScreen(),
                    ),
                  );
                } else if (item == 'Help Center') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HelpCenterScreen(),
                    ),
                  );
                } else if (item == 'Feedback') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FeedbackScreen(),
                    ),
                  );
                }

                // -------- SOCIAL (optional later) --------
                else {
                  // Add URL launcher later if needed
                }
              },
              child: Text(
                item,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../constants/app_colors.dart';
// import '../utils/nav_utils.dart';
// import '../screens/aboutus.dart';
// import '../screens/contact.dart';
// import '../screens/Profile/privacy_policy.dart';
// import '../screens/Profile/terms_condition.dart';

// class AppFooter extends StatelessWidget {
//   final bool isDesktop;

//   const AppFooter({
//     super.key,
//     required this.isDesktop,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.cream,
//       padding: EdgeInsets.all(isDesktop ? 40 : 20),
//       child: Column(
//         children: [
//           Wrap(
//             spacing: isDesktop ? 30 : 20,
//             runSpacing: 30,
//             alignment: WrapAlignment.spaceEvenly,
//             children: [
//               _footerItem(Icons.credit_card, 'SECURE\nPAYMENT'),
//               _footerItem(Icons.local_shipping, 'FREE SHOPPING\nABOVE ₹999'),
//               _footerItem(Icons.swap_horiz, 'EASY\nRETURNS'),
//               _footerItem(Icons.headset_mic, '24/7\nSUPPORT'),
//               _footerItem(Icons.verified_user, 'AUTHENTIC\nPRODUCTS'),
//             ],
//           ),

//           const SizedBox(height: 40),
//           const Divider(),
//           const SizedBox(height: 20),

//           Wrap(
//             spacing: isDesktop ? 50 : 30,
//             runSpacing: 30,
//             alignment:
//                 isDesktop ? WrapAlignment.spaceEvenly : WrapAlignment.start,
//             children: [
//               _footerColumn(context, 'QUICK LINKS', [
//                 'About Us',
//                 'Contact Us',
//                 'Privacy Policy',
//                 'Terms & Conditions',
//               ]),
//               _footerColumn(context, 'CUSTOMER CARE', [
//                 'Track Order',
//                 'Return & Refund',
//                 'Help Center',
//                 'feedback',
//               ]),
//               _footerColumn(context, 'CATEGORIES', [
//                 'Sarees',
//                 'Lehenga',
//                 'Kurtis',
//                 'Jewellery',
//               ]),
//               _footerColumn(context, 'FOLLOW US', [
//                 'Facebook',
//                 'Instagram',
//                 'Pinterest',
//                 'YouTube',
//               ]),
//             ],
//           ),

//           const SizedBox(height: 30),

//           Text(
//             '© 2024 Ethnic Elegance. All Rights Reserved.',
//             style: GoogleFonts.poppins(
//               fontSize: 12,
//               color: AppColors.textLight,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------- FOOTER ITEM ----------------
//   Widget _footerItem(IconData icon, String text) {
//     return Column(
//       children: [
//         Icon(icon, size: 32),
//         const SizedBox(height: 10),
//         Text(
//           text,
//           textAlign: TextAlign.center,
//           style: GoogleFonts.poppins(
//             fontSize: 10,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 1,
//           ),
//         ),
//       ],
//     );
//   }

//   // ---------------- FOOTER COLUMN ----------------
//   Widget _footerColumn(
//     BuildContext context,
//     String title,
//     List<String> items,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             letterSpacing: 1,
//           ),
//         ),
//         const SizedBox(height: 15),
//         ...items.map(
//           (item) => Padding(
//             padding: const EdgeInsets.only(bottom: 8),
//             child: InkWell(
//               onTap: () {
//                 if ([
//                   'Sarees',
//                   'Lehenga',
//                   'Kurtis',
//                   'Jewellery',
//                 ].contains(item)) {
//                   NavUtils.onNavTap(context, item);
//                 } else if (item == 'About Us') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const AboutUsScreen(),
//                     ),
//                   );
//                 } else if (item == 'Contact Us') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const ContactUsScreen(),
//                     ),
//                   );
//                 } else if (item == 'Privacy Policy') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const PrivacyPolicyScreen(),
//                     ),
//                   );
//                 } else if (item == 'Terms & Conditions') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const TermsConditionsScreen(),
//                     ),
//                   );
//                 }
//               },
//               child: Text(
//                 item,
//                 style: GoogleFonts.poppins(
//                   fontSize: 11,
//                   color: AppColors.textLight,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
