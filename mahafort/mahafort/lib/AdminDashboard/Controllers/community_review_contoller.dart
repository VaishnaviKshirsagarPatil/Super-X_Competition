import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add review to Firestore
  Future<void> addReview(Map<String, dynamic> reviewData) async {
    await _firestore.collection('reviews').add({
      ...reviewData,
      'createdAt': FieldValue.serverTimestamp(),
      'likes': 0,
      'isLiked': false,
      'replies': [],
    });
  }

  // Add reply to review
  Future<void> addReply(String reviewId, Map<String, String> reply) async {
    await _firestore.collection('reviews').doc(reviewId).update({
      'replies': FieldValue.arrayUnion([reply])
    });
  }

  // Get reviews stream
  Stream<List<Map<String, dynamic>>> getReviews() {
    return _firestore
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }
}
