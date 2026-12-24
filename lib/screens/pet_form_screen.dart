import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../theme/app_theme.dart';

class PetFormScreen extends StatefulWidget {
  final Pet? initialPet;

  const PetFormScreen({super.key, this.initialPet});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ownerController;
  late final TextEditingController _customSpeciesController;
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  late String _species;
  late String _gender;
  late String _ageUnit; // 'Tahun' atau 'Bulan'
  late String _weightUnit; // 'kg' atau 'g'
  late String _serviceCategory;
  late String _serviceDetail;
  bool _isSaving = false;

  static const List<String> _speciesList = [
    'Kucing',
    'Anjing',
    'Burung',
    'Lainnya',
  ];

  static const List<String> _genderList = [
    'Betina',
    'Jantan',
  ];

  static const List<String> _ageUnits = [
    'Tahun',
    'Bulan',
  ];

  static const Map<String, List<String>> _serviceOptions = {
    'Grooming': [
      'Mandi rutin & mandi obat',
      'Potong kuku & pembersihan telinga',
      'Cukur & rapikan bulu (styling)',
    ],
    'Pet Hotel & Daycare': [
      'Penitipan harian (daycare)',
      'Penitipan menginap (pet hotel)',
    ],
    'Kesehatan & Klinik': [
      'Konsultasi & pemeriksaan umum',
      'Vaksinasi & obat cacing',
      'Sterilisasi & tindakan medis',
      'Layanan panggilan ke rumah (home visit)',
    ],
    'Pet Shop': [
      'Makanan, camilan & vitamin',
      'Perlengkapan harian (pasir, kandang, leash)',
    ],
    'Pet Taxi': [
      'Antar-jemput hewan ke lokasi',
    ],
    'Training & Titip Singkat': [
      'Pelatihan dasar & dog walking',
      'Titip singkat (1 jam / carrier)',
    ],
  };

  bool get _isEdit => widget.initialPet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;

