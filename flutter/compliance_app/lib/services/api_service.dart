import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<Map<String, dynamic>> predict(Map data) async {
    final url = Uri.parse("http://10.107.220.181:5000/predict");


    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    print(response.body); // debug

    return jsonDecode(response.body);
  }
}