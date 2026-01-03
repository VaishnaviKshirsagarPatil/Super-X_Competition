import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';
import 'package:mahafort/screens/other_services/Tour_guid.dart';
import 'package:mahafort/screens/other_services/amenity.dart';
import 'package:mahafort/screens/other_services/ticket_booking.dart';

class FortDetailsScreen extends StatelessWidget {
  final FortModel fort;

  const FortDetailsScreen({super.key, required this.fort});

  static const Color primaryTextColor = Color.fromARGB(255, 30, 30, 30);

  Widget _buildActionButton(
      BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: const Color.fromARGB(255, 244, 149, 112),
        borderRadius: BorderRadius.circular(12),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: primaryTextColor.withOpacity(0.1),
          child: Container(
            height: 55,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: primaryTextColor, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      color: primaryTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              "$label:",
              style: GoogleFonts.poppins(
                  color: primaryTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                  color: primaryTextColor.withOpacity(0.8), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasPaidEntry(String entry) {
    final entryLower = entry.toLowerCase().trim();
    return !(entryLower == 'free' ||
        entryLower == '0' ||
        entryLower == 'none' ||
        entryLower.isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = fort.images.isNotEmpty
        ? fort.images
        : ["https://via.placeholder.com/150"];

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color.fromARGB(255, 248, 116, 67),
            pinned: true,
            expandedHeight: MediaQuery.of(context).size.height * 0.42,
            iconTheme: const IconThemeData(color: primaryTextColor),
            leading: Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 15.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: primaryTextColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 12.0),
              title: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  fort.name,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              background: Stack(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      height: double.infinity,
                      viewportFraction: 1.0,
                      autoPlay: true,
                      enlargeCenterPage: false,
                    ),
                    items: images
                        .map(
                          (item) => Container(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: NetworkImage(item),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.1),
                            Colors.black.withOpacity(0.4),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(25, 30, 25, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Details",
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: primaryTextColor)),
                  const SizedBox(height: 15),
                  _buildContactDetail("Location", fort.city),
                  _buildContactDetail("Base Village", fort.baseVillage),
                  _buildContactDetail("Best Season", fort.bestSeason),
                  _buildContactDetail("Entry Fee", fort.entry),
                  const SizedBox(height: 25),
                  Text("About",
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor)),
                  const SizedBox(height: 15),
                  Text(fort.description,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: primaryTextColor.withOpacity(0.9),
                          height: 1.6)),
                  const SizedBox(height: 25),
                  Text("Tourist Attraction",
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryTextColor)),
                  const SizedBox(height: 15),
                  Text(fort.touristAttraction,
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          color: primaryTextColor.withOpacity(0.9),
                          height: 1.6)),

                  const SizedBox(height: 25),

                  // ✅ Show ticket booking button only if entry fee is paid
                  if (_hasPaidEntry(fort.entry))
                    Row(
                      children: [
                        _buildActionButton(
                            context, "Ticket Booking", Icons.receipt_long, () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) => FortTicketBooking()));
                        }),
                      ],
                    ),

                  if (_hasPaidEntry(fort.entry)) const SizedBox(height: 15),

                  // Guide Booking button
                  Row(
                    children: [
                      _buildActionButton(
                        context,
                        "Guide Booking",
                        Icons.person,
                        () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => Guide(
                                fortId: fort.id,
                                fortName: fort.name, // ✅ Pass fort name directly
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Amenities button
                  Row(
                    children: [
                      _buildActionButton(context, "Amenities at Fort",
                          Icons.room_service, () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => AmenitiesScreen()));
                      }),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}