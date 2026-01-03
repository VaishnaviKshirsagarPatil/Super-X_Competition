import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/addfort_model.dart';

class FortController {
  final CollectionReference fortsRef =
      FirebaseFirestore.instance.collection('forts');

  // ✅ Add fort with timestamp
  Future<void> addFortWithTimestamp(FortModel fort) async {
    await fortsRef.add({
      ...fort.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ✅ Update fort
  Future<void> updateFort(FortModel fort) async {
    await fortsRef.doc(fort.id).update(fort.toMap());
  }

  // ✅ Delete fort
  Future<void> deleteFort(String id) async {
    await fortsRef.doc(id).delete();
  }

  // ✅ Get forts stream (for list)
  Stream<List<FortModel>> getFortsStream() {
    return fortsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return FortModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // ✅ Total fort count stream (Realtime)
  Stream<int> getFortCountStream() {
    return fortsRef.snapshots().map((snapshot) => snapshot.docs.length);
  }

  // ✅ 👉 नवीन फंक्शन — चालू महिन्यात किती forts add झाले ते मिळवण्यासाठी
  Future<int> getMonthlyFortCount() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    final querySnapshot = await fortsRef
        .where('createdAt', isGreaterThanOrEqualTo: startOfMonth)
        .where('createdAt', isLessThan: endOfMonth)
        .get();

    return querySnapshot.docs.length;
  }
}
