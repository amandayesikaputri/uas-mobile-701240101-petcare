class CareSchedule {
  final int? id;
  final int petId;
  final String title; // Vaksin Rabies, Grooming, Makan, dll.
  final String category; // Vaksin, Grooming, Makan, Vitamin
  final String dateIso; // YYYY-MM-DD
  final String clinicOrNote;
  final bool isDone;

  const CareSchedule({
    this.id,
    required this.petId,
    required this.title,
    required this.category,
    required this.dateIso,
    this.clinicOrNote = '',
    this.isDone = false,
  });

  CareSchedule copyWith({
    int? id,
    int? petId,
    String? title,
    String? category,
    String? dateIso,
    String? clinicOrNote,
    bool? isDone,
  }) {
    return CareSchedule(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      category: category ?? this.category,
      dateIso: dateIso ?? this.dateIso,
      clinicOrNote: clinicOrNote ?? this.clinicOrNote,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pet_id': petId,
      'title': title,
      'category': category,
      'date_iso': dateIso,
      'clinic_or_note': clinicOrNote,
      'is_done': isDone ? 1 : 0,
    };
  }

  factory CareSchedule.fromMap(Map<String, dynamic> map) {
    return CareSchedule(
      id: map['id'] as int?,
      petId: (map['pet_id'] as int?) ?? 0,
      title: (map['title'] ?? '') as String,
      category: (map['category'] ?? 'Vaksin') as String,
      dateIso: (map['date_iso'] ?? '') as String,
      clinicOrNote: (map['clinic_or_note'] ?? '') as String,
      isDone: ((map['is_done'] as int?) ?? 0) == 1,
    );
  }
}