import 'package:cloud_firestore/cloud_firestore.dart';

class UsersModel {
  final String uid;
  final String username;
  final String city;
  final String email;
  final String role; // 👈 Added role
  final DateTime createdAt;
  final String? profileImage;

  UsersModel({
    required this.uid,
    required this.username,
    required this.city,
    required this.email,
    required this.role,
    required this.createdAt,
    this.profileImage,
  });

  factory UsersModel.fromMap(Map<String, dynamic> data, String docId) {
    final Timestamp? ts = data['createdAt'] as Timestamp?;
    return UsersModel(
      uid: docId,
      username: (data['username'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      role: (data['role'] ?? 'user') as String, // 👈 Default fallback
      createdAt: ts?.toDate() ?? DateTime.now(),
      profileImage: data['profileImage'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'city': city,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
      'profileImage': profileImage,
    };
  }
}
