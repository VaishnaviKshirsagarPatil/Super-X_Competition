import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cleaning_detail_screen.dart';
import 'cultural_detail_screen.dart';
import 'trek_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0EC),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color(0xFFF87443),
        centerTitle: true,
        title: Text(
          "Fort Events",
          style: GoogleFonts.poppins(
            fontSize: 22,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.white,
          indicatorColor: Colors.black,
          tabs: const [
            Tab(text: "Cultural"),
            Tab(text: "Cleaning"),
            Tab(text: "Treks"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          CulturalDetailsScreen(category: "Cultural"),
          CleaningDetailScreen(category: "Cleaning"),
          TrekDetailScreen(category: "Trek"),
        ],
      ),
    );
  }
}
