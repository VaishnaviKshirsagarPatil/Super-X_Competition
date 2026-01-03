import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/AdminDashboard/Controllers/fortadd_controller.dart';
import 'package:mahafort/GuideDashboard/guide_bottomnavigation.dart';
import 'package:mahafort/auth/role_selection.dart';
import '../../AdminDashboard/model/addfort_model.dart';

class GuideProfileScreen extends StatefulWidget {
  const GuideProfileScreen({super.key});

  @override
  State<GuideProfileScreen> createState() => _GuideProfileScreenState();
}

class _GuideProfileScreenState extends State<GuideProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FortController _fortController = FortController();

  Map<String, dynamic>? guideData;
  List<FortModel> registeredForts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGuideData();
  }

  Future<void> fetchGuideData() async {
    final userId = _auth.currentUser?.uid;
    final doc = await _firestore.collection('Guides').doc(userId).get();

    if (doc.exists) {
      setState(() {
        guideData = doc.data();
        isLoading = false;
      });

      List<dynamic> regFortIds = guideData!['registeredForts'] ?? [];
      if (regFortIds.isNotEmpty) {
        _fortController.getFortsStream().first.then((forts) {
          setState(() {
            registeredForts =
                forts.where((f) => regFortIds.contains(f.id)).toList();
          });
        });
      }
    } else {
      setState(() {
        isLoading = false;
        guideData = null;
      });
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (route) => false,
    );
  }

  void editProfile() async {
    final nameController = TextEditingController(text: guideData?['name'] ?? '');
    final phoneController =
        TextEditingController(text: guideData?['phone'] ?? '');
    final languageController =
        TextEditingController(text: guideData?['languages'] ?? '');
    final chargesController =
        TextEditingController(text: guideData?['charges']?.toString() ?? '');
    final experienceController =
        TextEditingController(text: guideData?['experience']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Profile"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
              TextField(controller: languageController, decoration: const InputDecoration(labelText: "Languages")),
              TextField(controller: chargesController, decoration: const InputDecoration(labelText: "Charges (₹)")),
              TextField(controller: experienceController, decoration: const InputDecoration(labelText: "Experience (years)")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
            onPressed: () async {
              final userId = _auth.currentUser!.uid;
              await _firestore.collection('Guides').doc(userId).update({
                'name': nameController.text,
                'phone': phoneController.text,
                'languages': languageController.text,
                'charges': chargesController.text,
                'experience': experienceController.text,
              });
              Navigator.pop(context);
              fetchGuideData();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
      );
    }

    return Scaffold(
      appBar: AppBar(
         shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context){
              return GuideBottomnavigation();
            }));
          },
          child: Icon(Icons.arrow_back)),
        title: const Text("Guide Profile"),
         backgroundColor: const Color.fromARGB(255, 242, 120, 83),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit,color: Colors.white,),
            onPressed: editProfile,
          ),
          IconButton(
            icon: const Icon(Icons.logout,color: Colors.white,),
            onPressed: logout,
          ),
        ],
      ),
      body: guideData == null
          ? const Center(child: Text("No profile data available."))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: (guideData!['imageUrl'] != null &&
                              guideData!['imageUrl'] != '')
                          ? NetworkImage(guideData!['imageUrl'])
                          : null,
                      child: (guideData!['imageUrl'] == null ||
                              guideData!['imageUrl'] == '')
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(guideData!['name'] ?? 'N/A',
                      style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(guideData!['email'] ?? 'N/A',
                      style: GoogleFonts.poppins(color: Colors.grey)),

                  const SizedBox(height: 20),
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("📞 Phone: ${guideData!['phone'] ?? 'N/A'}",
                              style: GoogleFonts.poppins(fontSize: 16)),
                          Text("🌐 Languages: ${guideData!['languages'] ?? 'N/A'}",
                              style: GoogleFonts.poppins(fontSize: 16)),
                          Text("💼 Experience: ${guideData!['experience'] ?? 'N/A'} years",
                              style: GoogleFonts.poppins(fontSize: 16)),
                          Text("💰 Charges: ₹${guideData!['charges'] ?? 'N/A'} / day",
                              style: GoogleFonts.poppins(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Registered Forts:",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  registeredForts.isEmpty
                      ? const Text("No forts registered yet.")
                      : Column(
                          children: registeredForts
                              .map(
                                (f) => Card(
                                  color: Colors.orange.shade50,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: ListTile(
                                    title: Text(f.name),
                                    subtitle: Text("📍 ${f.city}"),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ],
              ),
            ),
    );
  }
}
