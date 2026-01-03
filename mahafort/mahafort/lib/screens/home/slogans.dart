import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RotatingSlogans extends StatefulWidget {
  const RotatingSlogans({super.key});

  @override
  State<RotatingSlogans> createState() => _RotatingSlogansState();
}

class _RotatingSlogansState extends State<RotatingSlogans>
    with SingleTickerProviderStateMixin {
  final List<String> slogans = [
    "स्वच्छ किल्ला, स्वच्छ विचार, समृद्ध वारसा",
    "चला गडकिल्ल्यांना भेट देऊया, इतिहासाचे साक्षीदार होऊया",
    "किल्ल्यांची भूमी, स्वराज्याची गाथा",
    "गडकिल्ले महाराष्ट्राची शान, जपा या परंपरा अन इतिहास महान",
  ];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _startRotation();
  }

  void _startRotation() async {
    while (mounted) {
      await _controller.forward();
      await Future.delayed(const Duration(seconds: 2));
      await _controller.reverse();

      if (!mounted) break;
      setState(() {
        _currentIndex = (_currentIndex + 1) % slogans.length;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dynamically calculate height based on text size
    final textStyle = GoogleFonts.poppins(
      fontSize: 17,
      fontWeight: FontWeight.w600,
    );
    final textPainter = TextPainter(
      text: TextSpan(text: slogans[_currentIndex], style: textStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: MediaQuery.of(context).size.width * 0.9);
    final calculatedHeight = textPainter.height + 20; // add padding

    return SizedBox(
      height: calculatedHeight,
      child: Center(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Text(
              slogans[_currentIndex],
              textAlign: TextAlign.center,
              style: textStyle.copyWith(color: Colors.black87),
            ),
          ),
        ),
      ),
    );
  }
}
