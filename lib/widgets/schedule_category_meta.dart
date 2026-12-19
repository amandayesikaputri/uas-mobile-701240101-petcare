import 'package:flutter/material.dart';

class ScheduleCategoryMeta {
  final IconData icon;
  final Color backgroundColor;

  const ScheduleCategoryMeta({
    required this.icon,
    required this.backgroundColor,
  });

  static ScheduleCategoryMeta of(String category) {
    switch (category) {
      case 'Vaksin':
        return const ScheduleCategoryMeta(
          icon: Icons.vaccines_rounded,
          backgroundColor: Color(0xFFFFE5E2),
        );
      case 'Grooming':
        return const ScheduleCategoryMeta(
          icon: Icons.bathtub_rounded,
          backgroundColor: Color(0xFFDDF7EC),
        );
      case 'Vitamin':
        return const ScheduleCategoryMeta(
          icon: Icons.medication_rounded,
          backgroundColor: Color(0xFFFEF3C7),
        );
      case 'Makan':
        return const ScheduleCategoryMeta(
          icon: Icons.restaurant_rounded,
          backgroundColor: Color(0xFFE0F2FE),
        );
      default:
        return const ScheduleCategoryMeta(
          icon: Icons.pets_rounded,
          backgroundColor: Color(0xFFEDE9FE),
        );
    }
  }
}