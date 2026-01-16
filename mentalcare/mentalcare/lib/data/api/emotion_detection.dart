import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mentalcare/config/app_constant.dart';
import 'package:mentalcare/data/model/response_model.dart';


class EmotionDetectionApi {
Future<ResponseModel> getemotion(String emotionName) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/emotions/$emotionName');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );


  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result']; // FIXED: use object directly
  final description = responseData['description'] ?? "";

  ResponseModel data = ResponseModel(message, status, result, description);
  return data;
}

Future<ResponseModel> insertemotion(int emotionName, int userId) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/user_emotion');

  final body = json.encode({
    "user_id": userId,
    "emotion_id": emotionName,
  });

   print('emotion body: $body');

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: body,
  );

  print('emotion: ${response.body}');

  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result'];
  final description = responseData['description'] ?? "";

  return ResponseModel(message, status, result, description);
}

// Future<ResponseModel> insertexercise() async {
//   final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/insert-exercises');

//   final response = await http.post(
//     url,
//     headers: {"Content-Type": "application/json"},
//     body: body,
//   );

//   print('emotion: ${response.body}');

//   final responseData = json.decode(response.body);
//   final status = response.statusCode;
//   final message = responseData['message'];
//   final result = responseData['result'];
//   final description = responseData['description'] ?? "";

//   return ResponseModel(message, status, result, description);
// }


}
