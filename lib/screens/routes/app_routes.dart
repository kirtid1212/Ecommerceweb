import 'package:eco/screens/aboutus.dart';
import 'package:eco/screens/card_screen.dart';
import 'package:eco/screens/category/jewelary.dart';
import 'package:eco/screens/category/kurtis.dart';
import 'package:eco/screens/category/lehenga.dart';
import 'package:eco/screens/category/sarees.dart';
import 'package:eco/screens/complete_home_screen.dart';
import 'package:eco/screens/contact.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String home = '/';
  static const String sarees = '/sarees';
  static const String lehenga = '/lehenga';
  static const String kurtis = '/kurtis';
  static const String jewellery = '/jewellery';
  static const String cart = '/cart';
  static const String aboutUs = '/about-us';
  static const String contactUs = '/contact-us';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case sarees:
        return MaterialPageRoute(builder: (_) => const SareesScreen());
      case lehenga:
        return MaterialPageRoute(builder: (_) => const LehengaScreen());
      case kurtis:
        return MaterialPageRoute(builder: (_) => const KurtisScreen());
      case jewellery:
        return MaterialPageRoute(builder: (_) => const JewelleryScreen());
      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case aboutUs:
        return MaterialPageRoute(builder: (_) => const AboutUsScreen());
      case contactUs:
        return MaterialPageRoute(builder: (_) => const ContactUsScreen());
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
