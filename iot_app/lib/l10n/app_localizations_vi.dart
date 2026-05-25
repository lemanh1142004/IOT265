// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Ứng dụng IoT Cảnh Báo Cháy';

  @override
  String get dashboardTitle => 'Bảng Điều Khiển IoT Cháy';

  @override
  String get allDevices => 'Tất cả thiết bị';

  @override
  String get alerts => 'Cảnh báo';

  @override
  String get liveSensorData => 'Dữ liệu cảm biến trực tiếp';

  @override
  String get emergencyControls => 'Điều khiển khẩn cấp';

  @override
  String get devices => 'Thiết bị';

  @override
  String get seeAll => 'Xem tất cả';

  @override
  String get temperature => 'Nhiệt độ';

  @override
  String get gas => 'Khí gas';

  @override
  String get smoke => 'Khói';

  @override
  String get activeAlerts => 'Cảnh báo';

  @override
  String get ventilationFan => 'Quạt thông gió';

  @override
  String get warningLight => 'Đèn cảnh báo';

  @override
  String get alarmSpeaker => 'Loa cảnh báo';

  @override
  String get running => 'Đang chạy';

  @override
  String get stopped => 'Đã dừng';

  @override
  String get activated => 'Đang bật';

  @override
  String get disabled => 'Đã tắt';

  @override
  String get safe => 'An toàn';

  @override
  String get warning => 'Cảnh báo';

  @override
  String get danger => 'Nguy hiểm';

  @override
  String get systemSafeMessage => 'Tất cả thiết bị đang hoạt động bình thường.';

  @override
  String get systemWarningMessage =>
      'Đã phát hiện chỉ số bất thường. Hãy theo dõi hệ thống sát hơn.';

  @override
  String get systemDangerMessage =>
      'Phát hiện tình trạng nghiêm trọng. Kiểm tra khí gas, khói và nguy cơ cháy ngay.';

  @override
  String get location => 'Vị trí';

  @override
  String get status => 'Trạng thái';

  @override
  String get online => 'Trực tuyến';

  @override
  String get offline => 'Ngoại tuyến';

  @override
  String get lastUpdated => 'Cập nhật lần cuối';

  @override
  String get currentValue => 'Giá trị hiện tại';

  @override
  String get threshold => 'Ngưỡng cảnh báo';

  @override
  String get history => 'Lịch sử';

  @override
  String get deviceMode => 'Chế độ thiết bị';

  @override
  String get customThresholdLater => 'Ngưỡng tùy chỉnh sẽ được thêm sau';

  @override
  String get chartLater => 'Biểu đồ sẽ được thêm ở bước tiếp theo';

  @override
  String get activeOn => 'Hoạt động / BẬT';

  @override
  String get standbyOff => 'Chờ / TẮT';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'English';

  @override
  String get highGasDetected => 'Phát hiện khí gas cao';

  @override
  String get smokeRising => 'Khói đang tăng';

  @override
  String get gasExceeded => 'Nồng độ khí gas đã vượt ngưỡng an toàn.';

  @override
  String get smokeAbnormal => 'Chỉ số khói đang tăng bất thường.';

  @override
  String get tempSensor => 'Cảm biến nhiệt độ';

  @override
  String get gasSensor => 'Cảm biến khí gas';

  @override
  String get smokeSensor => 'Cảm biến khói';

  @override
  String get fan => 'Quạt thông gió';

  @override
  String get light => 'Đèn cảnh báo';

  @override
  String get speaker => 'Loa cảnh báo';

  @override
  String get factoryA => 'Khu nhà máy A';

  @override
  String get storageRoom => 'Kho chứa';

  @override
  String get hallwayB => 'Hành lang B';

  @override
  String get ceilingArea => 'Khu trần nhà';

  @override
  String get mainGate => 'Cổng chính';

  @override
  String get controlRoom => 'Phòng điều khiển';

  @override
  String get minAgo => 'phút trước';

  @override
  String get now => 'bây giờ';

  @override
  String get alertsControl => 'Control';

  @override
  String get chart => 'Chart';

  @override
  String get manualControlMode => 'Manual Control Mode';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get auto => 'AUTO';

  @override
  String get manual => 'MANUAL';

  @override
  String get mode => 'Mode';
}
