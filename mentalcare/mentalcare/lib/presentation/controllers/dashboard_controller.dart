import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/data/api/activities_api.dart';
import 'package:mentalcare/data/api/dashboard_api.dart';
import 'package:mentalcare/presentation/widgets/graphs/bar_graph.dart';

class DashboardController extends GetxController {
  RxBool loading = false.obs;
  RxString currentEmotion = "".obs;
  var trendPercentage = "".obs;
  var trendStatus = "".obs;
  var currentEmotionId = 0.obs;
  var currentFeeling = ''.obs;

  RxList<double> graphValues = <double>[].obs;
  RxList<String> graphDates = <String>[].obs;

  RxList<Map<String, dynamic>> quickactivities = <Map<String, dynamic>>[].obs;

  RxInt userId = 0.obs;


  /// 🔹 Chart data
  final RxList<EmotionGraphModel> graphData = <EmotionGraphModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    initializeData();
  }

  Future<void> initializeData() async {
    loading.value = true;

    await loadUserId();

    await getcurrentemotion();

    await fetchTrend();

    await fetchgraph();

    getActivities();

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

  Future<void> fetchTrend() async {
    try {
      loading.value = true;
      final api = DashboardApi();
      final response = await api.getpercent(userId.value);

      print('trend: ${response.result}');

      if (response.status == 200) {
        // Accessing the 'result' map from your ResponseModel
        trendPercentage.value = response.result['trend_percentage'].toString();
        trendStatus.value = response.result['status_text'].toString();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch trend: $e');
    } finally {
      loading.value = false;
    }
  }

  Future<void> fetchgraph() async {
    try {
      loading.value = true;

      final api = DashboardApi();
      final response = await api.getgraph(userId.value);

      print('graph: ${response.result}');

      if (response.status == 200 && response.result != null) {
        graphData.clear();

        for (final item in response.result) {
          graphData.add(
            EmotionGraphModel(
              date: DateTime.parse(item['date']),
              emotion: item['emotion'],
              total: (item['total'] as num).toDouble(),
            ),
          );
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch graph: $e');
    } finally {
      loading.value = false;
    }
  }


  Future<void> getActivities() async {
    try {
      final api = ActivitiesApi();

      final result = await api.getactivities(currentEmotionId.value);

      if (result.result != null && result.result is List) {
        // Convert result to a list of maps
        final allActivities = List<Map<String, dynamic>>.from(result.result);

        // Limit to 4 items
        quickactivities.value = allActivities.length > 4
            ? allActivities.sublist(0, 4)
            : allActivities;
      } else {
        quickactivities.clear();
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
    return Colors.grey; // Fallback
  }
}
