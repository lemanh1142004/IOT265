import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // 🔹 Base URL cho các tính năng Đăng nhập / Đăng ký công khai
  static const base = 'https://sensor-backend-9dbk.onrender.com/api/auth';

  // ✨ THÊM BIẾN NÀY: Base URL dành riêng cho các tính năng của ADMIN
  static const adminBase = 'https://sensor-backend-9dbk.onrender.com/api/admin';

  // 1. Lấy danh sách toàn bộ người dùng
  static Future<List<dynamic>> getAllUsers() async {
    try {
      final res = await http.get(Uri.parse('$adminBase/users')).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      return [];
    } catch (e) {
      print("🚨 Lỗi getAllUsers: $e");
      return [];
    }
  }

  // 2. Khóa hoặc Mở khóa tài khoản người dùng
  static Future<bool> updateUserStatus(int userId, String newStatus) async {
    try {
      final res = await http.put(
        Uri.parse('$adminBase/users/$userId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': newStatus}),
      ).timeout(const Duration(seconds: 15));
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print("🚨 Lỗi updateUserStatus: $e");
      return false;
    }
  }

  // 3. Đăng nhập hệ thống
  static Future<Map?> login(String username, String password) async {
    try {
      print("Đang gửi yêu cầu đăng nhập tới: $base/login");

      final res = await http.post(
        Uri.parse('$base/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 20)); // Tự ngắt sau 20s nếu Render ngủ đông

      print("Kết quả HTTP Status: ${res.statusCode}");
      print("Dữ liệu trả về: ${res.body}");

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        // Nếu backend trả về object User hợp lệ (có chứa trường id)
        if (decoded is Map && decoded.containsKey('id')) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      print("🚨 Lỗi tại AuthService.login: $e");
      return null;
    }
  }

  // 4. Đăng ký tài khoản mới
  static Future<bool> register(
    String name,
    String username,
    String password,
    String role,
  ) async {
    try {
      print("Đang gửi yêu cầu đăng ký tới: $base/register");

      final res = await http.post(
        Uri.parse('$base/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': name, // Khớp với trường fullName của Object User trong Spring Boot
          'username': username,
          'password': password,
          'role': role // Gửi chuỗi IN HOA (ADMIN / USER) lên server
        }),
      ).timeout(const Duration(seconds: 20));

      print("Kết quả Đăng ký HTTP Status: ${res.statusCode}");
      return res.statusCode == 200;
    } catch (e) {
      print("🚨 Lỗi tại AuthService.register: $e");
      return false;
    }
  }
}