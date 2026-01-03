import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mahafort/AdminDashboard/Controllers/fortadd_controller.dart';
import 'package:mahafort/AdminDashboard/model/addfort_model.dart';
import 'package:mahafort/GuideDashboard/guide_notification.dart';
import 'package:mahafort/GuideDashboard/guide_profile.dart';

// ------------------- GUIDE DASHBOARD -------------------
class FortGuideDashboard extends StatefulWidget {
  const FortGuideDashboard({super.key});

  @override
  State<FortGuideDashboard> createState() => _FortGuideDashboardState();
}

class _FortGuideDashboardState extends State<FortGuideDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FortController _fortController = FortController();

  Map<String, dynamic>? guideData;
  bool isLoading = true;
  List<FortModel> registeredForts = [];

  int _selectedIndex = 0; // For bottom navigation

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
        guideData = null;
        isLoading = false;
      });
    }
  }

  

  Future<void> registerGuideToFort(FortModel fort) async {
    final userId = _auth.currentUser!.uid;
    await _firestore.collection('Guides').doc(userId).set({
      'registeredForts': FieldValue.arrayUnion([fort.id])
    }, SetOptions(merge: true));

    setState(() {
      if (!registeredForts.any((f) => f.id == fort.id)) registeredForts.add(fort);
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Registered to Fort: ${fort.name}")));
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
         automaticallyImplyLeading: false,
        title: const Text(
          "Guide Dashboard",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
         backgroundColor: const Color.fromARGB(255, 242, 120, 83),
      
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder<List<FortModel>>(
              stream: _fortController.getFortsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator(color: Colors.deepOrange);
                }

                final forts = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Register to Fort:",
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    DropdownButton<FortModel>(
                      isExpanded: true,
                      hint: const Text("Select Fort"),
                      value: null,
                      items: forts.map((fort) {
                        if (!registeredForts.any((f) => f.id == fort.id)) {
                          return DropdownMenuItem(
                            value: fort,
                            child: Text(fort.name),
                          );
                        }
                        return null;
                      }).whereType<DropdownMenuItem<FortModel>>().toList(),
                      onChanged: (fort) {
                        if (fort != null) registerGuideToFort(fort);
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            const Text("Registered Forts:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            registeredForts.isEmpty
                ? const Text("No forts registered yet.")
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: registeredForts.length,
                    itemBuilder: (context, index) {
                      final fort = registeredForts[index];
                      return Card(
                        color: Colors.orange.shade50,
                        child: ListTile(
                          title: Text(fort.name),
                          subtitle: Text("City: ${fort.city}"),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),

     
    );
  }
}
