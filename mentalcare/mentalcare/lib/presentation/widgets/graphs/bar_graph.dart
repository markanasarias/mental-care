import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// ===============================
/// MODEL
/// ===============================
class EmotionGraphModel {
  final DateTime date;
  final String emotion;
  final double total;

  EmotionGraphModel({
    required this.date,
    required this.emotion,
    required this.total,
  });

  factory EmotionGraphModel.fromJson(Map<String, dynamic> json) {
    return EmotionGraphModel(
      date: DateTime.parse(json['date']),
      emotion: json['emotion'],
      total: (json['total'] as num).toDouble(),
    );
  }
}

/// ===============================
/// COLOR MAPPING
/// ===============================
Color emotionColor(String emotion) {
  switch (emotion.toLowerCase()) {
    case 'terrible':
    case 'sad':
      return const Color(0xFFFF5A5A); // Red
    case 'fine':
      return const Color(0xFFFFC84D); // Yellow
    case 'good':
      return const Color(0xFF6CD38B); // Light Green
    case 'great':
    case 'happy':
      return const Color(0xFF3CB371); // Green
    default:
      return Colors.grey;
  }
}

/// ===============================
/// MAIN CHART WIDGET
/// ===============================
class EmotionBarChart extends StatelessWidget {
  final List<EmotionGraphModel> data;

  const EmotionBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230.h,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 LEGEND
          Wrap(
            spacing: 8.w,
            children: const [
              _LegendPill(label: "Terrible", color: Color(0xFFFF5A5A)),
              _LegendPill(label: "Fine", color: Color(0xFFFFC84D)),
              _LegendPill(label: "Good", color: Color(0xFF6CD38B)),
              _LegendPill(label: "Great", color: Color(0xFF3CB371)),
            ],
          ),

          SizedBox(height: 16.h),

          /// 🔹 BAR CHART
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: 10,
                alignment: BarChartAlignment.spaceBetween,
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final index = value.toInt();
                        if (index >= data.length) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: EdgeInsets.only(top: 6.h),
                          child: Text(
                            data[index].date.day.toString(),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(
                  data.length,
                  (index) => BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data[index].total,
                        width: 14.w,
                        borderRadius: BorderRadius.circular(6.r),
                        color: emotionColor(data[index].emotion),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          /// 🔹 MONTH LABEL
          Center(
            child: Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                DateFormat('MMMM').format(data.first.date),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ===============================
/// LEGEND PILL
/// ===============================
class _LegendPill extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendPill({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
