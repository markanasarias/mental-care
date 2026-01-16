import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';

class EmotionLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> dateLabels;

  const EmotionLineChart({
    super.key,
    required this.values,
    required this.dateLabels,
  });

  String _formatDate(String input) {
    try {
      final dt = DateTime.parse(input);
      return DateFormat("MMM dd").format(dt);
    } catch (_) {
      return input;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220.h,
      child: LineChart(
        LineChartData(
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
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= dateLabels.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    _formatDate(dateLabels[index]),
                    style: AppTextStyles.caption,
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                values.length,
                (index) => FlSpot(index.toDouble(), values[index]),
              ),
              isCurved: true,
              color: AppColor.primary,
              barWidth: 3,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColor.primary.withOpacity(0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
