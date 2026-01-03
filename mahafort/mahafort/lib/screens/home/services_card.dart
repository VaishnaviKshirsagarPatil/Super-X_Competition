import 'package:flutter/material.dart';
import 'package:mahafort/screens/services/desaster_alert.dart';
import 'package:mahafort/screens/services/events.dart';
import 'package:mahafort/screens/services/incident.dart';

import 'package:mahafort/screens/services/shopping.dart';
import 'package:mahafort/screens/services/steps.dart';

class RoundedImageWithTextRow extends StatelessWidget {
  const RoundedImageWithTextRow({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        "image":
            "assets/disaster.jpg",
        "label": "Incident\nReport",
        "page": const IncidentReportingPage(),
      },
    
      {
        "image":
            "assets/steps.jpeg",
        "label": "Step\nTracker",
        "page": const RealTimeStepCounter(),
      },
      {
        "image":
            "assets/shop.jpg",
        "label": "Trekking\nGears",
        "page":  TrekkingGearScreen(),
      },
       {
        "image":
            "assets/events.jpeg",
        "label": "Fort\nEvents",
        "page":  EventsScreen(),
      },
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
       
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Wrap CircleAvatar with GestureDetector
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item["page"] as Widget),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.deepOrange,
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 33,
                      backgroundImage: AssetImage(item["image"] as String),
                    ),
                  ),
                ),
                const SizedBox(height: 5),

                // Centered text label
                SizedBox(
                  width: 75, // fixed width for consistent alignment
                  child: Text(
                    item["label"] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
