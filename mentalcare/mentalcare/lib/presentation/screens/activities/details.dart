import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:mentalcare/presentation/controllers/activities_controller.dart';
import 'package:mentalcare/presentation/widgets/appbar/global_appbar.dart';

class ActivitiesDetails extends StatefulWidget {
  const ActivitiesDetails({super.key});

  @override
  State<ActivitiesDetails> createState() => _ActivitiesDetailsState();
}

class _ActivitiesDetailsState extends State<ActivitiesDetails> {
  final ActivitiesController actcontroller = Get.put(ActivitiesController());

  // State to track current step
  int currentStepIndex = 0;

  // Activity data passed from previous page
  late final Map<String, dynamic> activity;
  late final List<Map<String, dynamic>> steps;

@override
void initState() {
  super.initState();
  
  // Get the activity from arguments
  activity = Get.arguments ?? {};

  // Some API results use 'instruction', others might have 'instructions'
  final rawInstructions = activity['instructions'] ?? activity['instruction'] ?? [];

  // Map instructions to a consistent format
  steps = (rawInstructions as List<dynamic>)
      .map((e) => {
            "step": e['step'] ?? 0,
            "time": e['time'] ?? e['timee'] ?? "0:00",
            "title": e['title'] ?? "",
            "instructions": List<String>.from(e['detail'] ?? []),
          })
      .toList();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FF),
      appBar: const GlobalAppBar(showBackButton: true),
      body: Column(
        children: [
          // Header Section
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Column(
              children: [
                Text(
                  activity['title'] ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
                ),
                Text(
                  "${activity['duration_minutes'] ?? 0} min",
                  style: GoogleFonts.poppins(fontSize: 14.sp, color: Colors.grey),
                ),
                SizedBox(height: 15.h),
                // Progress Bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: LinearProgressIndicator(
                    value: steps.isNotEmpty ? (currentStepIndex + 1) / steps.length : 0,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFFADC7FF),
                    minHeight: 4.h,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Steps List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              itemCount: steps.length,
              itemBuilder: (context, index) {
                bool isActive = index == currentStepIndex;
                return _buildStepCard(steps[index], isActive);
              },
            ),
          ),

          // Bottom Controls
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildStepCard(Map<String, dynamic> step, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        gradient: isActive
            ? const LinearGradient(
                colors: [Color(0xFFE8EFFF), Color(0xFFF3E9FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        boxShadow: isActive
            ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Step ${step['step']} • ${step['time']}",
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: isActive ? const Color(0xFF6B8BE8) : Colors.grey,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            step['title'] ?? '',
            style: GoogleFonts.poppins(
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.black87 : Colors.black45,
            ),
          ),
          SizedBox(height: 10.h),
          if (step['instructions'] != null)
            ...step['instructions'].map<Widget>((text) => Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.eco_outlined,
                          size: 16.sp, color: isActive ? const Color(0xFF81C784) : Colors.grey.shade300),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          text,
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: isActive ? Colors.black : Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 35.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Button
          TextButton(
            onPressed: currentStepIndex > 0 ? () => setState(() => currentStepIndex--) : null,
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            ),
            child: Text("Previous", style: GoogleFonts.poppins(color: Colors.grey.shade700)),
          ),

          // Timer Circle
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFADC7FF).withOpacity(0.3), width: 2),
            ),
            child: Text(
              steps.isNotEmpty ? steps[currentStepIndex]['time'].split('–').first : "0:00",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12.sp),
            ),
          ),

          // Next / Finish Button
          ElevatedButton(
            onPressed: () {
              if (currentStepIndex < steps.length - 1) {
                setState(() => currentStepIndex++);
              } else {
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFADC7FF),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 10.h),
            ),
            child: Text(
              currentStepIndex < steps.length - 1 ? "Next" : "Finish",
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
