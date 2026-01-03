import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';
import 'package:mahafort/screens/details/details.dart';
import 'package:mahafort/screens/home/fort_recommendation_services.dart';

class TodayRecommendationCard extends StatelessWidget {
  final FortRecommendation? recommendation;

  const TodayRecommendationCard({
    super.key,
    this.recommendation,
  });

  Future<void> _openFortDetails(BuildContext context, String fortName) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('forts')
          .where('name', isEqualTo: fortName)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        final fort =
            FortModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FortDetailsScreen(fort: fort)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No details found for $fortName")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading details: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fortName = recommendation?.name ?? "Rajgad Fort";
    final reason =
        recommendation?.reason ?? "Perfect weather for a morning trek 🌤";
    final bestTime = recommendation?.bestTime ?? "4:30 PM";
    final location = recommendation?.location ?? "Pune";

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: GestureDetector(
        onTap: () => _openFortDetails(context, fortName),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xffFFF5EE), Color(0xffFAE0D0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xffFF6B35), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Text(
                      "Today's\nRecommendation",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xff212121),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xffFFEEE6),
                        border: Border.all(color: const Color(0xffFF6B35)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time_filled,
                              color: Color(0xffFF6B35),
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Best: $bestTime",
                              style: GoogleFonts.poppins(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Fort Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ✅ Replaced star + circle with a simple cloud icon
                    const Icon(
                      Icons.cloud_outlined,
                      color: Color(0xffFF6B35),
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fortName,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xff212121),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reason,
                            style: GoogleFonts.poppins(
                              color: const Color(0xff555555),
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
