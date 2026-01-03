import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/Controllers/event_controller.dart';
import 'package:mahafort/AdminDashboard/model/event_model.dart';
import 'package:mahafort/screens/services/join_form.dart';


class CleaningDetailScreen extends StatelessWidget {
  final String category; // e.g., "Cleaning"
  final EventController _controller = EventController();

  CleaningDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0EC),
     
      body: StreamBuilder<List<EventModel>>(
        stream: _controller.getEventsByCategory(category),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading events"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final events = snapshot.data!;
          if (events.isEmpty) {
            return const Center(
              child: Text(
                "No events available right now.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      clipBehavior: Clip.hardEdge,
      shadowColor: Colors.orangeAccent.withOpacity(0.5),
      child: Stack(
        children: [
          Ink.image(
            image: NetworkImage(event.image),
            height: 220,
            fit: BoxFit.cover,
          ),
          Container(
            height: 220,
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
          ),
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${event.date} • ${event.location}",
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                     Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => JoinEventForm(event: event),
                                ),
                              );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: Text(
                    "Join",
                    style: GoogleFonts.poppins(
                        color: Colors.black, fontWeight: FontWeight.w600),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );

            },
          );
        },
      ),
    );
  }
}




class FullDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> cleaningEvent;
  const FullDetailsScreen({super.key, required this.cleaningEvent});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0EC),
      appBar: AppBar(
        title: Text(cleaningEvent["title"]),
        backgroundColor: Colors.green.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(cleaningEvent["image"], fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            Text(
              cleaningEvent["title"],
              style: GoogleFonts.poppins(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "${cleaningEvent["date"]} • ${cleaningEvent["organizer"]}",
              style: GoogleFonts.poppins(color: Colors.grey[700]),
            ),
            const SizedBox(height: 20),
            Text(
              "Join us to keep our forts clean and beautiful. Participate in the cleaning drive and make a difference!",
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.cleaning_services),
                    label: const Text("Join Drive"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share, color: Colors.green),
                  iconSize: 30,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

