// community_review_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  String id;
  String userName;
  String text;
  DateTime createdAt;
  int likes;
  bool isLiked;
  List<Map<String, String>> replies;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.text,
    required this.createdAt,
    this.likes = 0,
    this.isLiked = false,
    this.replies = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'userName': userName,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'likes': likes,
      'isLiked': isLiked,
      'replies': replies,
    };
  }

  factory ReviewModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      userName: data['userName'] ?? '',
      text: data['text'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      likes: data['likes'] ?? 0,
      isLiked: data['isLiked'] ?? false,
      replies: List<Map<String, String>>.from(
          (data['replies'] ?? []).map((r) => Map<String, String>.from(r))),
    );
  }
}
