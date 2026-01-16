import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mentalcare/presentation/controllers/activities_controller.dart';

class Activities extends StatelessWidget {
  Activities({super.key});

  final ActivitiesController controller = Get.put(ActivitiesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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

          // Recommended Section
          final firstActivity = controller.activities.first;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Column(
              children: [
                // Recommended Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.r),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        controller.hexToColor(firstActivity['gradient_start'] ?? "#8176E0"),
                        controller.hexToColor(firstActivity['gradient_end'] ?? "#7BD5E2"),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Recommended for you",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        firstActivity['title'] ?? '',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        firstActivity['subtitle'] ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.toNamed(
                            '/activitiesdetails',
                            arguments: firstActivity, // pass entire exercise
                          );
                        },
                        icon: const Icon(Icons.play_arrow_outlined, color: Color(0xFF8176E0)),
                        label: Text(
                          "Start Now",
                          style: TextStyle(
                            color: const Color(0xFF8176E0),
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Activity List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.activities.length,
                  itemBuilder: (context, index) {
                    final item = controller.activities[index];
                    return _buildActivityCard(item);
                  },
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

Widget _buildActivityCard(Map item) {
  return Container(
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      children: [
        // Icon or Emoji
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                controller.hexToColor(item['gradient_start'] ?? "#FFFFFF"),
                controller.hexToColor(item['gradient_end'] ?? "#FFFFFF"),
              ],
            ),
          ),
          child: Center(
            child: item['icon'] != null
                ? (item['icon'].endsWith('.png')
                    ? Image.asset(
                        "assets/icons/${item['icon']}",
                        width: 32.w,
                        height: 32.w,
                        fit: BoxFit.contain,
                      )
                    : Text(
                        item['icon'],
                        style: TextStyle(fontSize: 24.sp),
                      ))
                : const SizedBox(),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['title'] ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1D1D35),
                ),
              ),
              Text(
                item['subtitle'] ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: Colors.grey[500],
                ),
              ),
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(Iconsax.clock_copy, size: 14.sp, color: Colors.grey),
                  SizedBox(width: 4.w),
                  Text(
                    "${item['duration_minutes'] ?? 0} min",
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Play Icon Button
        GestureDetector(
           onTap: () {
    Get.toNamed('/activitiesdetails', arguments: item);
  },
          child: Icon(
            Icons.play_arrow_outlined,
            color: const Color(0xFF8176E0),
            size: 28.sp,
          ),
        ),
      ],
    ),
  );
}

}
