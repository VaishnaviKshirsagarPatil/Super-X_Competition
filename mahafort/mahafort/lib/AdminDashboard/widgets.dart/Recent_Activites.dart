import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class RecentActivities extends StatefulWidget {
  const RecentActivities({super.key});

  @override
  State<RecentActivities> createState() => _RecentActivitiesState();
}

class _RecentActivitiesState extends State<RecentActivities> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.0.h,
      width: 50.0.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            spreadRadius: 0.1,
            blurRadius: 5,
          ),
        ],
      ),
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xffFF6B35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.history, color: Colors.white),
              ),
              const SizedBox(width: 15),
              Text(
                "Recently Added Activities",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Activities List
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildActivity(
                    icon: Icons.fort,
                    iconColor: const Color(0xffFF6B35),
                    activity: "New Fort Added",
                    detail: "Pratapgad Fort",
                    time: "5 min ago"),
                _buildActivity(
                    icon: Icons.edit,
                    iconColor: Colors.blue,
                    activity: "Fort Information Edited",
                    detail: "Janjira Fort",
                    time: "10 min ago"),
                _buildActivity(
                    icon: Icons.bug_report,
                    iconColor: Colors.red,
                    activity: "Incident Reported",
                    detail: "Heavy Rain Warning",
                    time: "15 min ago"),
                _buildActivity(
                    icon: Icons.traffic,
                    iconColor: Colors.green,
                    activity: "Traffic Alert Added",
                    detail: "Sinhgad Road",
                    time: "20 min ago"),
                _buildActivity(
                    icon: Icons.cloudy_snowing,
                    iconColor: Colors.orange,
                    activity: "Weather Alert Added",
                    detail: "Sindhudurg Fort",
                    time: "30 min ago"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Single Activity widget
  Widget _buildActivity({
    required IconData icon,
    required Color iconColor,
    required String activity,
    required String detail,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xfff5f5f5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity,
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text(detail,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: Colors.blueGrey)),
              ],
            ),
          ),
          Text(time,
              style:
                  GoogleFonts.poppins(fontSize: 11, color: Colors.blueGrey)),
        ],
      ),
    );
  }
}
