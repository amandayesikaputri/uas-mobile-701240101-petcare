import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/care_schedule.dart';
import '../providers/pet_provider.dart';
import '../services/format_helper.dart';
import '../theme/app_theme.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  String _cleanTitle(String raw) {
    final trimmed = raw.trim();
    return trimmed.toLowerCase() == 'groominh' ? 'Grooming' : trimmed;
  }

  String _cleanNoteForQueue(String raw) {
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

  Future<void> _setStatus(
    PetProvider provider,
    CareSchedule item,
    String status,
  ) async {
    final baseNote = _cleanNoteForQueue(item.clinicOrNote);
    final updatedNote =
        baseNote.isEmpty ? 'Status: $status' : 'Status: $status • $baseNote';

    await provider.updateSchedule(
      item.copyWith(
        isDone: false,
        clinicOrNote: updatedNote,
      ),
    );
  }

  Future<void> _confirmDone(
    BuildContext context,
    PetProvider provider,
    CareSchedule schedule,
  ) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final picker = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Selesaikan Jadwal'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_cleanTitle(schedule.title)} • ${schedule.category}',
                style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Nama penjemput',
                  hintText: 'Contoh: Budi (pemilik)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Simpan & Selesai'),
          ),
        ],
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    if (picker == null || !context.mounted) return;

    final baseNote = _cleanNoteForQueue(schedule.clinicOrNote);
    final pickupText = 'Dijemput oleh: $picker';
    final mergedNote =
        baseNote.isEmpty ? pickupText : '$baseNote • $pickupText';

    await provider.completeScheduleWithPickup(
      schedule.copyWith(clinicOrNote: mergedNote),
      pickedUpBy: picker,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_cleanTitle(schedule.title)} selesai & masuk Riwayat.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Antrean Jadwal'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Menunggu'),
              Tab(text: 'Sedang dikerjakan'),
            ],
          ),
        ),
        body: Consumer<PetProvider>(
          builder: (context, provider, _) {
            return TabBarView(
              children: [
                _ScheduleList(
                  items: provider.waitingSchedules,
                  emptyText: 'Tidak ada jadwal menunggu.',
                  badgeText: 'Menunggu',
                  badgeBg: const Color(0xFFFFF3D6),
                  badgeFg: const Color(0xFFB88424),
                  actionLabel: 'Mulai kerjakan',
                  onAction: (item) =>
                      _setStatus(provider, item, 'Sedang dikerjakan'),
                  onDone: (item) => _confirmDone(context, provider, item),
                  cleanTitle: _cleanTitle,
                  cleanNote: _cleanNoteForQueue,
                ),
                _ScheduleList(
                  items: provider.inProgressSchedules,
                  emptyText: 'Tidak ada jadwal yang sedang dikerjakan.',
                  badgeText: 'Sedang dikerjakan',
                  badgeBg: const Color(0xFFE3F2FD),
                  badgeFg: const Color(0xFF2563EB),
                  actionLabel: 'Tunda (Menunggu)',
                  onAction: (item) => _setStatus(provider, item, 'Menunggu'),
                  onDone: (item) => _confirmDone(context, provider, item),
                  cleanTitle: _cleanTitle,
                  cleanNote: _cleanNoteForQueue,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ScheduleList extends StatelessWidget {
  final List<CareSchedule> items;
  final String emptyText;
  final String badgeText;
  final Color badgeBg;
  final Color badgeFg;
  final String actionLabel;
  final Future<void> Function(CareSchedule item) onAction;
  final Future<void> Function(CareSchedule item) onDone;
  final String Function(String raw) cleanTitle;
  final String Function(String raw) cleanNote;

  const _ScheduleList({
    required this.items,
    required this.emptyText,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeFg,
    required this.actionLabel,
    required this.onAction,
    required this.onDone,
    required this.cleanTitle,
    required this.cleanNote,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          emptyText,
          style: const TextStyle(color: AppTheme.textMuted),
        ),
      );
    }

    final provider = context.read<PetProvider>();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final petName = provider.findPetById(item.petId)?.name ?? 'Anabul';
        final note = cleanNote(item.clinicOrNote);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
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
                        '$petName • ${cleanTitle(item.title)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.category} • ${FormatHelper.formatDateIso(item.dateIso)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => onAction(item),
                        child: Text(actionLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => onDone(item),
                        child: const Text('Selesai'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}