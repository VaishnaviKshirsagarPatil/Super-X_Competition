import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class UserLineChart extends StatelessWidget {
  const UserLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "User Growth Overview",
            style: TextStyle(
              color: Color(0xffFF6B35),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1.7,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey.withOpacity(0.2), strokeWidth: 1),
                  getDrawingVerticalLine: (value) =>
                      FlLine(color: Colors.grey.withOpacity(0.2), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        );
                        switch (value.toInt()) {
                          case 0:
                            return const Text('Jan', style: style);
                          case 1:
                            return const Text('Feb', style: style);
                          case 2:
                            return const Text('Mar', style: style);
                          case 3:
                            return const Text('Apr', style: style);
                          case 4:
                            return const Text('May', style: style);
                          case 5:
                            return const Text('Jun', style: style);
                          default:
                            return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 20,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                minX: 0,
                maxX: 5,
                minY: 0,
                maxY: 120,
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 40),   // Jan - Start moderately
                      FlSpot(1, 70),   // Feb - Jump up
                      FlSpot(2, 50),   // Mar - Dip down
                      FlSpot(3, 95),   // Apr - Big rise
                      FlSpot(4, 80),   // May - Slight drop
                      FlSpot(5, 110),  // Jun - High again
                    ],
                    isCurved: true,
                    color: const Color(0xffFF6B35),
                    barWidth: 4,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xffFF6B35).withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
