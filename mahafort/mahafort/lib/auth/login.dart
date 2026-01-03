import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mahafort/AdminDashboard/view/Admin.dart';
import 'package:mahafort/GuideDashboard/guide_bottomnavigation.dart';
import 'package:mahafort/GuideDashboard/guide_form.dart';
import 'package:mahafort/auth/shared_preference_controller.dart';
import 'package:mahafort/auth/signup.dart';
import 'package:mahafort/screens/home/bottomnevigation.dart';
import 'package:mahafort/AdminDashboard/widgets.dart/custom_snackbar.dart.dart';

class Login extends StatefulWidget {
  final String role; // admin, user, guide
  const Login({super.key, required this.role});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with SingleTickerProviderStateMixin {
  bool _isPasswordVisible = true;
  bool _isPressed = false;
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  Future<bool> checkFirestoreForRole(String role, String email) async {
    final collection = role == "user" ? "users" : "Guides";
    final query = await _firestore
        .collection(collection)
        .where('email', isEqualTo: email)
        .get();
    return query.docs.isNotEmpty;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      CustomSnackbar().showCustomeSnackbar(
        context,
        "Enter valid data",
        bgColor: Colors.red,
      );
      return;
    }

    // ✅ Admin Login
    if (email == "admin@gmail.com" && password == "123456") {
      await SharedPrefController.saveUserData(email: email, role: "admin");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );
      return;
    }

    try {
      // ✅ Check Firestore for role
      bool exists = await checkFirestoreForRole(widget.role, email);
      if (!exists) {
        CustomSnackbar().showCustomeSnackbar(
          context,
          "No account found for this role with this email",
          bgColor: Colors.red,
        );
        return;
      }

      //Firebase sign-in
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save login info
      await SharedPrefController.saveUserData(email: email, role: widget.role);

      // Navigate based on role
      if (widget.role == "user") {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Bottomnavigationbars()),
        );
      } else if (widget.role == "guide") {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const GuideBottomnavigation()),
        );
      }

      CustomSnackbar().showCustomeSnackbar(
        context,
        "Login successful",
        bgColor: Colors.green,
      );
    } on FirebaseAuthException catch (e) {
      CustomSnackbar().showCustomeSnackbar(
        context,
        e.message ?? "Login failed",
        bgColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/login.jpg"), 
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.5)),

       // login form
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                       SizedBox(height: 100,),

                        Text(
                          "Login",
                          style: GoogleFonts.poppins(
                            fontSize: 40,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Hello, welcome back 👋",
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Email field
                        _buildInputField(
                          controller: emailController,
                          hint: "Email",
                          icon: Icons.email_outlined,
                          obscure: false,
                        ),
                        const SizedBox(height: 20),

                        // Password field
                        _buildInputField(
                          controller: passwordController,
                          hint: "Password",
                          icon: Icons.lock_outline,
                          obscure: _isPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.black,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Animated login button
                        GestureDetector(
                          onTapDown: (_) => setState(() => _isPressed = true),
                          onTapUp: (_) {
                            setState(() => _isPressed = false);
                            _login();
                          },
                          onTapCancel: () => setState(() => _isPressed = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: double.infinity,
                            transform: Matrix4.translationValues(
                                0, _isPressed ? 4 : 0, 0),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: _isPressed
                                  ? []
                                  : [
                                      const BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 6),
                                      )
                                    ],
                            ),
                            child: Center(
                              child: Text(
                                "Login",
                                style: GoogleFonts.poppins(
                                  fontSize: 19,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Signup link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account?",
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                            TextButton(
                              onPressed: () {
                                if (widget.role == "user") {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const Signup(role: "user"),
                                    ),
                                  );
                                } else if (widget.role == "guide") {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const GuideRegistrationScreen(),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                "Sign Up",
                                style: GoogleFonts.poppins(
                                  color: Colors.deepOrangeAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.deepOrange),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black54),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }
}
