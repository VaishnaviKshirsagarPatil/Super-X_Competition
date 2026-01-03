import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Guide extends StatefulWidget {
  final String fortId;
  final String fortName; // ✅ Added
  const Guide({super.key, required this.fortId, required this.fortName});


  @override
  State createState() => _GuideState();
}

class _GuideState extends State<Guide> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 🔸 Bottom Sheet Message
  void _showBottomSheetMessage(String title, String message, {bool success = true}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: success ? Colors.green[50] : Colors.red[50],
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: success ? Colors.green : Colors.red,
                size: 32,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: success ? Colors.green[800] : Colors.red[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 📅 Booking Form
  void _showBookingForm(Map<String, dynamic> guideData, String guideId) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    DateTime? selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Text(
                      "Book Guide",
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Full Name
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
                        hintText: "Full Name",
                        prefixIcon: const Icon(Icons.person, color: Colors.deepOrange),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Phone Number
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
                        hintText: "Mobile Number",
                        prefixIcon: const Icon(Icons.phone, color: Colors.deepOrange),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Date Picker
                  GestureDetector(
  onTap: () async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.deepOrange, // 🟠 header background & selected date
              onPrimary: Colors.white, // text color on selected date
              onSurface: Colors.black, // default text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepOrange, // 🟠 for "OK"/"CANCEL" buttons
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() => selectedDate = pickedDate);
    }
  },
  child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey.shade400),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.calendar_today, color: Colors.deepOrange),
        const SizedBox(width: 10),
        Text(
          selectedDate == null
              ? "Select Booking Date"
              : "Booking Date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
          style: GoogleFonts.poppins(fontSize: 14.5),
        ),
      ],
    ),
  ),
),
                    const SizedBox(height: 20),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.deepOrange),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.poppins(
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            if (nameController.text.isEmpty ||
                                phoneController.text.isEmpty ||
                                selectedDate == null) {
                              _showBottomSheetMessage(
                                "Missing Information",
                                "Please fill all fields before submitting.",
                                success: false,
                              );
                              return;
                            }

                            try {
                              // 🔹 Fetch Fort Name
                              final fortDoc = await FirebaseFirestore.instance
                                  .collection('Forts')
                                  .doc(widget.fortId)
                                  .get();

                           // ✅ Use directly passed fort name
final fortName = widget.fortName;
log("Fort Name: $fortName");


                              // 🔹 Add Booking with Fort Name
                              final bookingRef = await FirebaseFirestore.instance
                                  .collection('GuideBookings')
                                  .add({
                                'guideId': guideId,
                                'guideName': guideData['name'] ?? "Unnamed Guide",
                                'fortId': widget.fortId,
                                'fortName': fortName, // ✅ Saved fort name
                                'userId': user?.uid,
                                'userName': nameController.text,
                                'userPhone': phoneController.text,
                                'bookingDate': selectedDate,
                                'status': 'pending',
                                'timestamp': FieldValue.serverTimestamp(),
                              });

                              // 🔹 Notify User
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user?.uid)
                                  .collection('notifications')
                                  .add({
                                'title': "Guide Booking Requested",
                                'message':
                                    "You booked ${guideData['name']} at $fortName on ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}.",
                                'bookingId': bookingRef.id,
                                'fortName': fortName, // ✅ Added in notification
                                'timestamp': FieldValue.serverTimestamp(),
                                'status': 'pending',
                              });

                              Navigator.pop(context);
                              _showBottomSheetMessage(
                                "Booking Successful",
                                "Guide ${guideData['name']} booked for $fortName!",
                                success: true,
                              );
                            } catch (e) {
                              _showBottomSheetMessage(
                                "Booking Failed",
                                "Something went wrong: $e",
                                success: false,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xfff96d00),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 50, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            "Submit",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// 🔸 UI for Guides List
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 240, 236),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color(0xFFF87443),
        title: const Text("Guides for this Fort",
            style: TextStyle(color: Colors.black,fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 3,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Guides')
            .where('registeredForts', arrayContains: widget.fortId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange),
            );
          }

          final guides = snapshot.data!.docs;

          if (guides.isEmpty) {
            return const Center(child: Text("No guides registered for this fort."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: guides.length,
            itemBuilder: (context, index) {
              final guide = guides[index].data() as Map<String, dynamic>;
              final guideId = guides[index].id;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF3E9), Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundImage: (guide['imageUrl'] != null &&
                            guide['imageUrl'] != '')
                        ? NetworkImage(guide['imageUrl'])
                        : null,
                    backgroundColor: Colors.orange.shade100,
                    child: (guide['imageUrl'] == null ||
                            guide['imageUrl'] == '')
                        ? const Icon(Icons.person, color: Color(0xfff96d00))
                        : null,
                  ),
                  title: Text(
                    guide['name'] ?? "Unknown Guide",
                    style: GoogleFonts.poppins(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    "Languages: ${guide['languages'] ?? 'N/A'}\nCharges: ₹${guide['charges'] ?? 'N/A'} / day",
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => _showBookingForm(guide, guideId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xfff96d00),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Book",style: TextStyle(color: Colors.black),),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