    _nameController = TextEditingController(text: pet?.name ?? '');
    _ownerController = TextEditingController(text: pet?.ownerName ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');

    if (pet == null) {
      _ageUnit = 'Tahun';
      _ageController = TextEditingController();
    } else if (pet.ageYears > 0 && pet.ageYears < 1) {
      _ageUnit = 'Bulan';
      final months = (pet.ageYears * 12).round();
      _ageController = TextEditingController(
        text: (months > 0 ? months : 1).toString(),
      );
    } else {
      _ageUnit = 'Tahun';
      _ageController = TextEditingController(text: _formatNumber(pet.ageYears));
    }

    final rawSpecies = pet?.species ?? 'Kucing';
    if (_speciesList.contains(rawSpecies)) {
      _species = rawSpecies;
      _customSpeciesController = TextEditingController();
    } else {
      _species = 'Lainnya';
      _customSpeciesController = TextEditingController(text: rawSpecies);
    }

    _weightUnit = _species == 'Burung' ? 'g' : 'kg';

    final initialWeight = pet == null
        ? ''
        : (_species == 'Burung' && pet.weightKg < 1
            ? (pet.weightKg * 1000).round().toString()
            : _formatNumber(pet.weightKg));
    _weightController = TextEditingController(text: initialWeight);

    _notesController = TextEditingController(text: pet?.notes ?? '');
    _gender = _genderList.contains(pet?.gender) ? pet!.gender : 'Betina';

    _serviceCategory = _serviceOptions.keys.first;
    _serviceDetail = _serviceOptions[_serviceCategory]!.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerController.dispose();
    _customSpeciesController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  double? _parseDecimal(String? value) {
    if (value == null) return null;
    final cleaned = value.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  void _onSpeciesChanged(String? val) {
    if (val == null) return;
    setState(() {
      _species = val;
      _weightUnit = val == 'Burung' ? 'g' : 'kg';
    });
  }

  String? _validateRequiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  String? _validatePositiveNumber(String? value, String label) {
    final parsed = _parseDecimal(value);
    if (parsed == null) {
      return '$label wajib diisi';
    }
    if (parsed <= 0) {
      return '$label harus lebih dari 0';
    }
    return null;
  }

  String _buildNotesWithDetails(String notes, String customSpecies) {
    final parts = <String>[
      'Layanan: $_serviceCategory - $_serviceDetail',
    ];

    if (_species == 'Lainnya' && customSpecies.isNotEmpty) {
      parts.add('Jenis: $customSpecies');
    }

    final cleanNotes = notes.trim();
    if (cleanNotes.isNotEmpty) {
      parts.add(cleanNotes);
    }

    return parts.join(' • ');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final rawAge = _parseDecimal(_ageController.text)!;
    final ageYears = _ageUnit == 'Bulan' ? rawAge / 12.0 : rawAge;

    final rawWeight = _parseDecimal(_weightController.text)!;
    final weightKg = _weightUnit == 'g' ? rawWeight / 1000.0 : rawWeight;

    final customSpecies = _customSpeciesController.text.trim();
    final notesToSave =
        _buildNotesWithDetails(_notesController.text, customSpecies);

    final createdAt =
        widget.initialPet?.createdAt ?? DateTime.now().toIso8601String();

    final pet = Pet(
      id: widget.initialPet?.id,
      name: _nameController.text.trim(),
      ownerName: _ownerController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      gender: _gender,
      ageYears: ageYears,
      weightKg: weightKg,
      notes: notesToSave,
      createdAt: createdAt,
    );

    final provider = context.read<PetProvider>();

    try {
      final dynamic result = _isEdit
          ? await (provider.updatePet(pet) as dynamic)
          : await (provider.addPet(pet) as dynamic);

      if (!mounted) return;
      setState(() => _isSaving = false);

      final ok = result is bool ? result : true;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Data ${pet.name} berhasil diperbarui!'
                  : '${pet.name} berhasil ditambahkan!',
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(provider.errorMessage ?? 'Gagal menyimpan data anabul.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan data anabul: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBird = _species == 'Burung';
    final isOther = _species == 'Lainnya';
    final isMonths = _ageUnit == 'Bulan';
    final subServices = _serviceOptions[_serviceCategory]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Anabul' : 'Tambah Anabul'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Anabul',
                hintText: 'Contoh: Mochi',
                prefixIcon: Icon(Icons.pets_rounded),
              ),
              validator: (v) => _validateRequiredText(v, 'Nama anabul'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _ownerController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Owner / Majikan',
                hintText: 'Contoh: Amanda',
                prefixIcon: Icon(Icons.person_rounded),
              ),
              validator: (v) => _validateRequiredText(v, 'Nama owner'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _serviceCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Pilihan Layanan',
                prefixIcon: Icon(Icons.spa_rounded),
              ),
              items: _serviceOptions.keys
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        s,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _serviceCategory = val;
                  _serviceDetail = _serviceOptions[val]!.first;
                });
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _serviceDetail,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Detail Layanan',
                prefixIcon: Icon(Icons.checklist_rounded),
              ),
              items: subServices
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        s,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _serviceDetail = val);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _species,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Spesies',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              items: _speciesList
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        s,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _onSpeciesChanged,
            ),
            if (isOther) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _customSpeciesController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Keterangan Jenis Hewan (Lainnya)',
                  hintText: 'Contoh: Hamster, Kelinci, Sugar Glider',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
                validator: (v) =>
                    _validateRequiredText(v, 'Keterangan jenis hewan'),
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _breedController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Ras / Jenis',
                hintText: 'Contoh: British Shorthair',
                prefixIcon: Icon(Icons.auto_awesome_rounded),
              ),
              validator: (v) => _validateRequiredText(v, 'Ras / jenis'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _gender,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Jenis Kelamin',
                prefixIcon: Icon(Icons.wc_rounded),
              ),
              items: _genderList
                  .map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(
                        g,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _gender = val);
              },
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Usia',
                      hintText: isMonths ? 'Contoh: 6' : 'Contoh: 2',
                      prefixIcon: const Icon(Icons.cake_rounded),
                    ),
                    validator: (v) => _validatePositiveNumber(v, 'Usia'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _ageUnit,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                    ),
                    items: _ageUnits
                        .map(
                          (u) => DropdownMenuItem(
                            value: u,
                            child: Text(
                              u,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _ageUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Berat ($_weightUnit)',
                hintText: _weightUnit == 'g' ? '85' : '3.4',
                prefixIcon: const Icon(Icons.monitor_weight_rounded),
              ),
              validator: (v) => _validatePositiveNumber(v, 'Berat'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'Satuan berat:',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('g'),
                  selected: _weightUnit == 'g',
                  onSelected: (_) => setState(() => _weightUnit = 'g'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text('kg'),
                  selected: _weightUnit == 'kg',
                  onSelected: (_) => setState(() => _weightUnit = 'kg'),
                ),
                if (isBird) ...[
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Otomatis g untuk burung',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Alergi makanan, karakter, dll.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Catatan: pastikan anabul sehat serta bebas kutu atau jamur menular sebelum grooming atau penitipan.',
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.textDark,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Anabul'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}