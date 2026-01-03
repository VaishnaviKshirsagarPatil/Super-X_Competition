import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/event_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Return Stream of EventModel
  Stream<List<EventModel>> getEventsByCategory(String category) {
    return _db.collection(category).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return EventModel(
          id: doc.id,
          title: data['title'] ?? '',
          date: data['date'] ?? '',
          location: data['organizer'] ?? '',
          phone: data['phone'] ?? '',
          email: data['email'] ?? '',
          image: data['image'] ?? '',
          category: data['category'] ?? '',
        );
      }).toList();
    });
  }

  // Add participant to the event
  Future<void> joinEvent(String eventId, String category, Map<String, dynamic> participant) async {
    await _db
        .collection(category)
        .doc(eventId)
        .collection('participants')
        .add(participant);
  }
}
