import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class AlertPieChart extends StatefulWidget {
  const AlertPieChart({super.key});

  @override
  State<AlertPieChart> createState() => _AlertPieChartState();
}

class _AlertPieChartState extends State<AlertPieChart> {
  int fortCount = 0;
  int eventCount = 0;
  int userCount = 0;
  int incidentCount = 0;

  @override
  void initState() {
    super.initState();
    fetchCounts();
  }

  Future<void> fetchCounts() async {
    FirebaseFirestore db = FirebaseFirestore.instance;

    setState(() async {
      fortCount = (await db.collection("forts").get()).docs.length;
      eventCount = (await db.collection("events").get()).docs.length;
      userCount = (await db.collection("users").get()).docs.length;
      incidentCount = (await db.collection("incidents").get()).docs.length;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> alertData = [
      {"title": "Forts", "value": fortCount.toDouble(), "color": const Color(0xfffcd8a8)},
      {"title": "Events", "value": eventCount.toDouble(), "color": const Color(0xffffb8a6)},
      {"title": "Users", "value": userCount.toDouble(), "color": const Color(0xffb9e8c9)},
      {"title": "Incidents", "value": incidentCount.toDouble(), "color": const Color(0xffcdd8f7)},
    ];

    double total = alertData.fold(0, (sum, item) => sum + (item["value"] as double));

    return Container(
      width: 32.0.w,
      height: 62.0.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Dashboard Summary",
            style: GoogleFonts.poppins(
              color: const Color(0xffFF6B35),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 2.h),

          Expanded(
            child: Row(
              children: [
                // Pie Chart Bigger
                Expanded(
                  flex: 2,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 45,
                      sections: alertData.map((data) {
                        double value = data["value"];
                        double percent = total == 0 ? 0 : (value / total) * 100;

                        return PieChartSectionData(
                          value: value,
                          color: data["color"],
                          radius: 75, // ✅ bigger chart slices
                          title: "${percent.toStringAsFixed(1)}%",
                          titleStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                SizedBox(width: 2.w),

                // Legends Bigger & Neat
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: alertData.map((data) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.4.h),
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: data["color"],
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              "${data["title"]}: ${data["value"].toInt()}",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}