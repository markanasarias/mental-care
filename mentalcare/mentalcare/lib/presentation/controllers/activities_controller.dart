import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/data/api/activities_api.dart';
import 'package:mentalcare/data/api/dashboard_api.dart';
import 'package:mentalcare/presentation/controllers/dashboard_controller.dart';

class ActivitiesController extends GetxController {
  RxBool loading = false.obs;
  RxList<Map<String, dynamic>> activities = <Map<String, dynamic>>[].obs;

  RxInt userId = 0.obs;
  var currentEmotionId = 0.obs;
  var currentFeeling = ''.obs;

  // late DashboardController dashboardController;

  @override
  void onInit() {
    super.onInit();
    //  dashboardController = Get.find<DashboardController>();
    initializeData();
  }

  @override
  void onReady() {
    super.onReady();
    getcurrentemotion();
  }

  Future<void> initializeData() async {
    loading.value = true;

    // 1. Get the ID from Local Storage
    await loadUserId();

    // 2. Fetch activities (using the ID if needed, or your default emotionId)

    await getcurrentemotion();

    loading.value = false;
  }

  Future<void> loadUserId() async {
    try {
      final storage = LocalStorageService();
      final userData = await storage.getUserData();

      if (userData['id'] != null) {
        userId.value = userData['id'];
        debugPrint('ActivitiesController: Loaded User ID ${userId.value}');
      }
    } catch (e) {
      debugPrint('Error loading user ID in ActivitiesController: $e');
    }
  }

  Future<void> getcurrentemotion() async {
    try {
      final api = DashboardApi();
      final response = await api.getcurrentemotion(userId.value);

      if (response.result != null &&
          response.result is List &&
          response.result.isNotEmpty) {
        final latestEmotion = response.result[0];

        currentEmotionId.value = latestEmotion['emotion_id'];
        currentFeeling.value = latestEmotion['feeling'];

        print('new emotion: ${currentEmotionId.value}');
        await getActivities();
      } else {
        currentEmotionId.value = 0;
        currentFeeling.value = "No Data";
      }
    } catch (e) {
      currentEmotionId.value = 0;
      currentFeeling.value = "Error";
      Get.snackbar('Error', 'Failed to fetch emotion');
    }
  }

  Future<void> getActivities() async {
    activities.clear();
    print('emotion ito:${currentEmotionId.value}');
    try {
      final api = ActivitiesApi();

      final result = await api.getactivities(currentEmotionId.value);

      if (result.result != null && result.result is List) {
        activities.value = List<Map<String, dynamic>>.from(result.result);
      } else {
        activities.clear();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch activities');
      debugPrint('getActivities error: $e');
    } finally {
      loading.value = false;
    }
  }

  Color hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return Colors.grey;
  }
}
