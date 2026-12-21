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
  late final TextEditingController _customSpeciesController;
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  late String _species;
  late String _gender;
  late String _weightUnit; // 'kg' atau 'g'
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

  bool get _isEdit => widget.initialPet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;

    _nameController = TextEditingController(text: pet?.name ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _ageController = TextEditingController(
      text: pet != null ? pet.ageYears.toString() : '',
    );

    final rawSpecies = pet?.species ?? 'Kucing';
    if (_speciesList.contains(rawSpecies)) {
      _species = rawSpecies;
      _customSpeciesController = TextEditingController();
    } else {
      // Kalau data lama menyimpan nama spesies custom langsung di pet.species
      _species = 'Lainnya';
      _customSpeciesController = TextEditingController(text: rawSpecies);
    }

    // Default satuan berat: Burung -> g, lainnya -> kg
    _weightUnit = _species == 'Burung' ? 'g' : 'kg';

    // Jika edit Burung dan weightKg < 1 (misal 0.085 kg), tampilkan sebagai 85 g
    final initialWeight = pet == null
        ? ''
        : (_species == 'Burung' && pet.weightKg < 1
            ? (pet.weightKg * 1000).toStringAsFixed(0)
            : pet.weightKg.toString());
    _weightController = TextEditingController(text: initialWeight);

    _notesController = TextEditingController(text: pet?.notes ?? '');
    _gender = _genderList.contains(pet?.gender) ? pet!.gender : 'Betina';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customSpeciesController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSpeciesChanged(String? val) {
    if (val == null) return;
    setState(() {
      _species = val;
      if (val == 'Burung') {
        _weightUnit = 'g';
      } else {
        _weightUnit = 'kg';
      }
    });
  }

  String? _validateRequiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  String? _validatePositiveNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return '$label harus lebih dari 0';
    }
    return null;
  }

  String _buildNotesWithCustomSpecies(String notes, String customSpecies) {
    final cleanNotes = notes.trim();
    if (_species != 'Lainnya' || customSpecies.isEmpty) return cleanNotes;
    final tag = 'Jenis: $customSpecies';
    if (cleanNotes.isEmpty) return tag;
    if (cleanNotes.toLowerCase().contains(customSpecies.toLowerCase())) {
      return cleanNotes;
    }
    return '$tag • $cleanNotes';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final age = double.parse(_ageController.text.trim().replaceAll(',', '.'));
    final rawWeight =
        double.parse(_weightController.text.trim().replaceAll(',', '.'));

    // Konversi gram ke kg untuk disimpan di weightKg
    final weightKg = _weightUnit == 'g' ? rawWeight / 1000.0 : rawWeight;

    final customSpecies = _customSpeciesController.text.trim();
    final speciesToSave = _species == 'Lainnya' ? 'Lainnya' : _species;
    final notesToSave =
        _buildNotesWithCustomSpecies(_notesController.text, customSpecies);

    final createdAt =
        widget.initialPet?.createdAt ?? DateTime.now().toIso8601String();

    final pet = Pet(
      id: widget.initialPet?.id,
      name: _nameController.text.trim(),
      species: speciesToSave,
      breed: _breedController.text.trim(),
      gender: _gender,
      ageYears: age,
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
            content: Text(provider.errorMessage ?? 'Gagal menyimpan data anabul.'),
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
            DropdownButtonFormField<String>(
              initialValue: _species,
              decoration: const InputDecoration(
                labelText: 'Spesies',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              items: _speciesList
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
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
              decoration: const InputDecoration(
                labelText: 'Jenis Kelamin',
                prefixIcon: Icon(Icons.wc_rounded),
              ),
              items: _genderList
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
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
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Usia (tahun)',
                      hintText: '0.5 atau 2',
                      prefixIcon: Icon(Icons.cake_rounded),
                    ),
                    validator: (v) => _validatePositiveNumber(v, 'Usia'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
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
                ),
              ],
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
            const SizedBox(height: 24),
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