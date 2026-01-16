import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';
import 'package:mentalcare/presentation/controllers/dashboard_controller.dart';
import 'package:mentalcare/presentation/widgets/graphs/bar_graph.dart';
import 'package:mentalcare/presentation/widgets/graphs/line_graph.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardController controller = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(20.w),
                height: 165.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "How are you feeling today?",
                      style: AppTextStyles.title.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "Take a moment to check in with yourself",
                      style: AppTextStyles.body.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const Spacer(),
                    // --- THE NEW ENHANCED BUTTON ---
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          debugPrint("Reflection started");
                          Get.toNamed('/emotiondetection');
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          width: double.infinity,
                          height: 54.h,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(
                              0.2,
                            ), // Glass effect
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 30.sp,
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                "Mood Check-In",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Expanded(
                      child: _buildMoodCard(
                        title: "Current\nMood",
                        value: controller.currentFeeling.value,
                        icon: Icons.sentiment_satisfied_alt,
                        iconColor: const Color(0xFF98E2C6),
                        textColor: const Color(0xFF2D3142),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Obx(() {
                      String displayValue = controller.trendPercentage.isEmpty
                          ? "0%"
                          : "${controller.trendPercentage.value}%\n${controller.trendStatus.value}";
                      return _buildMoodCard(
                        title: "Weekly\nTrend",
                        value: displayValue,
                        icon: controller.trendStatus.value == "Better"
                            ? Icons.trending_up
                            : Icons.trending_down,
                        iconColor: const Color(0xFF8AB6E9),
                        textColor: const Color(0xFF2D3142),
                      );
                    }),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text("Weekly Mood Trend", style: AppTextStyles.subtitle),
              SizedBox(height: 10.h),
              Container(
                decoration: BoxDecoration(
                  color: AppColor.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(12.w),
                height: 230.h,
                child: Obx(() {
  if (controller.loading.value) {
    return const Center(child: CircularProgressIndicator());
  }

  if (controller.graphData.isEmpty) {
    return const Center(child: Text("No data"));
  }

  return EmotionBarChart(
    data: controller.graphData,
  );
}),

              ),

              SizedBox(height: 20.h),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Quick Activities", style: AppTextStyles.subtitle),
                      GestureDetector(
                        onTap: () {
                          debugPrint("See All tapped");
                        },
                        child: Text("See All", style: AppTextStyles.subtitle),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    height: 160.h,
                    child: Obx(() {
                      final activities = controller.quickactivities;

                      if (activities.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icon(Iconsax.Box, size: 64.sp, color: Colors.grey[400]),
                              SizedBox(height: 16.h),
                              Text(
                                "No activities found",
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                "Check back later for recommendations",
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // If activities exist, show the horizontal list
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.only(bottom: 10.h, left: 16.w),
                        clipBehavior: Clip.none,
                        itemCount: activities.length,
                        itemBuilder: (context, index) {
                          final activity = activities[index];

                          final gradientColors =
                              (activity['gradient_start'] != null &&
                                  activity['gradient_end'] != null)
                              ? [
                                  HexColor.fromHex(activity['gradient_start']),
                                  HexColor.fromHex(activity['gradient_end']),
                                ]
                              : [Colors.grey, Colors.grey];

                          return Container(
                            width: 115.w,
                            margin: EdgeInsets.only(right: 12.w),
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColor.white,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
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
                                Container(
                                  width: 50.w,
                                  height: 48.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: gradientColors,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      activity['icon'] ?? '',
                                      style: TextStyle(fontSize: 24.sp),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  activity['title'] ?? '',
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "${activity['duration_minutes'] ?? 0} min",
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timeChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected
              ? AppColor.primaryLight.withOpacity(0.15)
              : AppColor.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: selected ? AppColor.primary : AppColor.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColor.primary : AppColor.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmotionButton(String emoji, String label, VoidCallback onTap) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Text(emoji, style: TextStyle(fontSize: 24.sp)),
          ),
        ),
        SizedBox(height: 4.h),
        Text(label, style: AppTextStyles.label.copyWith(color: Colors.white)),
      ],
    );
  }

  Widget _buildMoodCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color textColor,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      height: 120.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
            child: Icon(icon, color: const Color(0xFF1B3A3E), size: 28.sp),
          ),
          SizedBox(width: 12.w),
          // The Text Content
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12.sp,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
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

class HexColor extends Color {
  HexColor(final int hexColor) : super(hexColor);

  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
