import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/GuideDashboard/guide_bottomnavigation.dart';
import 'package:lottie/lottie.dart';

class GuideRegistrationScreen extends StatefulWidget {
  const GuideRegistrationScreen({super.key});

  @override
  State<GuideRegistrationScreen> createState() =>
      _GuideRegistrationScreenState();
}

class _GuideRegistrationScreenState extends State<GuideRegistrationScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _experienceController = TextEditingController();
  final _chargesController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;


  final List<String> _availableLanguages = [
    'English',
    'Marathi',
    'Hindi',
    'Gujarati',
    'Kannada',
    'Tamil',
  ];
  final List<String> _selectedLanguages = [];

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) setState(() => _selectedImage = File(pickedFile.path));
  }

  Future<void> _registerGuide() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    String? imageUrl;

    try {
      // Upload image
      if (_selectedImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('guide_photos')
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
        await ref.putFile(_selectedImage!);
        imageUrl = await ref.getDownloadURL();
      }

      // Create user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final userId = userCredential.user!.uid;

      // Save data to Firestore
      await _firestore.collection('Guides').doc(userId).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'languages': _selectedLanguages, // ✅ Store as list
        'phone': _phoneController.text.trim(),
        'experience': _experienceController.text.trim(),
        'charges': _chargesController.text.trim(),
        'imageUrl': imageUrl ?? '',
        'registeredForts': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GuideBottomnavigation()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle:
          GoogleFonts.poppins(color: Colors.grey[700], fontWeight: FontWeight.w500),
      filled: true,
      fillColor: Colors.white,
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepOrange.shade50,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: Colors.deepOrange,
        title: Text("Guide Registration",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.orange.shade100,
                        backgroundImage: _selectedImage != null
                            ? FileImage(_selectedImage!)
                            : null,
                        child: _selectedImage == null
                            ? const Icon(Icons.person,
                                size: 70, color: Colors.grey)
                            : null,
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                          color: Colors.deepOrange, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(7),
                      child:
                          const Icon(Icons.add_a_photo, color: Colors.white, size: 24),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: _inputDecoration("Guide Name"),
                      validator: (v) =>
                          v!.isEmpty ? "Please enter guide name" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration: _inputDecoration("Email"),
                      validator: (v) => v!.isEmpty ? "Enter email" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _inputDecoration("Password"),
                      validator: (v) => v!.isEmpty ? "Enter password" : null,
                    ),
                    const SizedBox(height: 12),

                    // ✅ Replaced TextFormField with Multi-select Dropdown
                    InputDecorator(
                      decoration: _inputDecoration("Languages"),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          hint: Text(
                            _selectedLanguages.isEmpty
                                ? "Select Languages"
                                : _selectedLanguages.join(", "),
                            style: GoogleFonts.poppins(
                                color: Colors.black87, fontSize: 15),
                          ),
                          isExpanded: true,
                          items: _availableLanguages.map((lang) {
                            return DropdownMenuItem<String>(
                              value: lang,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(lang, style: GoogleFonts.poppins(fontSize: 15)),
                                  if (_selectedLanguages.contains(lang))
                                    const Icon(Icons.check, color: Colors.deepOrange),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              if (value != null) {
                                if (_selectedLanguages.contains(value)) {
                                  _selectedLanguages.remove(value);
                                } else {
                                  _selectedLanguages.add(value);
                                }
                              }
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration("Phone Number"),
                      validator: (v) => v!.isEmpty ? "Enter phone number" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _experienceController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("Experience (years)"),
                      validator: (v) => v!.isEmpty ? "Enter experience" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _chargesController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("Charges (per day ₹)"),
                      validator: (v) => v!.isEmpty ? "Enter charges" : null,
                    ),
                    const SizedBox(height: 25),
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.deepOrange)
                        : AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15)),
                                elevation: 5,
                              ),
                              onPressed: _registerGuide,
                              child: Text("Register & Continue",
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16)),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
