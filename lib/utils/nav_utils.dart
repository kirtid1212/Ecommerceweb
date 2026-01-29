import 'package:flutter/material.dart';
import '../screens/complete_home_screen.dart';
import '../screens/category/sarees.dart';
import '../screens/category/lehenga.dart';
import '../screens/category/kurtis.dart';
import '../screens/category/jewelary.dart';
import '../screens/shop_screen.dart';
import '../models/category.dart' as model;

class NavUtils {
  // Overload: Accept string for navigation bar or String for backward compatibility
  static void onNavTap(BuildContext context, dynamic category) {
    if (category is model.Category) {
      _navigateToCategory(context, category);
    } else if (category is String) {
      _navigateByName(context, category);
    }
  }

  static void _navigateToCategory(BuildContext context, model.Category category) {
    Widget destination;
    final categoryName = category.name.toUpperCase();

    switch (categoryName) {
      case 'SAREES':
        destination = SareesScreen(categoryId: category.id);
        break;
      case 'LEHENGA':
        destination = LehengaScreen(categoryId: category.id);
        break;
      case 'KURTIS':
        destination = KurtisScreen(categoryId: category.id);
        break;
      case 'JEWELLERY':
      case 'JEWELRY':
        destination = JewelleryScreen(categoryId: category.id);
        break;
      default:
        // For any other category, try to match intelligently
        destination = _getScreenForCategory(categoryName, category.id);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  static void _navigateByName(BuildContext context, String category) {
    Widget destination;

    switch (category.toUpperCase()) {
      case 'HOME':
        // For Home, we probably want to clear the stack or go back to root
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
        return;
      case 'SAREES':
        destination = const SareesScreen();
        break;
      case 'LEHENGA':
        destination = const LehengaScreen();
        break;
      case 'KURTIS':
        destination = const KurtisScreen();
        break;
      case 'JEWELLERY':
      case 'JEWELRY':
        destination = const JewelleryScreen();
        break;
      case 'SALE':
        // Assuming Sale goes to ShopScreen or strict "Sale" screen if it exists.
        // Using ShopScreen as placeholder based on usage in complete_home_screen.dart
        destination = const ShopScreen();
        break;
      default:
        // Default fallback
        destination = const SareesScreen();
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  static Widget _getScreenForCategory(String categoryName, String categoryId) {
    if (categoryName.contains('SAREE')) {
      return SareesScreen(categoryId: categoryId);
    } else if (categoryName.contains('LEHENGA')) {
      return LehengaScreen(categoryId: categoryId);
    } else if (categoryName.contains('KURTI') || categoryName.contains('KURTA')) {
      return KurtisScreen(categoryId: categoryId);
    } else if (categoryName.contains('JEWEL') || categoryName.contains('JEWELRY')) {
      return JewelleryScreen(categoryId: categoryId);
    }
    // Default to SareesScreen
    return SareesScreen(categoryId: categoryId);
  }
}
