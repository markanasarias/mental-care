import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mentalcare/config/app_text.dart';
import '../controller/auth_controller.dart';

class Login extends GetView<AuthController> {
  Login({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Gradient and Abstract Shapes
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                    colors: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            ),
          ),
          _buildBackgroundShapes(),

          // 2. Main Content
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Logo Section
                  Column(
                    children: [
                      Image.asset(
                        'assets/mindcare-logo.png',
                        width: 300.w,
                        height: 300.w,
                      ),
                      Text(
                        "MIND CARE",
                        style: AppTextStyles.title.copyWith(
                          fontSize: 24.sp,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey[800],
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Tagline
                  Text(
                    "Sign in to continue your journey",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  SizedBox(height: 30.h),

                  // Google Sign-In Button
                  _buildGoogleButton(),

                  SizedBox(height: 20.h),
                  
                  Text(
                    "Securely connect your account.",
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),

                
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Container(
      width: double.infinity,
      height: 55.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () => controller.loginWithGoogle(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/google.png', width: 24.w), // Path to your Google G icon
                SizedBox(width: 12.w),
                Text(
                  "Sign in with Google",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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

  Widget _circleShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}