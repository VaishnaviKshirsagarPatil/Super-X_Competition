import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';
import 'package:mahafort/screens/details/details.dart';

class Popularfort extends StatefulWidget {
  const Popularfort({super.key});

  @override
  State<Popularfort> createState() => _PopularfortState();
}

class _PopularfortState extends State<Popularfort> {
  int _currentIndex = 0;
  List<FortModel> forts = [];
  bool isLoading = true;

  final List<String> selectedForts = [
    "Sinhagad Fort",
    "Rajgad Fort",
    "Pratapgad Fort",
    "Lohagad Fort",
    "Torna Fort",
  ];

  @override
  void initState() {
    super.initState();
    _loadForts();
  }

  Future<void> _loadForts() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('forts')
          .where('name', whereIn: selectedForts)
          .get();

      final fetched = query.docs
          .map((doc) =>
              FortModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();

      setState(() {
        forts = fetched.take(5).toList(); // only 5 forts max
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching forts: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (forts.isEmpty) {
      return Center(
        child: Text(
          "No forts found",
          style:
              GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );
    }

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: forts.length,
          itemBuilder: (context, index, realIndex) {
            final fort = forts[index];
            final imageUrl = fort.images.isNotEmpty
                ? fort.images[0]
                : 'assets/placeholder.jpg';

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FortDetailsScreen(fort: fort),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 40),
                      ),
                    ),
                    Container(
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            fort.name,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  color: Color(0xffFF6B35), size: 14),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  fort.city,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: 180,
            enlargeCenterPage: true,
            viewportFraction: 0.72,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.easeInOut,
            enableInfiniteScroll: true,
            scrollPhysics: const BouncingScrollPhysics(),
            onPageChanged: (index, reason) {
              setState(() => _currentIndex = index);
            },
          ),
        ),

        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: forts.asMap().entries.map((entry) {
            return Container(
              width: _currentIndex == entry.key ? 10 : 6,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentIndex == entry.key
                    ? const Color(0xffFF6B35)
                    : Colors.grey.shade400,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
