class CareSchedule {
  static const Object _unset = Object();

  final int? id;
  final int petId;
  final String title; // Vaksin Rabies, Grooming, Makan, Penitipan, dll.
  final String category; // Vaksin, Grooming, Makan, Vitamin, Penitipan
  final String dateIso; // YYYY-MM-DD (tanggal mulai / utama)
  final String? endDateIso; // YYYY-MM-DD (opsional, untuk rentang tanggal)
  final String clinicOrNote;
  final bool isDone;

  const CareSchedule({
    this.id,
    required this.petId,
    required this.title,
    required this.category,
    required this.dateIso,
    this.endDateIso,
    this.clinicOrNote = '',
    this.isDone = false,
  });

  bool get hasDateRange =>
      endDateIso != null &&
      endDateIso!.trim().isNotEmpty &&
      endDateIso != dateIso;

  CareSchedule copyWith({
    int? id,
    int? petId,
    String? title,
    String? category,
    String? dateIso,
    Object? endDateIso = _unset,
    String? clinicOrNote,
    bool? isDone,
  }) {
    return CareSchedule(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      category: category ?? this.category,
      dateIso: dateIso ?? this.dateIso,
      endDateIso: identical(endDateIso, _unset)
          ? this.endDateIso
          : endDateIso as String?,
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
      'end_date_iso': endDateIso,
      'clinic_or_note': clinicOrNote,
      'is_done': isDone ? 1 : 0,
    };
  }

  factory CareSchedule.fromMap(Map<String, dynamic> map) {
    final rawEnd = map['end_date_iso'] as String?;
    return CareSchedule(
      id: map['id'] as int?,
      petId: (map['pet_id'] as int?) ?? 0,
      title: (map['title'] ?? '') as String,
      category: (map['category'] ?? 'Vaksin') as String,
      dateIso: (map['date_iso'] ?? '') as String,
      endDateIso: (rawEnd == null || rawEnd.trim().isEmpty) ? null : rawEnd,
      clinicOrNote: (map['clinic_or_note'] ?? '') as String,
      isDone: ((map['is_done'] as int?) ?? 0) == 1,
    );
  }
}