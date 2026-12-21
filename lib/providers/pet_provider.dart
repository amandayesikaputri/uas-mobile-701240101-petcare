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
          pet.breed.toLowerCase().contains(q) ||
          pet.notes.toLowerCase().contains(q);
      return matchesSpecies && matchesQuery;
    }).toList();
  }

  List<CareSchedule> get upcomingSchedules {
    return _schedules.where((s) => !s.isDone).toList();
  }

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

  Future<bool> toggleScheduleDone(CareSchedule schedule) async {
    try {
      _errorMessage = null;
      await _db.updateSchedule(schedule.copyWith(isDone: !schedule.isDone));
      await loadAll();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui jadwal: $e';
      notifyListeners();
      return false;
    }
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