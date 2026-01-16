import 'package:get/get.dart';
import 'package:mentalcare/main.dart';
import 'package:mentalcare/presentation/home.dart';
import 'package:mentalcare/presentation/screens/activities/details.dart';
import 'package:mentalcare/presentation/screens/auth/controller/auth_binding.dart';
import 'package:mentalcare/presentation/screens/auth/page/login.dart';
import 'package:mentalcare/presentation/screens/detection/index.dart';
import 'package:mentalcare/presentation/splash_screen.dart';

class AppRoutes {
  static final routes = [
    GetPage(
      name: '/',
      page: () => SplashScreen(),
    ),
    GetPage(
      name: '/login',
      page: () => Login(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: '/home',
      page: () => const Home(),
    ),
     GetPage(
  name: '/emotiondetection',
  page: () => EmotionDetection(cameras: cameras),
),
  GetPage(
  name: '/activitiesdetails',
  page: () => ActivitiesDetails(),
),

  ];
}
