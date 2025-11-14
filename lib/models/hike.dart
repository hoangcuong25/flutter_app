class Hike {
  final int? id;
  final String name;
  final String location;
  final String date; // ISO string yyyy-MM-dd
  final bool parking;
  final String length; // e.g. "5 km"
  final String difficulty; // e.g. "Easy"
  final String? description;
  final String? extra1;
  final String? extra2;

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parking,
    required this.length,
    required this.difficulty,
    this.description,
    this.extra1,
    this.extra2,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'location': location,
    'date': date,
    'parking': parking ? 1 : 0,
    'length': length,
    'difficulty': difficulty,
    'description': description,
    'extra1': extra1,
    'extra2': extra2,
  };

  factory Hike.fromMap(Map<String, dynamic> m) => Hike(
    id: m['id'] as int?,
    name: m['name'] as String,
    location: m['location'] as String,
    date: m['date'] as String,
    parking: (m['parking'] as int) == 1,
    length: m['length'] as String,
    difficulty: m['difficulty'] as String,
    description: m['description'] as String?,
    extra1: m['extra1'] as String?,
    extra2: m['extra2'] as String?,
  );
}
