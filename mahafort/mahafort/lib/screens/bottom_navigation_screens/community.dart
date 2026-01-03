import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mahafort/screens/home/bottomnevigation.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(home: ReviewPhotoScreen()));
}

class Review {
  String id;
  final String userName;
  final String text;
  final DateTime createdAt;
  int likes;
  bool isLiked;
  List<Map<String, dynamic>> replies;

  Review({
    this.id = "",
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
      'createdAt': createdAt,
      'likes': likes,
      'isLiked': isLiked,
      'replies': replies,
    };
  }

  factory Review.fromMap(String id, Map<String, dynamic> map) {
    DateTime createdAt;
    if (map['createdAt'] is Timestamp) {
      createdAt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is String) {
      createdAt = DateTime.tryParse(map['createdAt']) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    return Review(
      id: id,
      userName: map['userName'] ?? '',
      text: map['text'] ?? '',
      createdAt: createdAt,
      likes: map['likes'] ?? 0,
      isLiked: map['isLiked'] ?? false,
      replies: List<Map<String, dynamic>>.from(map['replies'] ?? []),
    );
  }
}

class ReviewPhotoScreen extends StatefulWidget {
  @override
  _ReviewPhotoScreenState createState() => _ReviewPhotoScreenState();
}

class _ReviewPhotoScreenState extends State<ReviewPhotoScreen> {
  bool showReviews = true;
  final TextEditingController reviewController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final Map<int, TextEditingController> replyControllers = {};
  Map<String, dynamic>? loggedInUser;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _fetchLoggedInUser();
  }

