import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';

class CategoryPieChart extends StatelessWidget {
final List<double> values;
final List<String> categories;

const CategoryPieChart({
super.key,
required this.values,
required this.categories,
});

@override
Widget build(BuildContext context) {
final topValues = values.length > 5 ? values.sublist(0, 5) : values;
final topCategories = categories.length > 5 ? categories.sublist(0, 5) : categories;

return PieChart(
  PieChartData(
    sections: List.generate(topValues.length, (index) {
      return PieChartSectionData(
        value: topValues[index],
        title: '${topCategories[index]}\n${topValues[index].toInt()}',
        radius: 60.r,
        titleStyle: AppTextStyles.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12.sp,
        ),
        color: AppColor.primary.withOpacity(0.2 + (index * 0.15)),
      );
    }),
    sectionsSpace: 4,
    centerSpaceRadius: 30.r,
  ),
);

}
}
