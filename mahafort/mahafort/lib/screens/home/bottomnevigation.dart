import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/screens/bottom_navigation_screens/community.dart';
import 'package:mahafort/screens/bottom_navigation_screens/explore.dart';
import 'package:mahafort/screens/bottom_navigation_screens/home.dart';
import 'package:mahafort/screens/bottom_navigation_screens/profile.dart';

class Bottomnavigationbars extends StatefulWidget {
  const Bottomnavigationbars({super.key});

  @override
  State<Bottomnavigationbars> createState() => _BottomnavigationbarsState();
}

class _BottomnavigationbarsState extends State<Bottomnavigationbars> {
  int iCurrentIndex = 0;

  final List<Widget> pages = [
     Homescreen(),
     ExploreScreen(),
     ReviewPhotoScreen(),
     Profile(userId: '',),
  ];

  // Define your selected color (e.g., White) and unselected color (e.g., Black)
  // based on the background colors you chose in the CurvedNavigationBar.
  static const Color selectedItemColor = Colors.white;
  static const Color unselectedItemColor = Colors.black;

  @override
  Widget build(BuildContext context) {
    return Scaffold(   
      body: pages[iCurrentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        index: iCurrentIndex,
    
        // The bar itself is orange
       color:Color.fromARGB(255, 248, 116, 67),
        // The selected button is also orange, so the icon inside needs to be white/contrasting
        buttonBackgroundColor:Color.fromARGB(255, 248, 116, 67),
        // The color visible through the curve (should match your Scaffold background)
        backgroundColor: Colors.transparent,
        animationCurve: Curves.ease,
        animationDuration: const Duration(milliseconds: 200),
        height: 60.0,
    
        onTap: (index) {
          setState(() {
            iCurrentIndex = index;
          });
        },
    
        items: [
          // Index 0: Home
          CurvedNavigationBarItem(
            child: Icon(
              size: 27,
              Icons.home_outlined,
              color: iCurrentIndex == 0 ? selectedItemColor : unselectedItemColor,
            ),
            label: 'Home',
            labelStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: iCurrentIndex == 0 ? selectedItemColor : unselectedItemColor,
            ),
          ),
          // Index 1: Explore
          CurvedNavigationBarItem(
            child: Icon(
              size: 27,
              Icons.explore_outlined,
              color: iCurrentIndex == 1 ? selectedItemColor : unselectedItemColor,
            ),
            label: 'Explore',
            labelStyle: GoogleFonts.poppins(
               fontSize: 13,
              color: iCurrentIndex == 1 ? selectedItemColor : unselectedItemColor,
            ),
          ),
          // Index 2: Community
          CurvedNavigationBarItem(
            child: Icon(
              size: 27,
              Icons.group_outlined,
              color: iCurrentIndex == 2 ? selectedItemColor : unselectedItemColor,
            ),
            label: 'Community',
            labelStyle: GoogleFonts.poppins(
               fontSize: 13,
              color: iCurrentIndex == 2 ? selectedItemColor : unselectedItemColor,
            ),
          ),
          // Index 3: Profile
          CurvedNavigationBarItem(
            child: Icon(
              size: 27,
              Icons.person_outline,
              color: iCurrentIndex == 3 ? selectedItemColor : unselectedItemColor,
            ),
            label: 'Profile',
            labelStyle: GoogleFonts.poppins(
               fontSize: 13,
              color: iCurrentIndex == 3 ? selectedItemColor : unselectedItemColor,
            ),
          ),
        ],
      ),
    );
  }
}