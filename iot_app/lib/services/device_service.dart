import 'dart:convert';
import 'package:http/http.dart' as http;

class DeviceService {
  static const adminBase = 'https://sensor-backend-9dbk.onrender.com/api/admin';

  // ✨ THÊM HÀM NÀY: Gọi API cập nhật ngưỡng cài đặt
  static Future<bool> updateThresholds({
    required String deviceId,
    required double tempThreshold,  
    required int gasThreshold,
  }) async {
    try {
      final res = await http.put(
        Uri.parse('$adminBase/devices/$deviceId/thresholds'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tempThreshold': tempThreshold,
          'gasThreshold': gasThreshold,
        }),
      ).timeout(const Duration(seconds: 15));

      print("Kết quả cập nhật ngưỡng Status: ${res.statusCode}");
      return res.statusCode == 200;
    } catch (e) {
      print("🚨 Lỗi tại DeviceService.updateThresholds: $e");
      return false;
    }
  }
}