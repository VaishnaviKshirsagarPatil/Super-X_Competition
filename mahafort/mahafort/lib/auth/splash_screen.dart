import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/GuideDashboard/guide_bottomnavigation.dart';
import 'package:mahafort/auth/role_selection.dart';
import 'package:mahafort/auth/shared_preference_controller.dart';

import 'package:mahafort/AdminDashboard/view/Admin.dart';
import 'package:mahafort/GuideDashboard/guide_form.dart';
import 'package:mahafort/screens/home/bottomnevigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleUpAnimation;
  late Animation<double> _pulseScaleAnimation;
  late Animation<double> _bgFadeAnimation;
  late Animation<double> _overlayOpacityAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<Offset> _contentSlideUpAnimation;

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.33, curve: Curves.easeIn),
      ),
    );

    _scaleUpAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.33, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.45, curve: Curves.decelerate),
      ),
    );

    _pulseScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.05), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.05, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.05), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.05, end: 1.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.33, 1.0, curve: Curves.easeInOut),
      ),
    );

    _bgFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    _overlayOpacityAnimation = Tween<double>(begin: 0.8, end: 0.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.7, curve: Curves.easeInOut),
      ),
    );

    _shimmerAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0, curve: Curves.linear),
      ),
    );

    _contentSlideUpAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _isInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });

    _controller.forward();

    // SharedPreference check after 2.5s
  // Delay navigation slightly after the reverse animation
Future.delayed(const Duration(milliseconds: 2700), () async {
  bool isLoggedIn = await SharedPrefController.isLoggedIn();
  String? role = await SharedPrefController.getRole();

  Widget nextScreen;

  if (isLoggedIn) {
    if (role == "admin") {
      nextScreen = const AdminDashboard();
    } else if (role == "guide") {
      nextScreen = const GuideBottomnavigation();
    } else {
      nextScreen = const Bottomnavigationbars();
    }
  } else {
    nextScreen = const RoleSelectionScreen();
  }

  if (mounted) {
    // Add a fade transition instead of instant navigation
    await _controller.reverse();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: nextScreen,
        ),
      ),
    );
  }
});
;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double combinedScale = (_controller.value <= 0.33)
            ? _scaleUpAnimation.value
            : _pulseScaleAnimation.value;

        return Scaffold(
          body: Stack(
            children: [
              Opacity(
                opacity: _bgFadeAnimation.value,
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/splash.jpg"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Container(
                color: Colors.black.withOpacity(_overlayOpacityAnimation.value),
              ),
              Center(
                child: SlideTransition(
                  position: _contentSlideUpAnimation,
                  child: Transform.scale(
                    scale: combinedScale,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _opacityAnimation,
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return LinearGradient(
                              colors: [
                                Colors.white,
                                Colors.yellowAccent,
                                Colors.white,
                              ],
                              stops: const [0.1, 0.5, 0.9],
                              begin:
                                  Alignment(-1 + _shimmerAnimation.value, 0.0),
                              end: Alignment(1 + _shimmerAnimation.value, 0.0),
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.srcATop,
                          child: Text(
                            "MahaFort",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 55,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: const [
                                Shadow(
                                  blurRadius: 10,
                                  color: Colors.black,
                                  offset: Offset(4, 4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
