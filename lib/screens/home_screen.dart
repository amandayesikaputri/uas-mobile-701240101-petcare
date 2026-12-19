import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeAllPets;

  const HomeScreen({super.key, required this.onSeeAllPets});

  @override
  Widget build(BuildContext context) {
    return Consumer<PetProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textMuted),
              ),
            ),
          );
        }

        final petsCount = provider.allPets.length;
        final upcoming = provider.upcomingSchedules;

        return RefreshIndicator(
          onRefresh: provider.loadAll,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Header sapaan gemoy
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB4AC), Color(0xFFFFD8A8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Amanda! 🐾',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Jangan lupa cek jadwal vaksin, makan, dan grooming anabul hari ini ya.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Statistik ringkas
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Anabul',
                      value: '$petsCount',
                      icon: Icons.pets_rounded,
                      bgColor: const Color(0xFFFFE5E2),
                      iconColor: AppTheme.peach,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Jadwal Aktif',
                      value: '${upcoming.length}',
                      icon: Icons.event_available_rounded,
                      bgColor: const Color(0xFFDDF7EC),
                      iconColor: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Judul jadwal terdekat
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jadwal Terdekat',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  TextButton(
                    onPressed: onSeeAllPets,
                    child: const Text('Lihat Hewan'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (upcoming.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 40,
                          color: Colors.green.shade300,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Yeay! Semua jadwal sudah beres.',
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...upcoming.take(5).map((schedule) {
                  final pet = provider.findPetById(schedule.petId);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: _categoryBg(schedule.category),
                        child: Icon(
                          _categoryIcon(schedule.category),
                          color: AppTheme.textDark,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        schedule.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${pet?.name ?? 'Anabul'} • ${schedule.dateIso}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Tandai selesai',
                        icon: const Icon(
                          Icons.radio_button_unchecked_rounded,
                          color: AppTheme.peach,
                        ),
                        onPressed: () =>
                            provider.toggleScheduleDone(schedule),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Color _categoryBg(String category) {
    switch (category) {
      case 'Vaksin':
        return const Color(0xFFFFE5E2);
      case 'Grooming':
        return const Color(0xFFDDF7EC);
      case 'Vitamin':
        return const Color(0xFFFEF3C7);
      default:
        return const Color(0xFFEDE9FE);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Vaksin':
        return Icons.vaccines_rounded;
      case 'Grooming':
        return Icons.bathtub_rounded;
      case 'Vitamin':
        return Icons.medication_rounded;
      default:
        return Icons.pets_rounded;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}