import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mentalcare/config/app_constant.dart';
import 'package:mentalcare/data/model/response_model.dart';


class AuthApi {

Future<ResponseModel> loginWithGoogle(String username) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/auth/login');
  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({'email': username}),
  );

  final responseData = json.decode(response.body);
  
  // FIX 1: Access 'result' directly (don't use 'data' if it's not in the JSON)
  // FIX 2: Do NOT wrap it in brackets []
  final result = responseData['result']; 

  return ResponseModel(
    responseData['message'],
    response.statusCode,
    result,
    responseData['description'] ?? "",
  );
}
}
