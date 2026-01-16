import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:mentalcare/presentation/app.dart';


List<CameraDescription> cameras = [];
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

    cameras = await availableCameras();

  runApp(const App());
}
