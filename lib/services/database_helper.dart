import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/care_schedule.dart';
import '../models/pet.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'petcare.db';
  static const int _dbVersion = 3;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        owner_name TEXT DEFAULT '',
        species TEXT NOT NULL,
        breed TEXT NOT NULL,
        gender TEXT NOT NULL,
        age_years REAL NOT NULL,
        weight_kg REAL NOT NULL,
        notes TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE care_schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        date_iso TEXT NOT NULL,
        end_date_iso TEXT,
        clinic_or_note TEXT DEFAULT '',
        is_done INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (pet_id) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE care_schedules ADD COLUMN end_date_iso TEXT',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE pets ADD COLUMN owner_name TEXT DEFAULT ''",
      );
    }
  }

  Future<void> _seedInitialData(Database db) async {
    final mochiId = await db.insert('pets', {
      'name': 'Mochi',
      'owner_name': 'Amanda',
      'species': 'Kucing',
      'breed': 'Persia',
      'gender': 'Betina',
      'age_years': 1.5,
      'weight_kg': 3.4,
      'notes': 'Suka disisir pelan, aman dengan makanan basah.',
      'created_at': '2026-12-18',
    });

    final miloId = await db.insert('pets', {
      'name': 'Milo',
      'owner_name': 'Budi',
      'species': 'Anjing',
      'breed': 'Poodle',
      'gender': 'Jantan',
      'age_years': 2.0,
      'weight_kg': 6.2,
      'notes': 'Butuh jalan sore rutin 20 menit.',
      'created_at': '2026-12-18',
    });

    await db.insert('care_schedules', {
      'pet_id': mochiId,
      'title': 'Vaksin Rabies',
      'category': 'Vaksin',
      'date_iso': '2026-12-19',
      'end_date_iso': null,
      'clinic_or_note': 'Klinik Hewan Sehat • 10:00',
      'is_done': 0,
    });

    await db.insert('care_schedules', {
      'pet_id': mochiId,
      'title': 'Grooming Mandi',
      'category': 'Grooming',
      'date_iso': '2026-12-20',
      'end_date_iso': '2026-12-21',
      'clinic_or_note': 'Salon Anabul Gemoy',
      'is_done': 0,
    });

    await db.insert('care_schedules', {
      'pet_id': miloId,
      'title': 'Vitamin Bulu',
      'category': 'Vitamin',
      'date_iso': '2026-12-22',
      'end_date_iso': null,
      'clinic_or_note': 'Pagi setelah makan',
      'is_done': 1,
    });
  }

  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
    await deleteDatabase(path);
    _database = await _initDatabase();
  }

  // --- CRUD Pets ---
  Future<List<Pet>> getPets() async {
    final db = await database;
    final rows = await db.query('pets', orderBy: 'id DESC');
    return rows.map(Pet.fromMap).toList();
  }

  Future<int> insertPet(Pet pet) async {
    final db = await database;
    final data = Map<String, dynamic>.from(pet.toMap())..remove('id');
    return db.insert('pets', data);
  }

  Future<int> updatePet(Pet pet) async {
    final db = await database;
    final data = Map<String, dynamic>.from(pet.toMap())..remove('id');
    return db.update(
      'pets',
      data,
      where: 'id = ?',
      whereArgs: [pet.id],
    );
  }

  Future<int> deletePet(int id) async {
    final db = await database;
    return db.delete('pets', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD Care Schedules ---
  Future<List<CareSchedule>> getSchedules({int? petId}) async {
    final db = await database;
    final rows = petId == null
        ? await db.query('care_schedules', orderBy: 'date_iso ASC, id DESC')
        : await db.query(
            'care_schedules',
            where: 'pet_id = ?',
            whereArgs: [petId],
            orderBy: 'date_iso ASC, id DESC',
          );
    return rows.map(CareSchedule.fromMap).toList();
  }

  Future<int> insertSchedule(CareSchedule schedule) async {
    final db = await database;
    final data = Map<String, dynamic>.from(schedule.toMap())..remove('id');
    return db.insert('care_schedules', data);
  }

  Future<int> updateSchedule(CareSchedule schedule) async {
    final db = await database;
    final data = Map<String, dynamic>.from(schedule.toMap())..remove('id');
    return db.update(
      'care_schedules',
      data,
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;
    return db.delete('care_schedules', where: 'id = ?', whereArgs: [id]);
  }
}