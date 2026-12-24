import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/care_schedule.dart';
import '../models/pet.dart';
import '../models/service_catalog.dart';
import '../providers/pet_provider.dart';
import '../services/format_helper.dart';
import '../theme/app_theme.dart';
import 'pet_form_screen.dart';
import 'schedules_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onSeeAllPets;
  final VoidCallback? onSeeSchedules;
  final ValueChanged<PetServiceItem>? onSelectService;

  const HomeScreen({
    super.key,
    required this.onSeeAllPets,
    this.onSeeSchedules,
    this.onSelectService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _serviceAccentColor(PetServiceItem item) {
    final name = item.name.toLowerCase();
    if (name.contains('groom')) return const Color(0xFFD94E82);
    if (name.contains('hotel') || name.contains('daycare')) {
      return const Color(0xFFE07A22);
    }
    if (name.contains('kesehatan') || name.contains('klinik')) {
      return const Color(0xFF2E8B6B);
    }
    if (name.contains('shop')) return const Color(0xFF7E57C2);
    if (name.contains('taxi')) return const Color(0xFF2563EB);
    if (name.contains('training') || name.contains('titip')) {
      return const Color(0xFFC48800);
    }
    return AppTheme.peach;
  }

  Color _serviceTintColor(PetServiceItem item) {
    final name = item.name.toLowerCase();
    if (name.contains('groom')) return const Color(0xFFFCE4EC);
    if (name.contains('hotel') || name.contains('daycare')) {
      return const Color(0xFFFFE8D6);
    }
    if (name.contains('kesehatan') || name.contains('klinik')) {
      return const Color(0xFFE1F5EB);
    }
    if (name.contains('shop')) return const Color(0xFFEDE7F6);
    if (name.contains('taxi')) return const Color(0xFFE3F2FD);
    if (name.contains('training') || name.contains('titip')) {
      return const Color(0xFFFFF5CC);
    }
    return item.cardColor;
  }

  String _cleanScheduleTitle(String raw) {
    final trimmed = raw.trim();
    if (trimmed.toLowerCase() == 'groominh') return 'Grooming';
    return trimmed;
  }

  String _formatScheduleDate(CareSchedule schedule) {
    final start = FormatHelper.formatDateIso(schedule.dateIso);
    final endIso = schedule.endDateIso;
    if (endIso == null || endIso.isEmpty || endIso == schedule.dateIso) {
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

  List<String> _extractPickupLines(CareSchedule schedule) {
    final note = schedule.clinicOrNote.trim();
    if (note.isEmpty) return const [];

    final seen = <String>{};
    final result = <String>[];

    for (final rawLine in note.split(RegExp(r'\n|\s*\|\s*|\s*•\s*'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      final lower = line.toLowerCase();
      if (lower.startsWith('status:')) continue;

      final isPickup = lower.contains('dijemput') || lower.contains('jemput');
      final formatted = isPickup
          ? (lower.startsWith('dijemput') ? line : 'Dijemput oleh: $line')
          : line;

      if (seen.add(formatted.toLowerCase())) {
        result.add(formatted);
      }
    }

    return result;
  }

  bool _matchesServiceCategory(CareSchedule schedule, PetServiceItem service) {
    final target = service.name.trim().toLowerCase();
    final cat = schedule.category.trim().toLowerCase();
    final title = _cleanScheduleTitle(schedule.title).toLowerCase();

    if (cat == target || title.contains(target)) return true;

    if (target.contains('groom')) {
      return cat.contains('groom') ||
          title.contains('mandi') ||
          title.contains('cukur') ||
          title.contains('bulu');
    }
    if (target.contains('hotel') || target.contains('daycare')) {
      return cat.contains('hotel') ||
          cat.contains('daycare') ||
          title.contains('titip') ||
          title.contains('inap');
    }
    if (target.contains('kesehatan') || target.contains('klinik')) {
      return cat.contains('kesehatan') ||
          cat.contains('klinik') ||
          title.contains('vaksin') ||
          title.contains('medis') ||
          title.contains('steril');
    }
    if (target.contains('shop')) {
      return cat.contains('shop') ||
          title.contains('makanan') ||
          title.contains('vitamin');
    }
    if (target.contains('taxi')) {
      return cat.contains('taxi') ||
          title.contains('jemput') ||
          title.contains('antar');
    }
    if (target.contains('training') || target.contains('titip')) {
      return cat.contains('training') || title.contains('latih');
    }
    return false;
  }

  bool _isInProgressSchedule(CareSchedule schedule) {
    if (schedule.isDone) return false;
    final note = schedule.clinicOrNote.toLowerCase();
    if (note.contains('selesai')) return false;
    return note.contains('diproses') ||
        note.contains('dikerjakan') ||
        note.contains('sedang') ||
        note.contains('menunggu') ||
        note.contains('aktif') ||
        note.trim().isEmpty;
  }

  List<CareSchedule> _serviceActiveSchedules(
    PetProvider provider,
    PetServiceItem service,
  ) {
    final active = provider.activeSchedules
        .where((s) => _matchesServiceCategory(s, service))
        .toList();

    final inProgress = active.where(_isInProgressSchedule).toList();
    return inProgress.isNotEmpty ? inProgress : active;
  }

  Future<void> _reopenSchedule(
    BuildContext context,
    PetProvider provider,
    CareSchedule schedule,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buka Kembali Jadwal?'),
        content: Text(
          'Jadwal "${_cleanScheduleTitle(schedule.title)}" akan dipindahkan lagi ke antrean aktif.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Pindah ke Aktif'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    await provider.setScheduleStatus(schedule, status: 'Menunggu');
  }

  Future<void> _openBookingFormDialog(
    BuildContext context,
    PetProvider provider,
    PetServiceItem service, {
    String? initialTitle,
  }) async {
    final pets = provider.allPets;
    if (pets.isEmpty) {
      final addPet = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Belum Ada Anabul'),
          content: Text(
            'Tambahkan data anabul dulu sebelum daftar ${service.name}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tambah Anabul'),
            ),
          ],
        ),
      );
      if (addPet == true && context.mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PetFormScreen()),
        );
      }
      return;
    }

    final draft = await showDialog<_BookingDraft>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BookingServiceDialog(
        service: service,
        pets: pets,
        initialTitle: initialTitle,
        accentColor: _serviceAccentColor(service),
        tintColor: _serviceTintColor(service),
      ),
    );

    if (draft == null || !context.mounted) return;

    final metaParts = <String>[
      'Status: Menunggu',
      'Anabul: ${draft.petName}',
      if (draft.ownerName.isNotEmpty) 'Owner: ${draft.ownerName}',
      '${draft.species}${draft.breed.isNotEmpty ? ' (${draft.breed})' : ''}',
      draft.gender,
      if (draft.ageText.isNotEmpty) 'Usia: ${draft.ageText}',
      if (draft.weightText.isNotEmpty) 'Berat: ${draft.weightText}',
      'Bayar: ${draft.paymentMethod} (${draft.paymentStatus})',
      if (draft.note.isNotEmpty) draft.note,
    ];
    final mergedNote = metaParts.join(' • ');

    final ok = await provider.addSchedule(
      CareSchedule(
        petId: draft.petId,
        title: draft.detailService,
        category: service.name,
        dateIso: _toIsoDate(draft.startDate),
        endDateIso: draft.endDate == null ? null : _toIsoDate(draft.endDate!),
        clinicOrNote: mergedNote,
        isDone: false,
      ),
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${service.name} terdaftar (${draft.paymentMethod} • ${draft.paymentStatus}).'
              : (provider.errorMessage ?? 'Gagal menyimpan pendaftaran.'),
        ),
        action: ok
            ? SnackBarAction(
                label: 'Buka Antrean',
                onPressed: () => _openServiceQueueSheet(context, service),
              )
            : null,
      ),
    );
  }

  void _openNotificationsSheet(BuildContext context, PetProvider provider) {
    final todayIso = _toIsoDate(DateTime.now());
    final upcoming = provider.activeSchedules
        .where((s) => s.dateIso.compareTo(todayIso) >= 0)
        .toList();
    final recentDone = provider.completedSchedules.take(5).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Notifikasi & Pengingat',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),
            if (upcoming.isEmpty && recentDone.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Belum ada notifikasi baru.',
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                ),
              )
            else ...[
              ...upcoming.take(5).map((item) {
                final petName =
                    provider.findPetById(item.petId)?.name ?? 'Anabul';
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFE5E2),
                    child: Icon(
                      Icons.alarm_rounded,
                      color: Color(0xFFB85A5A),
                      size: 20,
                    ),
                  ),
                  title: Text('$petName • ${_cleanScheduleTitle(item.title)}'),
                  subtitle: Text(
                    '${item.category} • ${_formatScheduleDate(item)}',
                  ),
                );
              }),
              ...recentDone.map((item) {
                final petName =
                    provider.findPetById(item.petId)?.name ?? 'Anabul';
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE1F5EB),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF2E8B6B),
                      size: 20,
                    ),
                  ),
                  title: Text('$petName • ${_cleanScheduleTitle(item.title)}'),
                  subtitle: Text('Selesai • ${_formatScheduleDate(item)}'),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  void _openServiceQueueSheet(BuildContext context, PetServiceItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Consumer<PetProvider>(
        builder: (_, liveProvider, _) {
          final filtered = _serviceActiveSchedules(liveProvider, item);
          final accent = _serviceAccentColor(item);
          final tint = _serviceTintColor(item);

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.58,
            minChildSize: 0.35,
            maxChildSize: 0.88,
            builder: (_, scrollController) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.queue_rounded,
                          color: accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Antrean ${item.name}',
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              '${filtered.length} jadwal sedang dikerjakan / aktif',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              'Belum ada jadwal ${item.name} yang sedang dikerjakan.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: filtered.length,
                            itemBuilder: (_, index) {
                              final schedule = filtered[index];
                              final petName =
                                  liveProvider.findPetById(schedule.petId)?.name ??
                                  'Anabul';
                              final noteLines = _extractPickupLines(schedule);

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: BorderSide(
                                    color: accent.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '$petName • ${_cleanScheduleTitle(schedule.title)}',
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.textDark,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: tint,
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                            child: Text(
                                              'Aktif',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${schedule.category} • ${_formatScheduleDate(schedule)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                      if (noteLines.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        ...noteLines.map(
                                          (line) => Text(
                                            line,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        if (widget.onSeeSchedules != null) {
                          widget.onSeeSchedules!();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SchedulesScreen(),
                            ),
                          );
                        }
                      },
                      child: const Text('Lihat Semua Jadwal'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openRoutineCareSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Text(
                  'Perawatan Rutin Anabul',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.pets_rounded,
                  size: 18,
                  color: Color(0xFF5D4E6D),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6F0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.bathtub_outlined,
                          bgColor: Color(0xFFFCE2E6),
                          iconColor: Color(0xFFC26D7A),
                          title: 'Mandi',
                          subtitle: 'Setiap 2–4 minggu*',
                        ),
                      ),
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.content_cut_rounded,
                          bgColor: Color(0xFFE3E7FC),
                          iconColor: Color(0xFF6B78B4),
                          title: 'Potong Kuku',
                          subtitle: 'Setiap 3–4 minggu*',
                        ),
                      ),
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.monitor_heart_outlined,
                          bgColor: Color(0xFFDDF5EA),
                          iconColor: Color(0xFF3E9C77),
                          title: 'Kesehatan',
                          subtitle: 'Pemeriksaan rutin',
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFEFE3DB),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.vaccines_outlined,
                          bgColor: Color(0xFFFFF2CC),
                          iconColor: Color(0xFFC18B2E),
                          title: 'Vaksin',
                          subtitle: 'Sesuai jadwal',
                        ),
                      ),
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.pest_control_outlined,
                          bgColor: Color(0xFFF0E1FA),
                          iconColor: Color(0xFF9361B0),
                          title: 'Obat Kutu',
                          subtitle: 'Sesuai kebutuhan',
                        ),
                      ),
                      Expanded(
                        child: _RoutineCareItem(
                          icon: Icons.hearing_outlined,
                          bgColor: Color(0xFFDFF0FA),
                          iconColor: Color(0xFF5386A6),
                          title: 'Bersihkan Telinga',
                          subtitle: 'Periksa berkala',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '*Interval mandi dan potong kuku merupakan panduan umum, sesuaikan dengan jenis hewan, kondisi kulit, dan kebutuhan masing-masing.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openHistorySheet(BuildContext context, PetProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Consumer<PetProvider>(
        builder: (_, liveProvider, _) {
          final completed = liveProvider.completedSchedules;

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (_, scrollController) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Riwayat Selesai',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      Text(
                        '${completed.length} selesai',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: completed.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada jadwal yang selesai.',
                              style: TextStyle(color: AppTheme.textMuted),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: completed.length,
                            itemBuilder: (_, index) {
                              final item = completed[index];
                              final petName =
                                  liveProvider.findPetById(item.petId)?.name ??
                                  'Anabul';
                              final pickupLines = _extractPickupLines(item);

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    12,
                                    8,
                                    12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFE7F5EE),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: Color(0xFF2E8B6B),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '$petName • ${_cleanScheduleTitle(item.title)}',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.textDark,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${item.category} • ${_formatScheduleDate(item)}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.textMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE7F5EE),
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                              child: const Text(
                                                'Selesai',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF2E8B6B),
                                                ),
                                              ),
                                            ),
                                            if (pickupLines.isNotEmpty) ...[
                                              const SizedBox(height: 6),
                                              ...pickupLines.map(
                                                (line) => Text(
                                                  line,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppTheme.textDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Kembalikan ke jadwal aktif',
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(
                                          Icons.undo_rounded,
                                          size: 20,
                                        ),
                                        onPressed: () => _reopenSchedule(
                                          sheetContext,
                                          liveProvider,
                                          item,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openServiceSheet(
    BuildContext context,
    PetProvider provider,
    PetServiceItem item,
  ) {
    final accent = _serviceAccentColor(item);
    final tint = _serviceTintColor(item);
    const sageGreen = Color(0xFF2E8B6B);
    const sageTint = Color(0xFFE1F5EB);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _PastelAssetBox(
                  assetPath: item.assetPath,
                  bgColor: tint,
                  accentColor: accent,
                  size: 56,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        'Mulai dari ${item.startingPrice}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...item.subServices.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openBookingFormDialog(
                      context,
                      provider,
                      item,
                      initialTitle: sub.title,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sub.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              Text(
                                sub.description,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              ServiceCatalog.healthNote,
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: sageTint,
                      foregroundColor: sageGreen,
                      side: const BorderSide(color: sageGreen, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openServiceQueueSheet(context, item);
                    },
                    child: const Text(
                      'Buka Antrean',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: sageGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openBookingFormDialog(context, provider, item);
                    },
                    child: const Text(
                      'Daftar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredServices = _query.trim().isEmpty
        ? ServiceCatalog.services
        : ServiceCatalog.services.where((s) {
            final q = _query.toLowerCase();
            return s.name.toLowerCase().contains(q) ||
                s.shortDesc.toLowerCase().contains(q) ||
                s.subServices.any(
                  (sub) =>
                      sub.title.toLowerCase().contains(q) ||
                      sub.description.toLowerCase().contains(q),
                );
          }).toList();

    return Consumer<PetProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: provider.loadAll,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final petsCount = provider.allPets.length;
        final activeCount = provider.activeSchedules.length;
        final completedCount = provider.completedSchedules.length;
        final hasNotif =
            provider.activeSchedules.isNotEmpty ||
            provider.completedSchedules.isNotEmpty;

        return RefreshIndicator(
          onRefresh: provider.loadAll,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      ServiceCatalog.logoAsset,
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE5E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.pets_rounded,
                          color: AppTheme.peach,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'PetCare',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () => _openNotificationsSheet(context, provider),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_none_rounded),
                        if (hasNotif)
                          Positioned(
                            right: 1,
                            top: 1,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD94E82),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD8C8), Color(0xFFFFEED6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, Amanda! 🐾',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Jaga kesehatan, grooming, dan penitipan anabul hari ini.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Image.asset(
                      'assets/images/maskot_kucing_oranye.png',
                      width: 66,
                      height: 66,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _query = val),
                decoration: InputDecoration(
                  hintText: 'Cari layanan (grooming, hotel, vaksin...)',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _QuickStatButton(
                      count: '$petsCount',
                      label: 'Anabul',
                      icon: Icons.pets_rounded,
                      bgColor: const Color(0xFFFFE5E2),
                      borderColor: AppTheme.peach.withValues(alpha: 0.45),
                      accentColor: const Color(0xFFB85A5A),
                      onTap: widget.onSeeAllPets,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _QuickStatButton(
                      count: '$activeCount',
                      label: 'Jadwal',
                      icon: Icons.event_available_rounded,
                      bgColor: const Color(0xFFDDF5EA),
                      borderColor: const Color(0xFF2E8B6B).withValues(alpha: 0.35),
                      accentColor: const Color(0xFF2E8B6B),
                      onTap: widget.onSeeSchedules ?? widget.onSeeAllPets,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _QuickStatButton(
                      count: '$completedCount',
                      label: 'Riwayat',
                      icon: Icons.history_rounded,
                      bgColor: const Color(0xFFFFDDD4),
                      borderColor: AppTheme.peach.withValues(alpha: 0.45),
                      accentColor: const Color(0xFFB85A5A),
                      onTap: () => _openHistorySheet(context, provider),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Layanan PetCare',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredServices.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.86,
                ),
                itemBuilder: (context, index) {
                  final item = filteredServices[index];
                  return _ServiceTile(
                    item: item,
                    accentColor: _serviceAccentColor(item),
                    tintColor: _serviceTintColor(item),
                    onTap: () => _openServiceSheet(context, provider, item),
                  );
                },
              ),
              const SizedBox(height: 16),
              Material(
                color: const Color(0xFFFFF3E6),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _openRoutineCareSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFE5E2), Color(0xFFFFF4E6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/banner_perawatan.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.favorite_rounded,
                              color: AppTheme.peach,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Perawatan terbaik untuk si kecil',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Cek catatan medis, jadwal vaksin, dan grooming.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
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
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookingDraft {
  final int petId;
  final String petName;
  final String ownerName;
  final String species;
  final String breed;
  final String gender;
  final String detailService;
  final String ageText;
  final String weightText;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime startDate;
  final DateTime? endDate;
  final String note;

  const _BookingDraft({
    required this.petId,
    required this.petName,
    required this.ownerName,
    required this.species,
    required this.breed,
    required this.gender,
    required this.detailService,
    required this.ageText,
    required this.weightText,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.startDate,
    required this.endDate,
    required this.note,
  });
}

class _BookingServiceDialog extends StatefulWidget {
  final PetServiceItem service;
  final List<Pet> pets;
  final String? initialTitle;
  final Color accentColor;
  final Color tintColor;

  const _BookingServiceDialog({
    required this.service,
    required this.pets,
    this.initialTitle,
    required this.accentColor,
    required this.tintColor,
  });

  @override
  State<_BookingServiceDialog> createState() => _BookingServiceDialogState();
}

class _BookingServiceDialogState extends State<_BookingServiceDialog> {
  static const List<String> _speciesOptions = [
    'Kucing',
    'Anjing',
    'Burung',
    'Lainnya',
  ];
  static const List<String> _genderOptions = ['Betina', 'Jantan'];
  static const List<String> _ageUnits = ['Tahun', 'Bulan'];
  static const List<String> _paymentMethods = [
    'QRIS',
    'Transfer Bank',
    'E-Wallet',
    'Tunai',
  ];
  static const List<String> _paymentStatuses = [
    'Belum Bayar',
    'DP',
    'Lunas',
  ];

  final _formKey = GlobalKey<FormState>();
  final _petNameController = TextEditingController();
  final _ownerController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _noteController = TextEditingController();

  late String _selectedDetail;
  String _selectedSpecies = _speciesOptions.first;
  String _selectedGender = _genderOptions.first;
  String _selectedAgeUnit = _ageUnits.first;
  String _paymentMethod = _paymentMethods.first;
  String _paymentStatus = _paymentStatuses.first;
  bool _isKg = true;

  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  List<String> get _detailOptions {
    final opts = widget.service.subServices
        .map((s) => s.title.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (opts.isEmpty) return [widget.service.name];
    return opts;
  }

  @override
  void initState() {
    super.initState();
    final opts = _detailOptions;
    final initial = widget.initialTitle?.trim();
    _selectedDetail =
        (initial != null && opts.contains(initial)) ? initial : opts.first;
  }

  @override
  void dispose() {
    _petNameController.dispose();
    _ownerController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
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

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    required Color sageGreen,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: sageGreen),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: sageGreen.withValues(alpha: 0.65)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: sageGreen.withValues(alpha: 0.55)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: sageGreen, width: 1.6),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final validPets = widget.pets.where((p) => p.id != null).toList();
    if (validPets.isEmpty) return;

    final petName = _petNameController.text.trim();
    final matchedPet = validPets.cast<Pet?>().firstWhere(
          (p) => p!.name.trim().toLowerCase() == petName.toLowerCase(),
          orElse: () => validPets.first,
        )!;

    final ageRaw = _ageController.text.trim();
    final weightRaw = _weightController.text.trim();

    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(
      _BookingDraft(
        petId: matchedPet.id!,
        petName: petName,
        ownerName: _ownerController.text.trim(),
        species: _selectedSpecies,
        breed: _breedController.text.trim(),
        gender: _selectedGender,
        detailService: _selectedDetail,
        ageText: ageRaw.isEmpty ? '' : '$ageRaw $_selectedAgeUnit',
        weightText: weightRaw.isEmpty ? '' : '$weightRaw ${_isKg ? 'kg' : 'g'}',
        paymentMethod: _paymentMethod,
        paymentStatus: _paymentStatus,
        startDate: _startDate,
        endDate: _endDate,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const sageGreen = Color(0xFF2E8B6B);
    const sageTint = Color(0xFFE1F5EB);

    return AlertDialog(
      backgroundColor: sageTint,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: sageGreen, width: 1.5),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar ${widget.service.name}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Mulai dari ${widget.service.startingPrice} • Layanan terkunci',
            style: const TextStyle(fontSize: 11.5, color: sageGreen),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _petNameController,
                  decoration: _fieldDecoration(
                    hint: 'Nama Anabul',
                    icon: Icons.pets_rounded,
                    sageGreen: sageGreen,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _ownerController,
                  decoration: _fieldDecoration(
                    hint: 'Nama Owner / Majikan',
                    icon: Icons.person_rounded,
                    sageGreen: sageGreen,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Detail Layanan',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDetail,
                  isExpanded: true,
                  decoration: _fieldDecoration(
                    hint: 'Detail Layanan',
                    icon: Icons.checklist_rounded,
                    sageGreen: sageGreen,
                  ),
                  items: _detailOptions
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(
                            d,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedDetail = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedSpecies,
                        isExpanded: true,
                        decoration: _fieldDecoration(
                          hint: 'Spesies',
                          icon: Icons.category_rounded,
                          sageGreen: sageGreen,
                        ),
                        items: _speciesOptions
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedSpecies = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedGender,
                        isExpanded: true,
                        decoration: _fieldDecoration(
                          hint: 'Gender',
                          icon: Icons.wc_rounded,
                          sageGreen: sageGreen,
                        ),
                        items: _genderOptions
                            .map(
                              (g) => DropdownMenuItem(
                                value: g,
                                child: Text(g, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedGender = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _breedController,
                  decoration: _fieldDecoration(
                    hint: 'Ras / Jenis',
                    icon: Icons.auto_awesome_rounded,
                    sageGreen: sageGreen,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                          hint: 'Usia',
                          icon: Icons.cake_rounded,
                          sageGreen: sageGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 118,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedAgeUnit,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: sageGreen.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                        items: _ageUnits
                            .map(
                              (u) => DropdownMenuItem(
                                value: u,
                                child: Text(u),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedAgeUnit = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _fieldDecoration(
                    hint: _isKg ? 'Berat (kg)' : 'Berat (g)',
                    icon: Icons.monitor_weight_rounded,
                    sageGreen: sageGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      'Satuan berat:',
                      style: TextStyle(fontSize: 12, color: AppTheme.textDark),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('g'),
                      selected: !_isKg,
                      selectedColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.6),
                      onSelected: (_) => setState(() => _isKg = false),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('✓ kg'),
                      selected: _isKg,
                      selectedColor: const Color(0xFFFFE5E2),
                      backgroundColor: Colors.white.withValues(alpha: 0.6),
                      onSelected: (_) => setState(() => _isKg = true),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Pembayaran',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMethod,
                        isExpanded: true,
                        decoration: _fieldDecoration(
                          hint: 'Metode',
                          icon: Icons.payments_rounded,
                          sageGreen: sageGreen,
                        ),
                        items: _paymentMethods
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(m, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _paymentMethod = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentStatus,
                        isExpanded: true,
                        decoration: _fieldDecoration(
                          hint: 'Status',
                          icon: Icons.receipt_long_rounded,
                          sageGreen: sageGreen,
                        ),
                        items: _paymentStatuses
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _paymentStatus = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(
                    Icons.calendar_today_rounded,
                    size: 20,
                    color: sageGreen,
                  ),
                  title: const Text(
                    'Tanggal Mulai',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    FormatHelper.formatDateIso(_toIsoDate(_startDate)),
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: _pickStart,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(
                    Icons.event_repeat_rounded,
                    size: 20,
                    color: sageGreen,
                  ),
                  title: const Text(
                    'Tanggal Selesai (Opsional)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _endDate == null
                        ? '1 hari'
                        : FormatHelper.formatDateIso(_toIsoDate(_endDate!)),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: _endDate == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(() => _endDate = null),
                        ),
                  onTap: _pickEnd,
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _noteController,
                  decoration: _fieldDecoration(
                    hint: 'Catatan (opsional)',
                    icon: Icons.notes_rounded,
                    sageGreen: sageGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: sageGreen),
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop();
          },
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: sageGreen,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: const Text('Simpan Pendaftaran'),
        ),
      ],
    );
  }
}

class _QuickStatButton extends StatelessWidget {
  final String count;
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickStatButton({
    required this.count,
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final PetServiceItem item;
  final Color accentColor;
  final Color tintColor;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.item,
    required this.accentColor,
    required this.tintColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tintColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PastelAssetBox(
                assetPath: item.assetPath,
                bgColor: Colors.white.withValues(alpha: 0.85),
                accentColor: accentColor,
                size: 46,
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PastelAssetBox extends StatelessWidget {
  final String assetPath;
  final Color bgColor;
  final Color accentColor;
  final double size;

  const _PastelAssetBox({
    required this.assetPath,
    required this.bgColor,
    required this.accentColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(
          Icons.pets_rounded,
          color: accentColor,
        ),
      ),
    );
  }
}

class _RoutineCareItem extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _RoutineCareItem({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}