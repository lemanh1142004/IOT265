import 'dart:async';//dùng để realtime , và dùng stream
import 'dart:convert';
import 'dart:io';// bảo mật
import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../config/mqtt_config.dart';// dùng để lấy dữ liệu trong file mqtt_config.dart
import '../models/sensor_data.dart';

class MqttService {
  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>?
      _updatesSubscription;

  final StreamController<SensorData> _sensorController =
      StreamController<SensorData>.broadcast();

  Stream<SensorData> get sensorStream => _sensorController.stream;

  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  Future<void> connect() async {
    final clientId =
        'flutter_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';

    print('BROKER: ${MqttConfig.broker}');
    print('PORT: ${MqttConfig.port}');
    print('USER: ${MqttConfig.username}');
    print('CLIENT ID: $clientId');

    _client = MqttServerClient(MqttConfig.broker, clientId);

    _client!.port = MqttConfig.port;
    _client!.logging(on: true);
    _client!.secure = true;
    _client!.securityContext = SecurityContext.defaultContext;
    _client!.onBadCertificate = (dynamic certificate) {
      print('Bad certificate: $certificate');
      return true;
    };
    _client!.keepAlivePeriod = 20;
    _client!.autoReconnect = true;
    _client!.resubscribeOnAutoReconnect = true;
    _client!.setProtocolV311();

    _client!.onConnected = () {
      print('MQTT connected');
      _client!.subscribe(MqttConfig.telemetryTopic, MqttQos.atLeastOnce);
    };

    _client!.onDisconnected = () {
      print('MQTT disconnected');
      print('Status: ${_client!.connectionStatus}');
    };

    _client!.onSubscribed = (String topic) {
      print('Subscribed to topic: $topic');
    };

    _client!.onSubscribeFail = (String topic) {
      print('Failed to subscribe to topic: $topic');
    };

    _client!.pongCallback = () {
      print('Ping response received');
    };

    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(MqttConfig.username, MqttConfig.password)
        .startClean();

    _client!.connectionMessage = connMess;

    try {
      await _client!.connect();

      print('Connection status: ${_client!.connectionStatus}');

      if (_client!.connectionStatus?.state != MqttConnectionState.connected) {
        print('MQTT connect failed');
        _client!.disconnect();
        return;
      }

      print('MQTT connected OK');

      await _updatesSubscription?.cancel();
      _updatesSubscription = _client!.updates!.listen(
        (List<MqttReceivedMessage<MqttMessage>> events) {
          final recMess = events.first.payload as MqttPublishMessage;
          final payload = MqttPublishPayload.bytesToStringAsString(
            recMess.payload.message,
          );

          print('MQTT payload: $payload');

          try {
            final jsonMap = jsonDecode(payload) as Map<String, dynamic>;
            final sensorData = SensorData.fromJson(jsonMap);
            _sensorController.add(sensorData);
          } catch (e) {
            print('Parse MQTT payload error: $e');
          }
        },
        onError: (error) {
          print('MQTT updates stream error: $error');
        },
      );
    } catch (e) {
      print('MQTT connect error: $e');
      _client!.disconnect();
    }
  }
// ✨ THÊM HÀM NÀY: Bắn thẳng cấu hình ngưỡng bảo mật trực tiếp xuống ESP32
  void publishThreshold({
    required String deviceId,
    required double tempThreshold,
    required int gasThreshold,
  }) {
    if (!isConnected) {
      print('🚨 MQTT chưa kết nối, không thể bắn cấu hình ngưỡng!');
      return;
    }

    // 1. Tạo Topic khớp chuẩn với logic IF bên ESP32 của bạn: "iot/config/esp32_01"
final String topic = 'firealarm/$deviceId/control';
    // 2. Đóng gói chuỗi JSON đúng định dạng ArduinoJson trên mạch đang chờ parse
    final String payloadString = jsonEncode({
      'tempThreshold': tempThreshold,
      'gasThreshold': gasThreshold,
    });

    final builder = MqttClientPayloadBuilder();
    builder.addString(payloadString);

    // 3. Publish trực tiếp từ Client hiện tại
    _client!.publishMessage(
      topic,
      MqttQos.atLeastOnce,
      builder.payload!,
    );

    print('🚀 Đã bắn thẳng cấu hình ngưỡng xuống Topic [$topic]: $payloadString');
  }
  void publishControl({
    required bool manualMode,
    required bool fan,
    required bool buzzer,
    required bool ledRed,
  }) {
    if (!isConnected) {
      print('MQTT is not connected, cannot publish control message');
      return;
    }

    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode({
      'manualMode': manualMode,
      'fan': fan,
      'buzzer': buzzer,
      'ledRed': ledRed,
    }));

    _client!.publishMessage(
      MqttConfig.controlTopic,
      MqttQos.atLeastOnce,
      builder.payload!,
    );

    print('Published control message');
  }

  void disconnect() {
    _updatesSubscription?.cancel();
    _updatesSubscription = null;
    _client?.disconnect();
  }

  void dispose() {
    disconnect();
    _sensorController.close();
  }
}