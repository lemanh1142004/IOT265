import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iot_app/l10n/app_localizations.dart';
import 'package:iot_app/main.dart';
import 'package:iot_app/models/alert.dart';
import 'package:iot_app/models/sensor_data.dart';
import 'package:iot_app/screens/alert_screen.dart';
import 'package:iot_app/services/mqtt_service.dart';
import 'package:iot_app/widgets/control_card.dart';
import 'package:iot_app/widgets/sensor_card.dart';
import 'package:iot_app/widgets/status_banner.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MqttService _mqttService = MqttService();
  StreamSubscription<SensorData>? _sensorSubscription;

  SensorData sensorData = SensorData.initial();

  bool fanOn = false;
  bool lightOn = false;
  bool speakerOn = false;
  bool manualMode = false;

  @override
  void initState() {
    super.initState();
    _initMqtt();
  }

  Future<void> _initMqtt() async {
    await _mqttService.connect();
    if (mounted) setState(() {});

    _sensorSubscription = _mqttService.sensorStream.listen((data) {
      if (mounted) {
        setState(() {
          sensorData = data;
          fanOn = data.fan;
          lightOn = data.ledRed;
          speakerOn = data.buzzer;
          manualMode = data.manualMode;
        });
      }
    });
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    _mqttService.dispose();
    super.dispose();
  }

  void _sendControl() {
    _mqttService.publishControl(
      manualMode: manualMode,
      fan: fanOn,
      buzzer: speakerOn,
      ledRed: lightOn,
    );
  }

  String get systemStatus {
    if (!sensorData.isSafe || sensorData.activeAlerts >= 2) return 'danger';
    if (sensorData.activeAlerts == 1) return 'warning';
    return 'safe';
  }

  Color get statusColor {
    if (systemStatus == 'danger') return Colors.redAccent;
    if (systemStatus == 'warning') return Colors.orangeAccent;
    return Colors.teal;
  }

  String _systemMessage(AppLocalizations l10n) {
    switch (systemStatus) {
      case 'danger':
        return l10n.systemDangerMessage;
      case 'warning':
        return l10n.systemWarningMessage;
      default:
        return l10n.systemSafeMessage;
    }
  }

  String _translateStatus(AppLocalizations l10n, String status) {
    switch (status.toLowerCase()) {
      case 'safe':
        return l10n.safe;
      case 'warning':
        return l10n.warning;
      case 'danger':
        return l10n.danger;
      default:
        return status;
    }
  }

  List<AlertModel> _buildAlerts(AppLocalizations l10n) {
    final alerts = <AlertModel>[];
    if (sensorData.gas >= 1100) {
      alerts.add(AlertModel(
        id: 'a1',
        title: l10n.highGasDetected,
        location: l10n.storageRoom,
        level: 'danger',
        time: 'Now',
        description: l10n.gasExceeded,
      ));
    }
    if (sensorData.temperature >= 32) {
      alerts.add(AlertModel(
        id: 'a2',
        title: l10n.smokeRising,
        location: l10n.hallwayB,
        level: 'warning',
        time: 'Now',
        description: l10n.smokeAbnormal,
      ));
    }
    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final alerts = _buildAlerts(l10n);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1F26) : const Color(0xFFF6F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          l10n.dashboardTitle,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.black54.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: PopupMenuButton<String>(
              icon: Icon(Icons.translate_rounded, color: isDark ? Colors.white : Colors.black87),
              onSelected: (value) {
                MyApp.setLocale(context, Locale(value));
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'vi', child: Text(l10n.vietnamese)),
                PopupMenuItem(value: 'en', child: Text(l10n.english)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.black54.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.notifications_none_rounded, color: isDark ? Colors.white : Colors.black87),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AlertScreen(alerts: alerts)),
                    );
                  },
                ),
              ),
              if (alerts.isNotEmpty)
                Positioned(
                  top: 10,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      '${alerts.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _initMqtt(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Banner Trạng thái Hệ thống (Đã sửa lỗi bọc lề để chống tràn chữ)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4), // Thêm đệm nhẹ tránh sát viền ô
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [statusColor, statusColor.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                // Bọc thêm mềm mại bảo vệ nội dung bên trong
                child: IntrinsicHeight(
                  child: StatusBanner(
                    status: _translateStatus(l10n, systemStatus),
                    message: _systemMessage(l10n),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Thanh kết nối (Connection Status Bar)
              Row(
                children: [
                  Expanded(
                    child: _buildStatusChip(
                      icon: Icons.wifi_tethering_rounded,
                      label: _mqttService.isConnected ? 'MQTT: Connected' : 'MQTT: Disconnected',
                      color: _mqttService.isConnected ? Colors.green : Colors.red,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatusChip(
                      icon: manualMode ? Icons.pan_tool_rounded : Icons.autorenew_rounded,
                      label: manualMode ? 'Mode: MANUAL' : 'Mode: AUTO',
                      color: manualMode ? Colors.orange : Colors.blue,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildSectionHeader(l10n.liveSensorData),
              const SizedBox(height: 12),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  SensorCard(
                    title: l10n.temperature,
                    value: sensorData.temperature.toStringAsFixed(1),
                    unit: '°C',
                    icon: Icons.thermostat_rounded,
                    color: Colors.orange,
                  ),
                  SensorCard(
                    title: 'Humidity',
                    value: sensorData.humidity.toStringAsFixed(1),
                    unit: '%',
                    icon: Icons.water_drop_rounded,
                    color: Colors.blue,
                  ),
                  SensorCard(
                    title: l10n.gas,
                    value: sensorData.gas.toStringAsFixed(0),
                    unit: 'ppm',
                    icon: Icons.wb_cloudy_rounded,
                    color: Colors.purple,
                  ),
                  SensorCard(
                    title: l10n.activeAlerts,
                    value: sensorData.activeAlerts.toString(),
                    unit: 'Alerts',
                    icon: Icons.gpp_maybe_rounded,
                    color: Colors.redAccent,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              _buildSectionHeader(l10n.emergencyControls),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF262A34) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
                ),
                child: SwitchListTile(
                  activeColor: Colors.tealAccent,
                  activeTrackColor: Colors.teal,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: const Text('Manual Control Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Bật để ra lệnh trực tiếp từ App'),
                  value: manualMode,
                  onChanged: (value) {
                    setState(() {
                      manualMode = value;
                    });
                    _sendControl();
                  },
                ),
              ),
              const SizedBox(height: 12),

              ControlCard(
                title: l10n.ventilationFan,
                subtitle: fanOn ? l10n.running : l10n.stopped,
                icon: Icons.toys_rounded,
                isOn: fanOn,
                onChanged: (value) {
                  setState(() {
                    fanOn = value;
                    manualMode = true;
                  });
                  _sendControl();
                },
              ),
              const SizedBox(height: 12),
              ControlCard(
                title: l10n.warningLight,
                subtitle: lightOn ? l10n.activated : l10n.disabled,
                icon: Icons.lightbulb_rounded,
                isOn: lightOn,
                onChanged: (value) {
                  setState(() {
                    lightOn = value;
                    manualMode = true;
                  });
                  _sendControl();
                },
              ),
              const SizedBox(height: 12),
              ControlCard(
                title: l10n.alarmSpeaker,
                subtitle: speakerOn ? l10n.activated : l10n.disabled,
                icon: Icons.volume_up_rounded,
                isOn: speakerOn,
                onChanged: (value) {
                  setState(() {
                    speakerOn = value;
                    manualMode = true;
                  });
                  _sendControl();
                },
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
    );
  }

  // ✨ Đã cấu hình thêm Expanded + Flexible bên trong tránh tràn chữ ở hàng kết nối
  Widget _buildStatusChip({required IconData icon, required String label, required Color color, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262A34) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis, // Nếu chữ quá dài tự động tạo dấu "..."
            ),
          ),
        ],
      ),
    );
  }
}