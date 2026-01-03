import 'package:flutter/material.dart';
import 'package:mahafort/AdminDashboard/view/Events.dart';
import 'package:mahafort/AdminDashboard/view/Aminities.dart';
import 'package:mahafort/AdminDashboard/view/Disaster.dart';
import 'package:mahafort/AdminDashboard/view/Fort.dart';
import 'package:mahafort/AdminDashboard/view/Incident_Report.dart';
import 'package:mahafort/AdminDashboard/view/Users.dart';
import 'package:mahafort/AdminDashboard/view/community.dart';
import 'package:mahafort/AdminDashboard/view/dashboard.dart';
import 'package:mahafort/AdminDashboard/widgets.dart/sidebar.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;
  // List  of  pages
  final List<Widget> pages = [
  
    const Dashboard(),
    const FortScreen(),
    Users(),
    const Events(),
    Community(),
    const Incidentreporting(),
  
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Sidebar(
            selectedIndex: selectedIndex,
            onItemSelected: (index) {
              setState(() {
                selectedIndex = index; 
              });
            },
          ),
          Expanded(
            child: pages[selectedIndex], 
          ),
        ],
      ),
    );
  }
}
