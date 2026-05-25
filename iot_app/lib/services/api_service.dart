import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://sensor-backend-9dbk.onrender.com';

  static Future<List<dynamic>> getHistory() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/sensors/history/esp32_01'),
    );

    print(response.body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return [];
    }
  }
}