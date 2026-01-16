import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:mentalcare/presentation/controllers/activities_controller.dart';
import 'package:mentalcare/presentation/controllers/dashboard_controller.dart';
import 'package:mentalcare/presentation/controllers/detection_controller.dart';
import 'package:mentalcare/presentation/home.dart';
import 'package:mentalcare/presentation/widgets/appbar/global_appbar.dart';

class EmotionDetection extends StatefulWidget {
  final List<CameraDescription> cameras;
  EmotionDetection({super.key, required this.cameras});

  @override
  State<EmotionDetection> createState() => _EmotionDetectionState();
}

class _EmotionDetectionState extends State<EmotionDetection> {
  final EmotionDetectionController controller = Get.put(
    EmotionDetectionController(),
  );

  final ActivitiesController actcontroller = Get.put(ActivitiesController());
  final DashboardController dashboardcontroller = Get.put(
    DashboardController(),
  );

  @override
  void initState() {
    super.initState();
    if (controller.selectedIndex.value == 2) {
      controller.startCamera(widget.cameras);
    }

    ever(controller.selectedIndex, (int index) {
      if (index == 2 && !controller.isCameraOn.value) {
        controller.startCamera(widget.cameras);
      } else if (index != 2 && controller.isCameraOn.value) {
        controller.stopCamera();
      }
    });
  }

