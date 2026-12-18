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
          pet.breed.toLowerCase().contains(q);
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

  Future<void> addPet(Pet pet) async {
    await _db.insertPet(pet);
    await loadAll();
  }

  Future<void> updatePet(Pet pet) async {
    await _db.updatePet(pet);
    await loadAll();
  }

  Future<void> deletePet(int id) async {
    await _db.deletePet(id);
    await loadAll();
  }

  Future<void> addSchedule(CareSchedule schedule) async {
    await _db.insertSchedule(schedule);
    await loadAll();
  }

  Future<void> toggleScheduleDone(CareSchedule schedule) async {
    await _db.updateSchedule(schedule.copyWith(isDone: !schedule.isDone));
    await loadAll();
  }

  Future<void> deleteSchedule(int id) async {
    await _db.deleteSchedule(id);
    await loadAll();
  }
}