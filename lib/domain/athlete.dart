class Athlete {
  Athlete({
    required this.id,
    required this.fullName,
    required this.birthDate,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final DateTime birthDate;
  final DateTime createdAt;

  Athlete copyWith({
    String? id,
    String? fullName,
    DateTime? birthDate,
    DateTime? createdAt,
  }) {
    return Athlete(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
