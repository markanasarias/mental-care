import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/presentation/home.dart';
import 'package:mentalcare/presentation/start_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int userId = 0;

  @override
  void initState() {
    super.initState();
    loadUserId(); // make sure this sets userId properly before checking

    Timer(const Duration(seconds: 3), () {
      if (userId == 0) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MindCareOnboarding()),
        );
      } else {
        Get.offNamed('/home');
      }
    });
  }

  Future<void> loadUserId() async {
    try {
      final storage = LocalStorageService();
      final userData = await storage.getUserData();

      if (userData['id'] != null) {
        userId = userData['id'];
        debugPrint('ActivitiesController: Loaded User ID $userId');
      }
    } catch (e) {
      debugPrint('Error loading user ID in ActivitiesController: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background shapes
            _buildBackgroundShapes(),

            // Main content
            SafeArea(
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
                        clipBehavior: Clip.none,
                        child: Transform.scale(
                          scale: 2.0,
                          child: Image.asset(
                            'assets/mindcare-logo.png',
                            width: 45.sp,
                            height: 45.sp,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // App Name
                      Text(
                        "Mental Care",
                        style: AppTextStyles.title.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 26.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "Your Mind. Our Care.",
                        style: AppTextStyles.body.copyWith(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 40.h),

                      // Loading Indicator
                      const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Decorative background shapes
  Widget _buildBackgroundShapes() {
    return Stack(
      children: [
        Positioned(
          top: -50.h,
          left: -50.w,
          child: _circleShape(200.w, Colors.white.withOpacity(0.3)),
        ),
        Positioned(
          bottom: 100.h,
          right: -30.w,
          child: _circleShape(150.w, Colors.blue.withOpacity(0.05)),
        ),
      ],
    );
  }

  // Helper function to create circle shapes
  Widget _circleShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
