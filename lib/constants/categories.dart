import 'package:flutter/material.dart';

class CategoryItem {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class AppCategories {
  static const List<CategoryItem> incomeCategories = [
    CategoryItem(name: 'Maaş', icon: Icons.work, color: Color(0xFF4CAF50)),
    CategoryItem(
        name: 'Serbest Meslek', icon: Icons.laptop, color: Color(0xFF2196F3)),
    CategoryItem(
        name: 'Yatırım Geliri',
        icon: Icons.trending_up,
        color: Color(0xFF9C27B0)),
    CategoryItem(
        name: 'Kira Geliri', icon: Icons.home, color: Color(0xFFFF9800)),
    CategoryItem(
        name: 'Yan İş', icon: Icons.business_center, color: Color(0xFF00BCD4)),
    CategoryItem(
        name: 'Hediye/Bağış',
        icon: Icons.card_giftcard,
        color: Color(0xFFE91E63)),
    CategoryItem(
        name: 'Diğer', icon: Icons.more_horiz, color: Color(0xFF607D8B)),
  ];

  static const List<CategoryItem> expenseCategories = [
    CategoryItem(
        name: 'Gıda', icon: Icons.restaurant, color: Color(0xFFF44336)),
    CategoryItem(
        name: 'Ulaşım', icon: Icons.directions_car, color: Color(0xFF2196F3)),
    CategoryItem(name: 'Eğlence', icon: Icons.movie, color: Color(0xFF9C27B0)),
    CategoryItem(
        name: 'Faturalar', icon: Icons.receipt_long, color: Color(0xFFFF9800)),
    CategoryItem(
        name: 'Alışveriş', icon: Icons.shopping_bag, color: Color(0xFFE91E63)),
    CategoryItem(
        name: 'Sağlık', icon: Icons.local_hospital, color: Color(0xFF4CAF50)),
    CategoryItem(name: 'Eğitim', icon: Icons.school, color: Color(0xFF00BCD4)),
    CategoryItem(name: 'Kira', icon: Icons.home, color: Color(0xFF795548)),
    CategoryItem(
        name: 'Abonelikler',
        icon: Icons.subscriptions,
        color: Color(0xFF673AB7)),
    CategoryItem(
        name: 'Diğer', icon: Icons.more_horiz, color: Color(0xFF607D8B)),
  ];

  static CategoryItem? getCategory(String name, {required bool isIncome}) {
    final list = isIncome ? incomeCategories : expenseCategories;
    for (final item in list) {
      if (item.name == name) return item;
    }
    return null;
  }
}
