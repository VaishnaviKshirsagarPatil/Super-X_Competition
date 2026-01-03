import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahafort/screens/main_features_screens/360_view.dart';
import 'package:mahafort/screens/main_features_screens/ai_chat.dart';
import 'package:mahafort/screens/main_features_screens/ai_dayplanner.dart';
import 'package:mahafort/screens/main_features_screens/fort_lens.dart';

class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      FeatureItem(
        title: "AI Chat Historian",
        subtitle: "Ask anything about\nthis Fort",
        icon: Icons.chat_bubble_rounded,
        iconColor: Colors.orange,
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => AIHistoryScreen()));
        },
      ),
      FeatureItem(
        title: "Fort Lens",
        subtitle: "Scan and Recognize",
        icon: Icons.camera_alt_rounded,
        iconColor: Colors.deepOrange,
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => FortLensScreen()));
        },
      ),
      FeatureItem(
        title: "360° View",
        subtitle: "Explore in 3D",
        icon: Icons.threed_rotation_rounded,
        iconColor: Colors.redAccent,
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => FullView()));
        },
      ),
      FeatureItem(
        title: "AI Day Planner",
        subtitle: "Plan your day",
        icon: Icons.calendar_today_rounded,
        iconColor: Colors.orangeAccent,
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => AiDayplanner()));
        },
      ),
    ];

    return GridView.count(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),

      // 🔧 FIXES:
      shrinkWrap: true, // makes GridView take only required height
      physics: const NeverScrollableScrollPhysics(), // disables its own scroll

      crossAxisCount: 2,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1, // adjust this to make cards square (1) or taller (0.9)

      children: features
          .map((feature) => GestureDetector(
                onTap: feature.onTap,
                child: FeatureCard(feature: feature),
              ))
          .toList(),
    );
  }
}

// Feature model class
class FeatureItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  FeatureItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });
}

// Reusable feature card widget
class FeatureCard extends StatelessWidget {
  final FeatureItem feature;
  const FeatureCard({super.key, required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color.fromARGB(255, 243, 201, 187), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      feature.iconColor.withOpacity(0.8),
                      feature.iconColor.withOpacity(0.5)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: feature.iconColor.withOpacity(0.3),
                      offset: const Offset(0, 5),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  feature.icon,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                feature.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF212121),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                feature.subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF555555),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
