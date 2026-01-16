import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mentalcare/config/app_text.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:mentalcare/config/app_color.dart';

class OnboardingModel {
  final String title;
  final String description;
  final String imagePath;

  OnboardingModel({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}

class MindCareOnboarding extends StatefulWidget {
  const MindCareOnboarding({super.key});

  @override
  State<MindCareOnboarding> createState() => _MindCareOnboardingState();
}

class _MindCareOnboardingState extends State<MindCareOnboarding> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  final List<OnboardingModel> screens = [
    OnboardingModel(
      title: "Welcome to MindCare",
      description:
          "Your personal companion for mental wellness and emotional balance",
      imagePath: 'assets/onboarding-welcome.png',
    ),
    OnboardingModel(
      title: "Track Your Emotions",
      description:
          "Express yourself through text, voice, or photos to understand your feelings",
      imagePath: 'assets/onboarding-track.png',
    ),
    OnboardingModel(
      title: "Personalized Guidance",
      description:
          "Receive tailored activities and recommendations based on your emotional state",
      imagePath: 'assets/onboarding-guidance.png',
    ),
  ];

  void _navigateToHome() {
    Get.offNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => isLastPage = index == screens.length - 1);
                },
                itemCount: screens.length,
                itemBuilder: (context, index) {
                  final item = screens[index];

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 200.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColor.surface,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30.r),
                            child: Image.asset(
                              item.imagePath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: 40.h),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.header,
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.subtitle.copyWith(
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 30.h),
                        SmoothPageIndicator(
                          controller: _controller,
                          count: screens.length,
                          effect: ExpandingDotsEffect(
                            dotHeight: 8.h,
                            dotWidth: 8.w,
                            activeDotColor: AppColor.primary,
                            dotColor: AppColor.border,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 20.h),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 60.h,
                    child: ElevatedButton(
                      onPressed: () {
                        if (isLastPage) {
                          _navigateToHome();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLastPage ? "Get Started" : "Next",
                            style: AppTextStyles.button,
                          ),
                          SizedBox(width: 8.w),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  TextButton(
                    onPressed: _navigateToHome,
                    child: Text(
                      "Skip",
                      style: AppTextStyles.link,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
