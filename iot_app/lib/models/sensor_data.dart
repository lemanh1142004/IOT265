class SensorData {
  final double temperature;
  final double gas;
  final double smoke;
  final int activeAlerts;
  final double humidity;
  final bool fan;
  final bool buzzer;
  final bool ledRed;
  final bool manualMode;
  final bool isSafe;
  final double tempThreshold;
  final int gasThreshold;

  const SensorData({
    required this.temperature,
    required this.gas,
    required this.smoke,
    required this.activeAlerts,
    required this.humidity,
    required this.fan,
    required this.buzzer,
    required this.ledRed,
    required this.manualMode,
    required this.isSafe,
    required this.tempThreshold,
    required this.gasThreshold,
  });

factory SensorData.initial() {
  return const SensorData(
    temperature: 0,
    gas: 0,
    smoke: 0,
    activeAlerts: 0,
    humidity: 0,
    fan: false,
    buzzer: false,
    ledRed: false,
    manualMode: false,
    isSafe: true,
    tempThreshold: 35,
    gasThreshold: 1100,
  );
}

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      // 🔥 ĐÃ SỬA: Map đúng key 'temp' từ ESP32
      temperature: (json['temp'] ?? 0).toDouble(), 
      
      // Khớp key 'gas'
      gas: (json['gas'] ?? 0).toDouble(), 
      tempThreshold: (json['tempThreshold'] ?? 35).toDouble(),
      gasThreshold: json['gasThreshold'] ?? 1100,
      
      // ESP32 hiện không gửi 'smoke', tạm thời lấy giá trị từ 'gas' hoặc mặc định là 0
      smoke: (json['smoke'] ?? 0).toDouble(), 
      
      // Ép kiểu an toàn cho int
      activeAlerts: (json['activeAlerts'] ?? (json['isSafe'] == false ? 1 : 0)) as int, 
      
      // 🔥 ĐÃ SỬA: Map đúng key 'hum' từ ESP32
      humidity: (json['hum'] ?? 0).toDouble(), 
      
      fan: json['fan'] ?? false,
      buzzer: json['buzzer'] ?? false,
      ledRed: json['ledRed'] ?? false,
      manualMode: json['manualMode'] ?? false,
      isSafe: json['isSafe'] ?? true,
    );
  }
}