  @override
  void dispose() {
    controller.stopCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FF),
      appBar: const GlobalAppBar(showBackButton: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  _buildTabItem(0, Icons.chat_bubble_outline, "Text"),
                  _buildTabItem(1, Icons.mic_none_outlined, "Voice"),
                  _buildTabItem(2, Icons.camera_alt_outlined, "Face"),
                ],
              ),
            ),

            SizedBox(height: 25.h),

            Obx(
              () => !controller.showResult.value
                  ? _buildMainContent()
                  : const SizedBox(),
            ),
            SizedBox(height: 20.h),

            //_buildResultCard(context),
            Obx(
              () => controller.showResult.value
                  ? _buildResultCard(context)
                  : const SizedBox(),
            ),
            Obx(
              () =>
                  (!controller.showResult.value &&
                      !controller.isAnalyzing.value)
                  ? _buildTipSection()
                  : const SizedBox(),
            ),

            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context) {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90.w,
              height: 90.w,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD54F),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _mapEmotionToEmoji(controller.detectedEmotion.value),
                  style: TextStyle(fontSize: 42),
                ),
              ),
            ),

            SizedBox(height: 20.h),
            Text(
              "You're feeling ${controller.detectedEmotion.value}",
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 8.h),
            // Subtitle
            Text(
              controller.emotionNote.value,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.black54,
              ),
            ),

            SizedBox(height: 28.h),
            // Buttons row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.showResult.value = false;
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                      side: BorderSide(color: Colors.grey.withOpacity(0.4)),
                    ),
                    child: Text(
                      "Try Again",
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      actcontroller.getcurrentemotion();
                      dashboardcontroller.getcurrentemotion();
                      dashboardcontroller.fetchTrend();
                      dashboardcontroller.getActivities();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Home(initialIndex: 1),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size.fromHeight(48.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                      backgroundColor: const Color(0xFF8EDACD),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_awesome, size: 18),
                        SizedBox(width: 6.w),
                        Text(
                          "Get Activities",
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return Obx(() {
      if (controller.selectedIndex.value == 0) {
        // TEXT UI
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25.r),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(20.w),
                child: TextField(
                  controller: controller.textController,
                  maxLines: 15,
                  decoration: InputDecoration(
                    hintText: "Write about how you're feeling today...",
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.grey[400],
                      fontSize: 14.sp,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${controller.textController.text.length} characters",
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: 13.sp,
                      ),
                    ),
                    _buildActionButton(
                      controller.isAnalyzing.value
                          ? "Processing..."
                          : "Analyze",
                      controller.isAnalyzing.value
                          ? Icons.hourglass_empty
                          : Icons.auto_awesome,
                      onTap: () {
                        controller.analyzeEmotion(type: EmotionInputType.text);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      } else if (controller.selectedIndex.value == 1) {
        return Obx(
          () => GestureDetector(
            onTap: controller.toggleRecording,
            child: Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    controller.isRecording.value ? Icons.stop : Icons.mic,
                    size: 60,
                    color: const Color(0xFF8E8CD8),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    controller.isRecording.value
                        ? "Recording..."
                        : "Tap to Start Recording",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildActionButton(
                    controller.isAnalyzing.value ? "Processing..." : "Analyze",
                    controller.isAnalyzing.value
                        ? Icons.hourglass_empty
                        : Icons.auto_awesome,
                    isDisabled: controller.isRecording.value,
                    onTap: () async {
                      final audio = controller.recordedAudioFile;
                      if (audio != null) {
                        controller.analyzeEmotionFromAudio(audio);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        return Obx(() {
          return GestureDetector(
            onTap: () {
              if (!controller.isCameraOn.value) {
                controller.startCamera(widget.cameras);
              }
            },
            child: Container(
              height: 500.h,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child:
                  controller.isCameraOn.value &&
                      controller.cameraController!.value.isInitialized
                  ? SizedBox(
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: Stack(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.fill,
                                child: SizedBox(
                                  // Provide the controller size to help FittedBox calculate aspect ratio
                                  width:
                                      controller
                                          .cameraController!
                                          .value
                                          .previewSize
                                          ?.height ??
                                      1,
                                  height:
                                      controller
                                          .cameraController!
                                          .value
                                          .previewSize
                                          ?.width ??
                                      1,
                                  child: CameraPreview(
                                    controller.cameraController!,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 15,
                              right: 15,
                              child: CircleAvatar(
                                backgroundColor: Colors.black.withOpacity(0.5),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.flip_camera_ios,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    controller.toggleCamera();
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 20,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: _buildActionButton(
                                  controller.isAnalyzing.value
                                      ? "Processing..."
                                      : "Analyze",
                                  controller.isAnalyzing.value
                                      ? Icons.hourglass_empty
                                      : Icons.auto_awesome,
                                  onTap: () async {
                                    final image = await controller
                                        .captureImage();
                                    if (image != null) {
                                      controller.analyzeEmotionFromImage(image);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.face_retouching_natural,
                          size: 60,
                          color: const Color(0xFF8EDACD),
                        ),
                        SizedBox(height: 20),
                        Text(
                          "Position your face in the frame",
                          style: GoogleFonts.poppins(fontSize: 16),
                        ),
                        SizedBox(height: 30),
                        ElevatedButton.icon(
                          onPressed: () {
                            controller.startCamera(widget.cameras);
                          },
                          icon: Icon(Icons.camera_alt),
                          label: Text("Open Camera"),
                        ),
                      ],
                    ),
            ),
          );
        });
      }
    });
  }

  Widget _buildTipSection() {
    return Obx(() {
      String tipText = "";
      if (controller.selectedIndex.value == 0)
        tipText =
            "Write freely without judgment. The more details you share, the better.";
      if (controller.selectedIndex.value == 1)
        tipText =
            "Speak naturally in a quiet environment. Take time to express yourself.";
      if (controller.selectedIndex.value == 2)
        tipText =
            "Ensure good lighting and look directly at the camera for best results.";

      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF9F3),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFE0),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: const Text("💡", style: TextStyle(fontSize: 20)),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tip",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  Text(
                    tipText,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    return Obx(() {
      bool isSelected = controller.selectedIndex.value == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.changeTab(index),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: isSelected ? controller.primaryGradient : null,
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.grey,
                  size: 18.sp,
                ),
                SizedBox(width: 5.w),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildActionButton(
    String label,
    IconData icon, {
    required VoidCallback onTap,
    bool isDisabled = false,
  }) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          gradient: controller.primaryGradient,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: controller.isAnalyzing.value
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(icon, color: Colors.white, size: 18),
          label: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          ),
        ),
      ),
    );
  }

  String _mapEmotionToEmoji(String emotion) {
    switch (emotion.toLowerCase()) {
      case "happy":
      case "joy":
      case "excitement":
        return "😊";
      case "sad":
      case "grief":
      case "loneliness":
        return "😢";
      case "anger":
      case "frustration":
      case "rage":
        return "😠";
      case "fear":
      case "anxiety":
      case "nervousness":
        return "😨";
      case "love":
      case "affection":
      case "admiration":
        return "❤️";
      case "surprise":
        return "😲";
      case "disgust":
        return "🤢";
      case "calm":
      case "relaxed":
      case "peaceful":
        return "😌";
      default:
        return "😐"; // neutral
    }
  }
}
