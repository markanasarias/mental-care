import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:mentalcare/config/routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MentalCare',
          theme: ThemeData(
            primaryColor: Colors.white,
            useMaterial3: false,
          ),
          initialRoute: '/',
          getPages: AppRoutes.routes,
          home: child,
        );
      },
    );
  }
}