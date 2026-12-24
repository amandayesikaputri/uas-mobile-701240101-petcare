import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/care_schedule.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../services/format_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/pet_avatar_badge.dart';
import 'pet_form_screen.dart';
import 'schedules_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  String _formatScheduleDate(CareSchedule s) {
    final start = FormatHelper.formatDateIso(s.dateIso);
    final endIso = s.endDateIso;
    if (endIso == null || endIso.isEmpty || endIso == s.dateIso) {
      return start;
    }
    return '$start – ${FormatHelper.formatDateIso(endIso)}';
  }

  String _toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _cleanScheduleTitle(String raw) {
    final trimmed = raw.trim();
    return trimmed.toLowerCase() == 'groominh' ? 'Grooming' : trimmed;
  }

  String _cleanNoteForDetail(String raw) {
    if (raw.trim().isEmpty) return '';
    return raw
        .split(RegExp(r'\s*•\s*|\n|\s*\|\s*'))
        .map((e) => e.trim())
        .where((e) {
          if (e.isEmpty) return false;
          final lower = e.toLowerCase();
          return !lower.startsWith('status:') &&
              !lower.startsWith('dijemput') &&
              !lower.contains('jemput');
        })
        .join(' • ');
  }

  Future<void> _showAddScheduleDialog(
    BuildContext context,
    PetProvider provider,
    Pet currentPet,
  ) async {
    if (currentPet.id == null) return;

    final result = await showDialog<_NewScheduleDraft>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AddScheduleDialog(petName: currentPet.name),
    );

    if (result == null || !context.mounted) return;

    final cleanNote = _cleanNoteForDetail(result.note);
    final initialNote =
        cleanNote.isEmpty ? 'Status: Menunggu' : 'Status: Menunggu • $cleanNote';

    final schedule = CareSchedule(
      petId: currentPet.id!,
      title: result.title,
      category: result.category,
      dateIso: _toIsoDate(result.startDate),
      endDateIso: result.endDate == null ? null : _toIsoDate(result.endDate!),
      clinicOrNote: initialNote,
      isDone: false,
    );

    try {
      await provider.addSchedule(schedule);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jadwal masuk antrean Menunggu.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan jadwal: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PetProvider>(
      builder: (context, provider, _) {
        Pet currentPet = pet;
        try {
          final found = provider.allPets.where((p) => p.id == pet.id);
          if (found.isNotEmpty) {
            currentPet = found.first;
          }
        } catch (_) {
          currentPet = pet;
        }

        final activeSchedules = currentPet.id != null
            ? provider
                .schedulesForPet(currentPet.id!)
                .where((s) => !s.isDone)
                .toList()
            : <CareSchedule>[];

        final ownerText = currentPet.ownerName.trim().isNotEmpty
            ? currentPet.ownerName.trim()
            : 'Belum diisi';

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
                      await provider.deletePet(currentPet.id!);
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
                            const SizedBox(height: 4),
                            Text(
                              'Owner / Majikan: $ownerText',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jadwal Perawatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: currentPet.id == null
                        ? null
                        : () => _showAddScheduleDialog(
                              context,
                              provider,
                              currentPet,
                            ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah Jadwal'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (activeSchedules.isEmpty)
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: currentPet.id == null
                        ? null
                        : () => _showAddScheduleDialog(
                              context,
                              provider,
                              currentPet,
                            ),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada jadwal aktif untuk anabul ini. Ketuk untuk menambah.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
                  ),
                )
              else
                ...activeSchedules.map((item) {
                  final dateText = _formatScheduleDate(item);
                  final cleanNote = _cleanNoteForDetail(item.clinicOrNote);
                  final extra = cleanNote.isNotEmpty ? ' • $cleanNote' : '';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SchedulesScreen(),
                          ),
                        );
                      },
                      leading: const Icon(
                        Icons.schedule_rounded,
                        color: AppTheme.peach,
                      ),
                      title: Text(_cleanScheduleTitle(item.title)),
                      subtitle: Text('${item.category} • $dateText$extra'),
                      trailing: item.id == null
                          ? null
                          : IconButton(
                              tooltip: 'Hapus jadwal',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () =>
                                  provider.deleteSchedule(item.id!),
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
}

class _NewScheduleDraft {
  final String title;
  final String category;
  final DateTime startDate;
  final DateTime? endDate;
  final String note;

  const _NewScheduleDraft({
    required this.title,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.note,
  });
}

class _AddScheduleDialog extends StatefulWidget {
  final String petName;

  const _AddScheduleDialog({required this.petName});

  @override
  State<_AddScheduleDialog> createState() => _AddScheduleDialogState();
}

class _AddScheduleDialogState extends State<_AddScheduleDialog> {
  static const List<String> _categories = [
    'Grooming',
    'Pet Hotel & Daycare',
    'Kesehatan & Klinik',
    'Pet Shop',
    'Pet Taxi',
    'Training & Titip Singkat',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  String _selectedCategory = _categories.first;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      });
    }
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _endDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(
      _NewScheduleDraft(
        title: _titleController.text.trim(),
        category: _selectedCategory,
        startDate: _startDate,
        endDate: _endDate,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Tambah Jadwal • ${widget.petName}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Jadwal',
                  hintText: 'Contoh: Mandi obat & potong kuku',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Judul wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori Layanan',
                ),
                items: _categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(
                          c,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCategory = v);
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_rounded),
                title: const Text('Tanggal Mulai'),
                subtitle: Text(
                  FormatHelper.formatDateIso(_toIsoDate(_startDate)),
                ),
                onTap: _pickStart,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_repeat_rounded),
                title: const Text('Tanggal Selesai (Opsional)'),
                subtitle: Text(
                  _endDate == null
                      ? 'Tidak ada (1 hari)'
                      : FormatHelper.formatDateIso(_toIsoDate(_endDate!)),
                ),
                trailing: _endDate == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => setState(() => _endDate = null),
                      ),
                onTap: _pickEnd,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Klinik / Catatan (opsional)',
                  hintText: 'Contoh: Ruang VIP / bebas kutu',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop();
          },
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}