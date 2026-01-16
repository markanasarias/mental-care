import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mentalcare/config/app_constant.dart';
import 'package:mentalcare/data/model/response_model.dart';


class ActivitiesApi {
Future<ResponseModel> getactivities(int id) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/exercises/$id');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );

  print(response.body);
  
  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result']; 
  final description = responseData['description'] ?? "";

  ResponseModel data = ResponseModel(message, status, result, description);
  return data;
}

}
