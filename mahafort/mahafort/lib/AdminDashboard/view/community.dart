import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class Community extends StatefulWidget {
  const Community({super.key});

  @override
  State<Community> createState() => _CommunityState();
}

class _CommunityState extends State<Community> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Track which reviews have replies expanded
  final Map<String, bool> _repliesExpanded = {};

  /// Delete a review
  Future<void> _deleteReview(String id) async {
    await _firestore.collection('reviews').doc(id).delete();
  }

  /// Delete a reply from a review
  Future<void> _deleteReply(String reviewId, Map<String, dynamic> reply) async {
    await _firestore.collection('reviews').doc(reviewId).update({
      'replies': FieldValue.arrayRemove([reply])
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Community Management"),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
      ),
      body: Container(
        color: Colors.grey[100],
        child: StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('reviews')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final reviewDocs = snapshot.data!.docs;
            if (reviewDocs.isEmpty) {
              return const Center(child: Text("No reviews found."));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: reviewDocs.length,
              itemBuilder: (context, index) {
                final review =
                    reviewDocs[index].data() as Map<String, dynamic>;
                final reviewId = reviewDocs[index].id;
                final replies =
                    List<Map<String, dynamic>>.from(review['replies'] ?? []);
                final isExpanded = _repliesExpanded[reviewId] ?? false;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Review main info
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orangeAccent,
                            child: Text(
                              review['userName']?[0] ?? '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            review['userName'] ?? '',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            review['text'] ?? '',
                            style: GoogleFonts.poppins(),
                          ),
                          trailing: IconButton(
                            icon:
                                const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => _deleteReview(reviewId),
                          ),
                        ),

                        // Toggle replies button
                        if (replies.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  _repliesExpanded[reviewId] = !isExpanded;
                                });
                              },
                              child: Text(
                                isExpanded
                                    ? "Hide Replies (${replies.length})"
                                    : "View Replies (${replies.length})",
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: Colors.blue),
                              ),
                            ),
                          ),

                        // Replies Section
                        if (isExpanded)
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: replies.length,
                            itemBuilder: (context, replyIndex) {
                              final reply = replies[replyIndex];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.greenAccent,
                                  child: Text(
                                    reply['replier']?[0] ?? '?',
                                    style:
                                        const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(
                                  reply['replier'] ?? '',
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Text(
                                  reply['text'] ?? '',
                                  style:
                                      GoogleFonts.poppins(fontSize: 13),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  onPressed: () =>
                                      _deleteReply(reviewId, reply),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
