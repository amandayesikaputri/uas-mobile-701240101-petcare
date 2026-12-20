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
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  late String _species;
  late String _gender;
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
    _weightController = TextEditingController(
      text: pet != null ? pet.weightKg.toString() : '',
    );
    _notesController = TextEditingController(text: pet?.notes ?? '');
    _species = _speciesList.contains(pet?.species) ? pet!.species : 'Kucing';
    _gender = _genderList.contains(pet?.gender) ? pet!.gender : 'Betina';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final age = double.parse(_ageController.text.trim().replaceAll(',', '.'));
    final weight =
        double.parse(_weightController.text.trim().replaceAll(',', '.'));
    final createdAt =
        widget.initialPet?.createdAt ?? DateTime.now().toIso8601String();

    final pet = Pet(
      id: widget.initialPet?.id,
      name: _nameController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      gender: _gender,
      ageYears: age,
      weightKg: weight,
      notes: _notesController.text.trim(),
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
              onChanged: (val) {
                if (val != null) setState(() => _species = val);
              },
            ),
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
                    decoration: const InputDecoration(
                      labelText: 'Berat (kg)',
                      hintText: '3.4',
                      prefixIcon: Icon(Icons.monitor_weight_rounded),
                    ),
                    validator: (v) => _validatePositiveNumber(v, 'Berat'),
                  ),
                ),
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