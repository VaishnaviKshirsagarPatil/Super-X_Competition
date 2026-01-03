import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/GuideDashboard/guide_bottomnavigation.dart';

class GuideNotificationsScreen extends StatelessWidget {
  const GuideNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final guideId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
         shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) {
              return const GuideBottomnavigation();
            }));
          },
          child: const Icon(Icons.arrow_back),
        ),
        title: const Text("Notifications"),
        backgroundColor: const Color.fromARGB(255, 242, 120, 83),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('GuideBookings')
            .where('guideId', isEqualTo: guideId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange),
            );
          }

          final bookings = snapshot.data?.docs ?? [];

          if (bookings.isEmpty) {
            return const Center(
              child: Text(
                "No bookings found",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index].data() as Map<String, dynamic>;
              final bookingId = bookings[index].id;

              final userName = booking['userName'] ?? "Unknown User";
              final userPhone = booking['userPhone'] ?? "-";
              final fortName = booking['fortName']; // might be null
              final fortId = booking['fortId'];
              final date = booking['bookingDate'] != null
                  ? (booking['bookingDate'] as Timestamp).toDate()
                  : null;
              final status = booking['status'] ?? "pending";

              // ✅ If we already have fortName → show it
              if (fortName != null && fortName.isNotEmpty) {
                return _buildBookingCard(
                  context,
                  bookingId,
                  userName,
                  userPhone,
                  fortName,
                  date,
                  status,
                  booking,
                );
              }

              // ✅ Else fetch fort name using fortId
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('Forts')
                    .doc(fortId)
                    .get(),
                builder: (context, fortSnapshot) {
                  if (fortSnapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox.shrink();
                  }

                  final fortData =
                      fortSnapshot.data?.data() as Map<String, dynamic>?;
                  final fortNameFromDb = fortData?['name'] ?? "Unknown Fort";
log(fortNameFromDb);
                  return _buildBookingCard(
                    context,
                    bookingId,
                    userName,
                    userPhone,
                    fortNameFromDb,
                    date,
                    status,
                    booking,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBookingCard(
    BuildContext context,
    String bookingId,
    String userName,
    String userPhone,
    String fortName,
    DateTime? date,
    String status,
    Map<String, dynamic> booking,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Fort: $fortName",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text("User: $userName"),
            Text("Phone: $userPhone"),
            Text(
              "Date: ${date != null ? "${date.day}/${date.month}/${date.year}" : "-"}",
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (status == "pending")
                  ElevatedButton(
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('GuideBookings')
                          .doc(bookingId)
                          .update({
                        'status': 'accepted',
                        'timestamp': FieldValue.serverTimestamp(),
                      });

                      // Notify user
                      final userId = booking['userId'];
                      if (userId != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .collection('notifications')
                            .add({
                          'title': "Guide Accepted",
                          'message':
                              "Your booking for $fortName has been accepted by the guide.",
                          'timestamp': FieldValue.serverTimestamp(),
                          'status': 'accepted',
                          'bookingId': bookingId,
                          'fortId': booking['fortId'] ?? '',
                        });
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Booking accepted and user notified."),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Accept"),
                  ),
                if (status == "pending") const SizedBox(width: 10),
                if (status == "pending")
                  ElevatedButton(
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('GuideBookings')
                          .doc(bookingId)
                          .update({
                        'status': 'rejected',
                        'timestamp': FieldValue.serverTimestamp(),
                      });

                      // Notify user
                      final userId = booking['userId'];
                      if (userId != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .collection('notifications')
                            .add({
                          'title': "Guide Rejected",
                          'message':
                              "Your booking for $fortName has been rejected by the guide.",
                          'timestamp': FieldValue.serverTimestamp(),
                          'status': 'rejected',
                          'bookingId': bookingId,
                          'fortId': booking['fortId'] ?? '',
                        });
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Booking rejected and user notified."),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text("Reject"),
                  ),
                if (status != "pending")
                  Text(
                    status == "accepted" ? "✅ Accepted" : "❌ Rejected",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
