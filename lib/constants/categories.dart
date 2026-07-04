import 'package:flutter/material.dart';

class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class AppCategories {
  static const List<ExpenseCategory> categories = [
    ExpenseCategory(
      name: 'Oziq-ovqat',
      icon: Icons.restaurant,
      color: Color(0xFFFF9F43), // Vibrant Amber
    ),
    ExpenseCategory(
      name: 'Transport',
      icon: Icons.directions_car,
      color: Color(0xFF00D2D3), // Cyan
    ),
    ExpenseCategory(
      name: 'Uy / Ijara',
      icon: Icons.home,
      color: Color(0xFF5F27CD), // Deep Purple
    ),
    ExpenseCategory(
      name: 'Ko\'ngilochar',
      icon: Icons.sports_esports,
      color: Color(0xFFFF6B6B), // Coral Red
    ),
    ExpenseCategory(
      name: 'Kommunal to\'lovlar',
      icon: Icons.flash_on,
      color: Color(0xFFFFD200), // Bright Yellow
    ),
    ExpenseCategory(
      name: 'Xaridlar',
      icon: Icons.shopping_bag,
      color: Color(0xFF10AC84), // Emerald Green
    ),
    ExpenseCategory(
      name: 'Sog\'liq',
      icon: Icons.local_hospital,
      color: Color(0xFFEE5253), // Red
    ),
    ExpenseCategory(
      name: 'Ta\'lim',
      icon: Icons.school,
      color: Color(0xFF2E86DE), // Royal Blue
    ),
    ExpenseCategory(
      name: 'Boshqa',
      icon: Icons.more_horiz,
      color: Color(0xFF8395A7), // Slate Grey
    ),
  ];

  static ExpenseCategory getCategory(String name) {
    return categories.firstWhere(
      (cat) => cat.name == name,
      orElse: () => const ExpenseCategory(
        name: 'Boshqa',
        icon: Icons.more_horiz,
        color: Color(0xFF8395A7),
      ),
    );
  }
}
