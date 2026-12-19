import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../theme/app_theme.dart';

class PetListScreen extends StatelessWidget {
  const PetListScreen({super.key});

  static const List<String> _speciesOptions = [
    'Semua',
    'Kucing',
    'Anjing',
    'Burung',
    'Lainnya',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<PetProvider>(
      builder: (context, provider, _) {
        final pets = provider.filteredPets;

        return Column(
          children: [
            // Search bar gemoy
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: provider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Cari nama atau ras anabul...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => provider.setSearchQuery(''),
                        )
                      : null,
                ),
              ),
            ),

            // Filter chip spesies
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _speciesOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final species = _speciesOptions[index];
                  final selected = provider.selectedSpecies == species;
                  return ChoiceChip(
                    label: Text(species),
                    selected: selected,
                    selectedColor: const Color(0xFFFFE5E2),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? AppTheme.peach
                          : const Color(0xFFE8DDD2),
                    ),
                    onSelected: (_) => provider.setSelectedSpecies(species),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Daftar anabul / empty state
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : pets.isEmpty
                      ? _EmptyPetState(
                          onReset: () {
                            provider.setSearchQuery('');
                            provider.setSelectedSpecies('Semua');
                          },
                        )
                      : RefreshIndicator(
                          onRefresh: provider.loadAll,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                            itemCount: pets.length,
                            itemBuilder: (context, index) {
                              final pet = pets[index];
                              final schedulesCount =
                                  provider.schedulesForPet(pet.id ?? -1).length;
                              return _PetCard(
                                pet: pet,
                                schedulesCount: schedulesCount,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Detail ${pet.name} lanjut di commit berikutnya ya!',
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  final Pet pet;
  final int schedulesCount;
  final VoidCallback onTap;

  const _PetCard({
    required this.pet,
    required this.schedulesCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFDDF7EC),
                child: Text(
                  _speciesEmoji(pet.species),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pet.species} • ${pet.breed} • ${pet.gender}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        _MiniBadge(text: '${pet.ageYears} thn'),
                        _MiniBadge(text: '${pet.weightKg} kg'),
                        _MiniBadge(text: '$schedulesCount jadwal'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _speciesEmoji(String species) {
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

class _MiniBadge extends StatelessWidget {
  final String text;

  const _MiniBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.creamBg,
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

class _EmptyPetState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyPetState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🐾', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 10),
            const Text(
              'Anabul tidak ditemukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Coba ubah kata kunci pencarian atau reset filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset Filter'),
            ),
          ],
        ),
      ),
    );
  }
}