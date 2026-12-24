import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../services/format_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/pet_avatar_badge.dart';
import 'pet_detail_screen.dart';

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
        final query = provider.searchQuery.trim().toLowerCase();
        final pets = provider.filteredPets.where((pet) {
          if (query.isEmpty) return true;
          return pet.name.toLowerCase().contains(query) ||
              pet.breed.toLowerCase().contains(query) ||
              pet.ownerName.toLowerCase().contains(query);
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: provider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Cari nama anabul, ras, atau owner...',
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
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _speciesOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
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
                              final activeSchedulesCount = provider
                                  .schedulesForPet(pet.id ?? -1)
                                  .where((s) => !s.isDone)
                                  .length;
                              return _PetCard(
                                pet: pet,
                                schedulesCount: activeSchedulesCount,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PetDetailScreen(pet: pet),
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
    final ownerText = pet.ownerName.trim().isNotEmpty
        ? pet.ownerName.trim()
        : 'Belum diisi';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              PetAvatarBadge(species: pet.species),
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
                    const SizedBox(height: 2),
                    Text(
                      'Owner: $ownerText',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        SoftTagChip(text: FormatHelper.formatAge(pet.ageYears)),
                        SoftTagChip(
                          text: FormatHelper.formatWeight(
                            pet.weightKg,
                            species: pet.species,
                          ),
                        ),
                        SoftTagChip(text: '$schedulesCount jadwal aktif'),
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
            Image.asset(
              'assets/images/maskot_kucing_oranye.png',
              width: 84,
              height: 84,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Text('🐾', style: TextStyle(fontSize: 44)),
            ),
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