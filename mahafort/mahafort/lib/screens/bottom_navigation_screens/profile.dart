import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/Controllers/users_controller.dart';
import 'package:mahafort/auth/role_selection.dart';
import 'package:mahafort/auth/shared_preference_controller.dart';
import 'package:mahafort/screens/home/bottomnevigation.dart';
import 'package:mahafort/screens/other_services/about_us.dart';
import 'package:mahafort/screens/other_services/save_bookmark_screen.dart';

class Profile extends StatefulWidget {
  const Profile({super.key, required String userId});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();
  final UserController _userController = UserController();

  String userId = '';
  String username = "Guest User";
  String email = "guest@domain.com";
  String profileImageUrl = '';

  @override
  void initState() {
    super.initState();
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      userId = currentUser.uid;
      email = currentUser.email ?? "user@example.com";
      _loadUserData();
    }
  }

  Future<void> _loadUserData() async {
    if (userId.isEmpty) return;
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        username = data['username'] ?? "User";
        profileImageUrl = data['profileImage'] ?? '';
      });
    }
  }

Future<void> _pickImage() async {
  if (userId.isEmpty) return;

  final pickedFile =
      await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
  if (pickedFile == null) return;

  // Do NOT show the picked file; keep displaying first letter
  File fileToUpload = File(pickedFile.path);

  // Upload in background
  final storageRef =
      FirebaseStorage.instance.ref().child('profile_images/$userId.jpg');
  await storageRef.putFile(fileToUpload);
  final downloadUrl = await storageRef.getDownloadURL();

  // Update Firestore
  await _userController.updateProfileImage(uid: userId, imageUrl: downloadUrl);

  // Reload Firestore data to get the uploaded image
  await _loadUserData(); 
}




  Widget _buildOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color.fromARGB(255, 237, 234, 234), Colors.orange.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.shade100.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: const Color(0xffFF6B35), size: 25),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 18, color: Color.fromARGB(255, 123, 122, 122)),
          ],
        ),
      ),
    );
  }

  void showLanguageDialog(BuildContext context) {
    String? selectedLanguage = "English";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              "Select Language",
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          content: StatefulBuilder(
            builder: (context, setState) {
              return DropdownButton<String>(
                isExpanded: true,
                value: selectedLanguage,
                items: const [
                  DropdownMenuItem(value: "English", child: Text("English")),
                  DropdownMenuItem(value: "Marathi", child: Text("मराठी")),
                  DropdownMenuItem(value: "Hindi", child: Text("हिंदी")),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedLanguage = value;
                  });
                },
              );
            },
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text("Language set to $selectedLanguage")),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      "Save",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(25),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) {
              return Bottomnavigationbars();
            }));
          },
        ),
        title: Text("Profile",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, fontSize: 22)),
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          children: [
            // Profile Picture
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
              Container(
                width: 120, // diameter = 2 * radius
  height: 120,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    border: Border.all(
      color: Colors.orange, // border color
      width: 4,             // border thickness
    ),
  ),
                child: CircleAvatar(
                  radius: 55,
                  
                  backgroundColor: Colors.white,
                  backgroundImage: (profileImageUrl.isNotEmpty)
                      ? NetworkImage(profileImageUrl) // show uploaded image only
                      : null,
                  child: (profileImageUrl.isEmpty)
                      ? Text(
                          username.isNotEmpty ? username[0].toUpperCase() : "U",
                          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
              ),



                  if (userId.isNotEmpty)
                   Positioned(
  bottom: 4,
  right: 4,
  child: GestureDetector(
    onTap: _pickImage,
    child: Container(
      height: 35,
      width: 35,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.deepOrange, // visible background
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Icon(
        Icons.add,
        color: Colors.white,
        size: 22,
      ),
    ),
  ),
),

                ],
              ),
            ),

            const SizedBox(height: 15),

            // Name & Email
            Text(
              username,
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text(
              email,
              style: GoogleFonts.poppins(
                  fontSize: 15, color: Colors.grey[700]),
            ),

            const SizedBox(height: 15),

            // Options List
            Column(
              children: [
                _buildOption(
                  icon: Icons.info_outline,
                  title: "About Us",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const AboutUsPage()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _buildOption(
                  icon: Icons.bookmark,
                  title: "Saved Data",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) {
                        return const WishlistScreen();
                      }),
                    );
                  },
                ),
                const SizedBox(height: 10),
              _buildOption(
  icon: Icons.logout,
  title: "Logout",
  onTap: () async {
    final shouldLogout = await showDialog(
  context: context,
  builder: (context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      titlePadding: const EdgeInsets.only(top: 20, left: 24, right: 24),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      actionsPadding: const EdgeInsets.only(bottom: 15, right: 20, left: 20),
      
      title: Center(
        child: Text(
          "Logout",
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
      content: Text(
        "Are you sure you want to logout?",
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: Colors.grey[800],
        ),
      ),

      // ✅ Better aligned buttons with equal spacing
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.deepOrange.shade200, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            "Cancel",
            style: GoogleFonts.poppins(
              color: Colors.deepOrange,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 3,
          ),
          child: Text(
            "Logout",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  },
);


    if (shouldLogout == true) {
      // ✅ 1. Sign out from Firebase
      await _auth.signOut();

      // ✅ 2. Clear saved login data from Shared Preferences
      await SharedPrefController.clearUserData();

      // ✅ 3. Navigate to Role Selection screen (clear all routes)
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
          (route) => false,
        );
      }
    }
  },
),


              ],
            ),
          ],
        ),
      ),
    );
  }
}