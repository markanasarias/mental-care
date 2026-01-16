import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';
import 'package:mentalcare/presentation/screens/splash_screen/controller/splash_screen_controller.dart';

class SplashScreen extends GetView<SplashController> {
   SplashScreen({super.key});
  final SplashController controller = Get.put(SplashController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 100.w,
                  width: 100.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Icon(
                    Icons.store_rounded,
                    color: AppColor.primary,
                    size: 60.w,
                  ),
                ),
                SizedBox(height: 24.h),

                // App Name
                Text(
                  "Sales Inventory",
                  style: AppTextStyles.title.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 26.sp,
                  ),
                ),

                SizedBox(height: 8.h),

                // Tagline
                Text(
                  "Track. Manage. Grow.",
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white70,
                    fontSize: 14.sp,
                  ),
                ),

                SizedBox(height: 40.h),

                // Progress Indicator
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
