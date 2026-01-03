class EventModel {
  final String id;
  final String title;
  final String date; // store as string or Timestamp
  final String location;
  final String phone;
  final String email;
  final String image;
  final String category;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.phone,
    required this.email,
    required this.image,
    required this.category,
  });

  // Convert EventModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date,
      'organizer': location,
      'phone': phone,
      'email': email,
      'image': image,
      'category': category,
    };
  }

  // Create EventModel from Firestore document
  factory EventModel.fromMap(String id, Map<String, dynamic> map) {
    return EventModel(
      id: id,
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      location: map['organizer'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      image: map['image'] ?? '',
      category: map['category'] ?? 'Cultural',
    );
  }
}
