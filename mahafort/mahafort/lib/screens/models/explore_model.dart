class FortModel {
  final String id;
  final String name;
  final List<String> images;
  final String difficulty;
  final double rating;
  final String city;
  final String entry;
  final double latitude;   // 🔹 Added
  final double longitude;  // 🔹 Added

  FortModel({
    required this.id,
    required this.name,
    required this.images,
    required this.difficulty,
    required this.rating,
    required this.city,
    required this.entry,
    required this.latitude,
    required this.longitude,
  });
}
