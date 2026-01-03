import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/Controllers/fortadd_controller.dart';
import 'package:mahafort/AdminDashboard/Controllers/incident_controller.dart';
import 'package:mahafort/AdminDashboard/Controllers/users_controller.dart';
import 'package:mahafort/AdminDashboard/Controllers/event_controller.dart';

import 'package:mahafort/AdminDashboard/widgets.dart/linechart.dart';
import 'package:mahafort/AdminDashboard/widgets.dart/piechart.dart';
import 'package:sizer/sizer.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int fortCount = 0;
  int monthlyFortCount = 0;
  int totalUsers = 0;
  int eventCount = 0;
  int incidentCount = 0; 
  int pendingIncidentCount = 0; 

  final FortController fortController = FortController();
  final UserController userController = UserController();
  final EventController eventController = EventController();
  final IncidentDatabase incidentController = IncidentDatabase.instance;

  @override
  void initState() {
    super.initState();

    // Fort count (real-time)
    fortController.getFortCountStream().listen((count) {
      setState(() => fortCount = count);
    });

    // Event count (real-time)
    eventController.getEventCountStream().listen((count) {
      setState(() => eventCount = count);
    });

    // Incident count (real-time)
    incidentController.getIncidentsStream().listen((incidents) {
      setState(() {
        incidentCount = incidents.length;
        pendingIncidentCount = incidents
            .where((incident) => incident.status.toLowerCase() == 'pending')
            .length;
      });
    });

    loadMonthlyFortCount();
    loadTotalUsers();
  }

  Future<void> loadMonthlyFortCount() async {
    final count = await fortController.getMonthlyFortCount();
    setState(() {
      monthlyFortCount = count;
    });
  }

  Future<void> loadTotalUsers() async {
    final count = await userController.getTotalUserCount();
    setState(() {
      totalUsers = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Header
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back, Admin",
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Here's what's happening today",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                   
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ✅ Info Cards Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  buildInfoCard(
                    icon: Icons.fort,
                    bgColor: const Color(0xffffb8a6),
                    label: "Total Forts",
                    value: fortCount.toString(),
                    subLabel: "+$monthlyFortCount this month",
                    gradient: const [Colors.white, Color(0xfffbdfdb)],
                  ),
                  buildInfoCard(
                    icon: Icons.event_available,
                    bgColor: const Color(0xffbbcce7),
                    label: "Total Events",
                    value: eventCount.toString(),
                    subLabel: "Last 7 days active",
                    gradient: const [Colors.white, Color(0xffdee6f2)],
                  ),
                  buildInfoCard(
                    icon: Icons.bug_report,
                    bgColor: const Color(0xffaae6d1),
                    label: "Total Incidents",
                    value: incidentCount.toString(),
                    subLabel: "$pendingIncidentCount pending",
                    gradient: const [Colors.white, Color(0xffe0f5ee)],
                  ),
                  buildInfoCard(
                    icon: Icons.people_outline,
                    bgColor: const Color(0xfffef4be),
                    label: "Total Users",
                    value: totalUsers.toString(),
                    subLabel: "Last 7 days active",
                    gradient: const [Colors.white, Color(0xfff9f7e0)],
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // ✅ Charts Section
              Row(
                children: [
                  SizedBox(
                    height: 74.0.h,
                    width: 50.0.w,
                    child: UserLineChart(),
                  ),
                  const SizedBox(width: 40),
                  SizedBox(
                    height: 74.0.h,
                    width: 30.0.w,
                    child: AlertPieChart(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Reusable Info Card Widget
  Widget buildInfoCard({
    required IconData icon,
    required Color bgColor,
    required String label,
    required String value,
    required String subLabel,
    required List<Color> gradient,
  }) {
    return Container(
      height: 22.0.h,
      width: 15.0.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(spreadRadius: 0.1, blurRadius: 5)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 30, color: Colors.white),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    subLabel,
                    style: GoogleFonts.poppins(
                      color: Colors.green,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.blueGrey,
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