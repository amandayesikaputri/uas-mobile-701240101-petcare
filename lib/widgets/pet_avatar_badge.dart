import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PetAvatarBadge extends StatelessWidget {
  final String species;
  final double radius;

  const PetAvatarBadge({
    super.key,
    required this.species,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _bgColor(species),
      child: Text(
        _emoji(species),
        style: TextStyle(fontSize: radius * 0.92),
      ),
    );
  }

  static Color _bgColor(String species) {
    switch (species) {
      case 'Kucing':
        return const Color(0xFFFFE5E2);
      case 'Anjing':
        return const Color(0xFFDDF7EC);
      case 'Burung':
        return const Color(0xFFFEF3C7);
      default:
        return const Color(0xFFEDE9FE);
    }
  }

  static String _emoji(String species) {
    switch (species) {
      case 'Kucing':
        return '🐱';
      case 'Anjing':
        return '🐶';
      case 'Burung':
        return '🐦';
      default:
        return '🐾';
    }
  }
}

class SoftTagChip extends StatelessWidget {
  final String text;
  final Color? backgroundColor;

  const SoftTagChip({
    super.key,
    required this.text,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.creamBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8DDD2)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, color: AppTheme.textDark),
      ),
    );
  }
}