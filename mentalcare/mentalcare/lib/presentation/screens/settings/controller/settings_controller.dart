import 'package:get/get.dart';
import 'package:mentalcare/core/services/local_storage.dart';

class SettingsController extends GetxController {
  var userData = {}.obs;
  var token = ''.obs;
  var userId = 0.obs;
  var userEmail = ''.obs;

  // switches
  RxBool notificationsEnabled = true.obs;
  RxBool darkModeEnabled = false.obs;
  RxBool dailyReminderEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadUser();
  }

  Future<void> loadUser() async {
    final storage = LocalStorageService();
    final data = await storage.getUserData();
    userData.value = data;
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void toggleDarkMode(bool value) {
    darkModeEnabled.value = value;
    // Uncomment to actually switch themes
    // Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleDailyReminder(bool value) {
    dailyReminderEnabled.value = value;
  }

  void logout() async {
    await LocalStorageService().clearStorage();
    Get.offAllNamed('/login');
  }
}
