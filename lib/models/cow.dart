class Cow {
  final String id;
  String name;
  String breed;
  String gender;
  int ageMonths;
  double weightKg;
  String status;
  String note;

  Cow({
    required this.id,
    required this.name,
    required this.breed,
    required this.gender,
    required this.ageMonths,
    required this.weightKg,
    required this.status,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'breed': breed,
        'gender': gender,
        'age_months': ageMonths,
        'weight_kg': weightKg,
        'status': status,
        'note': note,
      };

  factory Cow.fromMap(Map<dynamic, dynamic> map) => Cow(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        breed: map['breed']?.toString() ?? '',
        gender: map['gender']?.toString() ?? '',
        ageMonths: ((map['age_months'] ?? map['ageMonths']) as num?)?.toInt() ?? 0,
        weightKg: ((map['weight_kg'] ?? map['weightKg']) as num?)?.toDouble() ?? 0,
        status: map['status']?.toString() ?? 'Sehat',
        note: map['note']?.toString() ?? '',
      );
}
