import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mentalcare/core/services/local_storage.dart';
import 'package:mentalcare/data/api/auth_api.dart';

class AuthController extends GetxController {
  var obscurePassword = true.obs;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> loginWithGoogle() async {
    try {
      // Use FirebaseAuth's new Google sign-in provider
      final googleProvider = GoogleAuthProvider();

      // Sign in with Firebase directly
      final UserCredential userCredential =
          await _auth.signInWithProvider(googleProvider);

      final email = userCredential.user?.email;
      if (email == null) throw "Failed to get email from Google";

      debugPrint("Firebase Google Email: $email");

      // Send email to backend
      final response = await AuthApi().loginWithGoogle(email);

      if (response.message == 'Login successful') {
        final token = response.result['token'];
        final user = response.result['user'];

        final storage = LocalStorageService();
        await storage.saveUserData(
          token: token,
          userId: user['id'],
          email: user['email'],
        );

        Get.offNamed('/home');
      } else {
        Get.snackbar('Login Failed', response.message);
      }
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      Get.snackbar('Error', 'Google Sign-In failed');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
