class FortModel {
  final String id;
  final String name;
  final String baseVillage;
  final String bestSeason;
  final String entry;
  final String description;
  final String touristAttraction;
  final String difficulty;
  final String city;
  final List<String> images;
  final double latitude;   // added
  final double longitude;  // added

  FortModel({
    required this.id,
    required this.name,
    required this.baseVillage,
    required this.bestSeason,
    required this.entry,
    required this.description,
    required this.touristAttraction,
    required this.difficulty,
    required this.city,
    required this.images,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'baseVillage': baseVillage,
      'bestSeason': bestSeason,
      'entry': entry,
      'description': description,
      'touristAttraction': touristAttraction,
      'difficulty': difficulty,
      'city': city,
      'images': images,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory FortModel.fromMap(String id, Map<String, dynamic> map) {
    return FortModel(
      id: id,
      name: map['name'] ?? '',
      baseVillage: map['baseVillage'] ?? '',
      bestSeason: map['bestSeason'] ?? '',
      entry: map['entry'] ?? '',
      description: map['description'] ?? '',
      touristAttraction: map['touristAttraction'] ?? '',
      difficulty: map['difficulty'] ?? '',
      city: map['city'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      latitude: map['latitude'] != null ? map['latitude'].toDouble() : 0.0,
      longitude: map['longitude'] != null ? map['longitude'].toDouble() : 0.0,
    );
  }
}
