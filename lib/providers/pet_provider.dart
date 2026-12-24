import 'package:flutter/foundation.dart';
import '../models/care_schedule.dart';
import '../models/pet.dart';
import '../services/database_helper.dart';

class PetProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Pet> _pets = [];
  List<CareSchedule> _schedules = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedSpecies = 'Semua';

  List<Pet> get allPets => _pets;
  List<CareSchedule> get allSchedules => _schedules;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedSpecies => _selectedSpecies;

  List<Pet> get filteredPets {
    return _pets.where((pet) {
      final matchesSpecies =
          _selectedSpecies == 'Semua' || pet.species == _selectedSpecies;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          pet.name.toLowerCase().contains(q) ||
          pet.ownerName.toLowerCase().contains(q) ||
          pet.breed.toLowerCase().contains(q) ||
          pet.notes.toLowerCase().contains(q);
      return matchesSpecies && matchesQuery;
    }).toList();
  }

  List<CareSchedule> get activeSchedules {
    final list = _schedules.where((s) => !s.isDone).toList();
    list.sort((a, b) => a.dateIso.compareTo(b.dateIso));
    return list;
  }

  List<CareSchedule> get waitingSchedules {
    return activeSchedules.where((s) {
      final note = s.clinicOrNote.toLowerCase();
      return note.contains('status: menunggu') || note.contains('menunggu');
    }).toList();
  }

  List<CareSchedule> get inProgressSchedules {
    return activeSchedules.where((s) => !waitingSchedules.contains(s)).toList();
  }

  List<CareSchedule> get completedSchedules {
    final list = _schedules.where((s) => s.isDone).toList();
    list.sort((a, b) => b.dateIso.compareTo(a.dateIso));
    return list;
  }

  List<CareSchedule> get upcomingSchedules => activeSchedules;

  List<CareSchedule> schedulesForPet(int petId) {
    return _schedules.where((s) => s.petId == petId).toList();
  }

  Pet? findPetById(int petId) {
    try {
      return _pets.firstWhere((p) => p.id == petId);
    } catch (_) {
      return null;
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedSpecies(String species) {
    _selectedSpecies = species;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pets = await _db.getPets();
      _schedules = await _db.getSchedules();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPet(Pet pet) async {
    try {
      _errorMessage = null;
      await _db.insertPet(pet);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah anabul: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePet(Pet pet) async {
    try {
      _errorMessage = null;
      await _db.updatePet(pet);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui anabul: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePet(int id) async {
    try {
      _errorMessage = null;
      await _db.deletePet(id);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus anabul: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addSchedule(CareSchedule schedule) async {
    try {
      _errorMessage = null;
      await _db.insertSchedule(schedule);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSchedule(CareSchedule schedule) async {
    try {
      _errorMessage = null;
      await _db.updateSchedule(schedule);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui jadwal: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleScheduleDone(CareSchedule schedule) async {
    return updateSchedule(schedule.copyWith(isDone: !schedule.isDone));
  }

  Future<bool> completeScheduleWithPickup(
    CareSchedule schedule, {
    required String pickedUpBy,
  }) async {
    final cleanPicker = pickedUpBy.trim();
    final existingNote = schedule.clinicOrNote.trim();
    final pickupTag =
        cleanPicker.isEmpty ? '' : 'Dijemput oleh: $cleanPicker';

    final parts = existingNote
        .split(RegExp(r'\s*•\s*|\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !e.toLowerCase().startsWith('status:'))
        .toList();

    if (pickupTag.isNotEmpty &&
        !parts.any((e) => e.toLowerCase() == pickupTag.toLowerCase())) {
      parts.add(pickupTag);
    }

    return updateSchedule(
      schedule.copyWith(
        isDone: true,
        clinicOrNote: parts.join(' • '),
      ),
    );
  }

  Future<bool> setScheduleStatus(
    CareSchedule schedule, {
    required String status,
    String? pickedUpBy,
  }) async {
    final clean = status.trim();
    if (clean.toLowerCase() == 'selesai') {
      return completeScheduleWithPickup(
        schedule,
        pickedUpBy: pickedUpBy ?? '',
      );
    }

    final parts = schedule.clinicOrNote
        .split(RegExp(r'\s*•\s*|\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !e.toLowerCase().startsWith('status:'))
        .toList()
      ..insert(0, 'Status: $clean');

    return updateSchedule(
      schedule.copyWith(
        isDone: false,
        clinicOrNote: parts.join(' • '),
      ),
    );
  }

  Future<bool> deleteSchedule(int id) async {
    try {
      _errorMessage = null;
      await _db.deleteSchedule(id);
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus jadwal: $e';
      notifyListeners();
      return false;
    }
  }
}