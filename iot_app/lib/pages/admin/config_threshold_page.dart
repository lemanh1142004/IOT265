import 'package:flutter/material.dart';
import '../../services/mqtt_service.dart';

class ConfigThresholdPage extends StatefulWidget {
  final String deviceId;

  const ConfigThresholdPage({
    super.key,
    required this.deviceId,
  });

  @override
  State<ConfigThresholdPage> createState() => _ConfigThresholdPageState();
}

class _ConfigThresholdPageState extends State<ConfigThresholdPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _tempController;
  late TextEditingController _gasController;

  final MqttService _mqttService = MqttService();

  bool _isLoading = false;
  bool _loadedOnce = false;

  double _currentTempThreshold = 0;
  int _currentGasThreshold = 0;

  @override
  void initState() {
    super.initState();

    _tempController = TextEditingController();
    _gasController = TextEditingController();

    _initMqtt();
  }

  Future<void> _initMqtt() async {
    await _mqttService.connect();

    _mqttService.sensorStream.listen((data) {
      if (!mounted) return;

      if (!_loadedOnce) {
        setState(() {
          _currentTempThreshold = data.tempThreshold;
          _currentGasThreshold = data.gasThreshold;

          _tempController.text = data.tempThreshold.toString();
          _gasController.text = data.gasThreshold.toString();

          _loadedOnce = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _tempController.dispose();
    _gasController.dispose();
    _mqttService.dispose();
    super.dispose();
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (!_mqttService.isConnected) {
        await _mqttService.connect();
      }

      final newTemp = double.parse(_tempController.text);
      final newGas = int.parse(_gasController.text);

      _mqttService.publishThreshold(
        deviceId: widget.deviceId,
        tempThreshold: newTemp,
        gasThreshold: newGas,
      );

      setState(() {
        _currentTempThreshold = newTemp;
        _currentGasThreshold = newGas;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật ngưỡng thành công'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi MQTT: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildCurrentThresholdCard() {
    return Card(
      color: Colors.orange.shade50,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Ngưỡng hiện tại từ ESP32",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Nhiệt độ: $_currentTempThreshold °C",
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              "Khí gas: $_currentGasThreshold ppm",
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTempInput() {
    return TextFormField(
      controller: _tempController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        labelText: 'Ngưỡng nhiệt độ mới (°C)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.thermostat, color: Colors.red),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Nhập nhiệt độ';
        if (double.tryParse(v) == null) return 'Sai định dạng';
        return null;
      },
    );
  }

  Widget _buildGasInput() {
    return TextFormField(
      controller: _gasController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Ngưỡng khí gas mới (ppm)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.gas_meter, color: Colors.blue),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Nhập gas';
        if (int.tryParse(v) == null) return 'Sai định dạng';
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "CẤU HÌNH NGƯỠNG - ${widget.deviceId}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Thiết lập giới hạn an toàn",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      "Thiết bị sẽ tự động cảnh báo khi vượt ngưỡng.",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildCurrentThresholdCard(),

                    const SizedBox(height: 20),

                    _buildTempInput(),

                    const SizedBox(height: 16),

                    _buildGasInput(),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveConfig,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade800,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "CẬP NHẬT NGƯỠNG",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}