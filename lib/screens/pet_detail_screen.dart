import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../services/format_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/pet_avatar_badge.dart';
import 'pet_form_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return Consumer<PetProvider>(
      builder: (context, provider, _) {
        final dynamic dynProvider = provider;
        Pet currentPet = pet;

        try {
          final List<dynamic> list =
              (dynProvider.pets ?? dynProvider.filteredPets ?? const [])
                  as List<dynamic>;
          final found = list.cast<Pet>().where((p) => p.id == pet.id);
          if (found.isNotEmpty) {
            currentPet = found.first;
          }
        } catch (_) {
          currentPet = pet;
        }

        List<dynamic> schedules = const [];
        try {
          final res = dynProvider.schedulesForPet(currentPet.id ?? -1);
          if (res is List) {
            schedules = res;
          }
        } catch (_) {
          schedules = const [];
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(currentPet.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PetFormScreen(initialPet: currentPet),
                    ),
                  );
                },
              ),
              if (currentPet.id != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Hapus Anabul?'),
                        content: Text(
                          'Data ${currentPet.name} akan dihapus permanen.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      await (dynProvider.deletePet(currentPet.id!) as dynamic);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      PetAvatarBadge(species: currentPet.species),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentPet.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              '${currentPet.species} • ${currentPet.breed} • ${currentPet.gender}',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: [
                                SoftTagChip(
                                  text: FormatHelper.formatAge(
                                    currentPet.ageYears,
                                  ),
                                ),
                                SoftTagChip(
                                  text: FormatHelper.formatWeight(
                                    currentPet.weightKg,
                                    species: currentPet.species,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (currentPet.notes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Catatan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(currentPet.notes),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Jadwal Perawatan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              if (schedules.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada jadwal perawatan untuk anabul ini.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  ),
                )
              else
                ...schedules.map((raw) {
                  final dynamic item = raw;
                  bool isDone = false;
                  try {
                    isDone = (item.isDone ?? item.isCompleted ?? false) == true;
                  } catch (_) {
                    isDone = false;
                  }

                  String title = 'Jadwal';
                  try {
                    title = (item.title ?? item.name ?? 'Jadwal').toString();
                  } catch (_) {}

                  String subtitle = '';
                  try {
                    subtitle = (item.scheduledAt ??
                            item.scheduleDate ??
                            item.date ??
                            item.notes ??
                            '')
                        .toString();
                  } catch (_) {}

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        color: AppTheme.peach,
                      ),
                      title: Text(title),
                      subtitle: subtitle.isEmpty ? null : Text(subtitle),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}