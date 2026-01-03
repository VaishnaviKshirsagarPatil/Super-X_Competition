// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:mahafort/AdminDashboard/model/event_model.dart';

// class EventController {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   // Add new event
//   Future<void> addEvent(EventModel event) async {
//     await _db.collection('events').add(event.toMap());
//   }

//   // Update existing event
//   Future<void> updateEvent(String eventId, EventModel event) async {
//     await _db.collection('events').doc(eventId).update(event.toMap());
//   }

//   // Delete event
//   Future<void> deleteEvent(String eventId) async {
//     await _db.collection('events').doc(eventId).delete();
//   }

//   // Get all events as a stream
//   Stream<List<EventModel>> getAllEvents() {
//     return _db.collection('events').orderBy('date').snapshots().map(
//         (snapshot) => snapshot.docs
//             .map((doc) => EventModel.fromMap(doc.id, doc.data()))
//             .toList());
//   }

//   // Optional: Get events by category
//   Stream<List<EventModel>> getEventsByCategory(String category) {
//     return _db
//         .collection('events')
//         .where('category', isEqualTo: category)
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//             .map((doc) => EventModel.fromMap(doc.id, doc.data()))
//             .toList());
//   }

//   // Optional: Add participant to event
//   Future<void> joinEvent(String eventId, Map<String, dynamic> participant) async {
//     await _db
//         .collection('events')
//         .doc(eventId)
//         .collection('participants')
//         .add(participant);
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/model/event_model.dart';

class EventController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ➕ Add new event
  Future<void> addEvent(EventModel event) async {
    await _db.collection('events').add(event.toMap());
  }

  // 🔁 Update existing event
  Future<void> updateEvent(String eventId, EventModel event) async {
    await _db.collection('events').doc(eventId).update(event.toMap());
  }

  // ❌ Delete event
  Future<void> deleteEvent(String eventId) async {
    await _db.collection('events').doc(eventId).delete();
  }

  // 📡 Get all events as a stream
  Stream<List<EventModel>> getAllEvents() {
    return _db.collection('events').orderBy('date').snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // 🎯 Get events by category
  Stream<List<EventModel>> getEventsByCategory(String category) {
    return _db
        .collection('events')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // 🙋 Add participant to event
  Future<void> joinEvent(
      String eventId, Map<String, dynamic> participant) async {
    await _db
        .collection('events')
        .doc(eventId)
        .collection('participants')
        .add(participant);
  }

  // 🔢 Get live event count (for dashboard)
  Stream<int> getEventCountStream() {
    return _db.collection('events').snapshots().map((snapshot) {
      return snapshot.docs.length;
    });
  }

  // 🔢 Get total event count once
  Future<int> getTotalEventCount() async {
    final snapshot = await _db.collection('events').get();
    return snapshot.docs.length;
  }
}
