class Pet {
  final int? id;
  final String name;
  final String ownerName; // Nama majikan / yang mengantar
  final String species; // Kucing, Anjing, Burung, dll.
  final String breed;
  final String gender; // Betina, Jantan
  final double ageYears;
  final double weightKg;
  final String notes;
  final String createdAt;

  const Pet({
    this.id,
    required this.name,
    this.ownerName = '',
    required this.species,
    required this.breed,
    required this.gender,
    required this.ageYears,
    required this.weightKg,
    this.notes = '',
    required this.createdAt,
  });

  Pet copyWith({
    int? id,
    String? name,
    String? ownerName,
    String? species,
    String? breed,
    String? gender,
    double? ageYears,
    double? weightKg,
    String? notes,
    String? createdAt,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      ageYears: ageYears ?? this.ageYears,
      weightKg: weightKg ?? this.weightKg,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'owner_name': ownerName,
      'species': species,
      'breed': breed,
      'gender': gender,
      'age_years': ageYears,
      'weight_kg': weightKg,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      ownerName: (map['owner_name'] ?? '') as String,
      species: (map['species'] ?? 'Kucing') as String,
      breed: (map['breed'] ?? '') as String,
      gender: (map['gender'] ?? 'Betina') as String,
      ageYears: (map['age_years'] as num?)?.toDouble() ?? 0.0,
      weightKg: (map['weight_kg'] as num?)?.toDouble() ?? 0.0,
      notes: (map['notes'] ?? '') as String,
      createdAt: (map['created_at'] ?? '') as String,
    );
  }
}