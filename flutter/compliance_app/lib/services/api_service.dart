import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Change this to your computer's local IP address (run: ipconfig)
  // Should be something like: 192.168.x.x or 10.x.x.x
  static const String baseURL = "http://10.107.220.181:5000"; // CHANGE THIS IP

  static Future<Map<String, dynamic>> predict(Map data) async {
    final url = Uri.parse("$baseURL/predict");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    print(response.body); // debug

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getScholarshipDetails() async {
    final url = Uri.parse("$baseURL/scholarship-details");

    final response = await http.get(
      url,
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load scholarship details');
    }
  }
}