  Future<void> _fetchLoggedInUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!mounted) return;
    if (userDoc.exists) {
      setState(() {
        loggedInUser = userDoc.data();
      });
    }
  }

  /// ---------- Pick & Upload Image ----------
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      File file = File(image.path);
      try {
        final fileName = DateTime.now().millisecondsSinceEpoch.toString();
        final ref = FirebaseStorage.instance.ref().child('photos/$fileName');
        await ref.putFile(file);
        final url = await ref.getDownloadURL();
        await FirebaseFirestore.instance.collection('photos').add({
          'url': url,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        print("❌ Error uploading photo: $e");
      }
    }
  }

  /// ---------- Add Review ----------
  void _addReview() async {
    if (reviewController.text.trim().isEmpty || loggedInUser == null) return;
    final reviewData = {
      'userName': loggedInUser!['username'] ?? 'Unknown',
      'text': reviewController.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'likes': 0,
      'isLiked': false,
      'replies': [],
    };
    reviewController.clear();
    await FirebaseFirestore.instance.collection('reviews').add(reviewData);
  }

  /// ---------- Toggle Like ----------
  void _toggleLike(Review review) async {
    review.isLiked = !review.isLiked;
    review.isLiked ? review.likes++ : review.likes--;
    if (review.id.isNotEmpty) {
      await _firestore.collection('reviews').doc(review.id).update({
        'likes': review.likes,
        'isLiked': review.isLiked,
      });
    }
    if (!mounted) return;
    setState(() {});
  }

  /// ---------- Reply BottomSheet ----------
  void _replyToReviewBottomSheet(Review review, int reviewIndex) {
  replyControllers[reviewIndex] ??= TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent, // 👈 For rounded/blurred look
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.8,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, (1 - value) * 50), // slide-up animation
              child: Opacity(opacity: value, child: child),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                children: [
                  // 🔸 Top handle bar
                  Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(top: 10, bottom: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      "Replies",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const Divider(height: 1),

                  // 🔹 Reply Stream
                  Expanded(
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('reviews')
                          .doc(review.id)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.deepOrange,
                            ),
                          );
                        }

                        final data =
                            snapshot.data!.data() as Map<String, dynamic>? ?? {};
                        final replies = List<Map<String, dynamic>>.from(
                            data['replies'] ?? []);

                        if (replies.isEmpty) {
                          return Center(
                            child: Text(
                              "No replies yet",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: replies.length,
                          itemBuilder: (context, index) {
                            final r = replies[replies.length - 1 - index];
                            DateTime replyDate;
                            if (r['time'] is Timestamp) {
                              replyDate = (r['time'] as Timestamp).toDate();
                            } else if (r['time'] is DateTime) {
                              replyDate = r['time'];
                            } else {
                              replyDate = DateTime.tryParse(r['time'].toString()) ??
                                  DateTime.now();
                            }

                            final replyTime = timeago.format(replyDate);

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3EC),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(1, 2),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 17,
                                          backgroundColor: Colors.deepOrange,
                                          child: Text(
                                            r['replier'] != null
                                                ? r['replier'][0].toUpperCase()
                                                : '?',
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            r['replier'] ?? 'Unknown',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          replyTime,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      r['text'] ?? '',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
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

                  // 🔸 Reply Input
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            
                            controller: replyControllers[reviewIndex],
                            decoration: InputDecoration(
                              focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
                              hintText: "Type your reply...",
                              hintStyle:
                                  GoogleFonts.poppins(color: Colors.grey),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.deepOrange,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: () async {
                              if (replyControllers[reviewIndex]!
                                      .text
                                      .trim()
                                      .isEmpty ||
                                  loggedInUser == null) return;

                              final replyText =
                                  replyControllers[reviewIndex]!.text.trim();
                              replyControllers[reviewIndex]!.clear();

                              final replyData = {
                                'replier': loggedInUser!['username'] ?? 'Unknown',
                                'text': replyText,
                                'time': DateTime.now(),
                              };

                              await FirebaseFirestore.instance
                                  .collection('reviews')
                                  .doc(review.id)
                                  .update({
                                'replies': FieldValue.arrayUnion([replyData])
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    
                  ),
                  SizedBox(height: 30,)
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

  /// ---------- Build UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => Bottomnavigationbars()),
            );
          },
        ),
        title: Text("Community",
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22)),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: showReviews
                          ? const Color.fromARGB(255, 243, 114, 75)
                          : Colors.grey[300],
                      foregroundColor:
                          showReviews ? Colors.white : Colors.black,
                    ),
                    onPressed: () {
                      if (!mounted) return;
                      setState(() => showReviews = true);
                    },
                    child: Text("Reviews",
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !showReviews
                          ? const Color.fromARGB(255, 247, 115, 75)
                          : Colors.grey[300],
                      foregroundColor:
                          !showReviews ? Colors.white : Colors.black,
                    ),
                    onPressed: () {
                      if (!mounted) return;
                      setState(() => showReviews = false);
                    },
                    child: Text("Photos",
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: IndexedStack(
                index: showReviews ? 0 : 1,
                children: [
                  _buildReviewSection(),
                  _buildPhotoSection(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: showReviews
          ? null
          : FloatingActionButton(
              backgroundColor: const Color.fromARGB(255, 248, 130, 94),
              onPressed: _pickImage,
              child: const Icon(Icons.add,color: Colors.white,size: 30,),
            ),
      bottomNavigationBar: showReviews ? _buildReviewInputBar() : null,
    );
  }

  /// ---------- Review Section ----------
  Widget _buildReviewSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final reviewDocs = snapshot.data!.docs;
        if (reviewDocs.isEmpty) {
          return Center(
              child: Text("No reviews yet.",
                  style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey)));
        }

        List<Review> reviews = reviewDocs
            .map((doc) =>
                Review.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList();

        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: reviews.length,
          itemBuilder: (context, index) {
            final review = reviews[index];
            return _buildSingleReviewItem(review, index);
          },
        );
      },
    );
  }

  Widget _buildSingleReviewItem(Review review, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 246, 225, 219),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.orangeAccent,
                  child: Text(
                    review.userName.isNotEmpty
                        ? review.userName[0].toUpperCase()
                        : "?",
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.userName,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                      Text(timeago.format(review.createdAt),
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(review.text,
                style: GoogleFonts.poppins(fontSize: 14, height: 1.4)),
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _toggleLike(review),
                  child: Icon(
                    review.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: review.isLiked ? Colors.red : Colors.grey[600],
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                Text("${review.likes} likes",
                    style:
                        GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700])),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () => _replyToReviewBottomSheet(review, index),
                  child: Row(
                    children: [
                      const Icon(Icons.reply, size: 20, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text("${review.replies.length} Reply",
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: Colors.grey[700])),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ---------- Input Bar ----------
  Widget _buildReviewInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 15, right: 15, bottom: 25),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: reviewController,
                decoration: InputDecoration(
                  focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
                  hintText: "Write a review...",
                  hintStyle: GoogleFonts.poppins(fontSize: 15),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color.fromARGB(255, 245, 206, 194)),
              child: IconButton(
                icon: const Icon(Icons.send,
                    color: Color.fromARGB(255, 246, 104, 61)),
                onPressed: _addReview,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------- Photo Section ----------
  Widget _buildPhotoSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('photos')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final photoDocs = snapshot.data!.docs;
        if (photoDocs.isEmpty) {
          return const Center(child: Text("No photos yet."));
        }
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
          itemCount: photoDocs.length,
          itemBuilder: (context, index) {
            final url = photoDocs[index]['url'];
            return Image.network(url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image),
              );
            });
          },
        );
      },
    );
  }
}
