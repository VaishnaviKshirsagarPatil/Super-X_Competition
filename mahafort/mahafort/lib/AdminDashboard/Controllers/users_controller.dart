// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:mahafort/AdminDashboard/model/users_model.dart';

// class UserController {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   /// Get all users (role = user)
//   Stream<List<UsersModel>> getAllUsers() {
//     return _firestore
//         .collection('users')
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) => snapshot.docs.map((doc) {
//               final data = doc.data() as Map<String, dynamic>;
//               return UsersModel.fromMap(data, doc.id);
//             }).toList());
//   }

//   /// Save new user
//   Future<void> saveUserDoc({
//     required String uid,
//     required String username,
//     required String email,
//     required String city,
//     required String role,
//     String? profileImage,
//   }) async {
//     await _firestore.collection('users').doc(uid).set({
//       'username': username,
//       'email': email,
//       'city': city,
//       'role': role,
//       'profileImage': profileImage,
//       'createdAt': FieldValue.serverTimestamp(),
//       'lastLogin': FieldValue.serverTimestamp(), // 👈 track last login
//     });
//   }

//   /// Update last login
//   Future<void> updateLastLogin(String uid) async {
//     await _firestore
//         .collection('users')
//         .doc(uid)
//         .set({'lastLogin': FieldValue.serverTimestamp()}, SetOptions(merge: true));
//   }

//   /// Get active users in last 7 days
//   Future<int> getActiveUsersLast7Days() async {
//     final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
//     final snapshot = await _firestore
//         .collection('users')
//         .where('lastLogin', isGreaterThan: sevenDaysAgo)
//         .get();

//     return snapshot.docs.length;
//   }

//   /// Update profile image
//   Future<void> updateProfileImage({required String uid, required String imageUrl}) async {
//     await _firestore
//         .collection('users')
//         .doc(uid)
//         .set({'profileImage': imageUrl}, SetOptions(merge: true));
//   }

//   /// Delete user & profile image
//   Future<void> deleteUserAndData(String uid, String? imageUrl) async {
//     try {
//       if (imageUrl != null && imageUrl.isNotEmpty) {
//         try {
//           final ref = FirebaseStorage.instance.refFromURL(imageUrl);
//           await ref.delete();
//         } catch (e) {
//           print("⚠ No image found or already deleted: $e");
//         }
//       }
//       await _firestore.collection('users').doc(uid).delete();
//     } catch (e) {
//       print("❌ Error deleting user: $e");
//     }
//   }

//   /// Get user role
//   Future<String?> getUserRole(String uid) async {
//     final doc = await _firestore.collection('users').doc(uid).get();
//     if (doc.exists) {
//       final data = doc.data() as Map<String, dynamic>?;
//       return data?['role'] as String?;
//     }
//     return null;
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mahafort/AdminDashboard/model/users_model.dart';

class UserController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all users
  Stream<List<UsersModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return UsersModel.fromMap(data, doc.id);
            }).toList());
  }

  /// Save new user
  Future<void> saveUserDoc({
    required String uid,
    required String username,
    required String email,
    required String city,
    required String role,
    String? profileImage,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'username': username,
      'email': email,
      'city': city,
      'role': role,
      'profileImage': profileImage,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(), // Track last login
    });
  }

  /// Update last login
  Future<void> updateLastLogin(String uid) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .set({'lastLogin': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }

  /// Get active users in last 7 days
  Future<int> getActiveUsersLast7Days() async {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final snapshot = await _firestore
        .collection('users')
        .where('lastLogin', isGreaterThan: sevenDaysAgo)
        .get();

    return snapshot.docs.length;
  }

  /// ✅ Get total registered users
  Future<int> getTotalUserCount() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs.length;
  }

  /// Update profile image
  Future<void> updateProfileImage({required String uid, required String imageUrl}) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .set({'profileImage': imageUrl}, SetOptions(merge: true));
  }

  /// Delete user & profile image
  Future<void> deleteUserAndData(String uid, String? imageUrl) async {
    try {
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(imageUrl);
          await ref.delete();
        } catch (e) {
          print("⚠ No image found or already deleted: $e");
        }
      }
      await _firestore.collection('users').doc(uid).delete();
    } catch (e) {
      print("❌ Error deleting user: $e");
    }
  }

  /// Get user role
  Future<String?> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>?;
      return data?['role'] as String?;
    }
    return null;
  }
}