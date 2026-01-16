import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final _secureStorage = const FlutterSecureStorage();
  Future<void> saveUserData({
    required String token,
    required int userId,
    required String email,
  }) async {
    // Save token securely
    await _secureStorage.write(key: 'jwt_token', value: token);

    // Save non-sensitive data in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId);
    await prefs.setString('user_email', email);
  }

  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getInt('user_id'),
      'email': prefs.getString('user_email'),
    };
  }

  // Get the token for API headers
  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'jwt_token');
  }

  // Clear data on logout
  Future<void> clearStorage() async {
    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}