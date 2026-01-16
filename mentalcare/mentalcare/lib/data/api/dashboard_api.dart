import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mentalcare/config/app_constant.dart';
import 'package:mentalcare/data/model/response_model.dart';


class DashboardApi {
Future<ResponseModel> getcurrentemotion(int id) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/history/user/$id');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );

  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result']; 
  final description = responseData['description'] ?? "";

  ResponseModel data = ResponseModel(message, status, result, description);
  return data;
}

Future<ResponseModel> getpercent(int id) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/trend/user/$id');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );
  print(response);

  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result']; 
  final description = responseData['description'] ?? "";

  ResponseModel data = ResponseModel(message, status, result, description);
  return data;
}

Future<ResponseModel> getgraph(int id) async {
  final url = Uri.parse('${GlobalConstants.apiBaseUrl}/mental-care/trend/graph/$id');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );
  print(response);

  final responseData = json.decode(response.body);
  final status = response.statusCode;
  final message = responseData['message'];
  final result = responseData['result']; 
  final description = responseData['description'] ?? "";

  ResponseModel data = ResponseModel(message, status, result, description);
  return data;
}

}
