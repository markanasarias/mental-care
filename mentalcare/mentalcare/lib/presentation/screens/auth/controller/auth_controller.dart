import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/data/api/auth_api.dart';

class AuthController extends GetxController {
  var obscurePassword = true.obs;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static const String _webClientId =
      '227798202826-pi5dfsvkf1ed5893h2309m5fupt8ufr8.apps.googleusercontent.com';

  @override
  void onInit() {
    super.onInit();
    _initializeGoogleSignIn();
  }

  Future<void> _initializeGoogleSignIn() async {
    try {
      await _googleSignIn.initialize(
        serverClientId: _webClientId, 
      );
    } catch (e) {
      debugPrint('Google Sign-In init error: $e');
    }
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> loginWithGoogle() async {
    try {
      final GoogleSignInAccount account = await _googleSignIn.authenticate();

      final String email = account.email;
      final String? idToken = account.authentication.idToken;

      debugPrint('Google User Email: $email');
      debugPrint('Google ID Token: $idToken');

      final response = await AuthApi().loginWithGoogle(email);

if (response.message == 'Login successful') {
  // result is now a Map, so this works!
  final token = response.result['token'];
  final user = response.result['user'];

  final storage = LocalStorageService();
  await storage.saveUserData(
    token: token,
    userId: user['id'],
    email: user['email'],
  );
  
  Get.offNamed('/home');
}else {
        Get.snackbar('Login Failed', response.message);
      }
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      Get.snackbar('Error', 'Google Sign-In failed');
    }
  }


  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
