import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/mqtt_service.dart';
import '../models/sensor_data.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() =>
      _AnalyticsScreenState();
}

class _AnalyticsScreenState
    extends State<AnalyticsScreen> {
  final MqttService mqttService = MqttService();

  List<SensorData> sensorDataList = [];

  double currentTemp = 0;
  double currentGas = 0;

  bool connected = false;

  @override
  void initState() {
    super.initState();

    connectRealtime();
  }

  Future<void> connectRealtime() async {
    await mqttService.connect();

    setState(() {
      connected = true;
    });

    mqttService.sensorStream.listen((sensor) {
      if (!mounted) return;

      setState(() {
        currentTemp = sensor.temperature;
        currentGas = sensor.gas.toDouble();

        sensorDataList.add(sensor);

        // Giữ tối đa 20 điểm biểu đồ
        if (sensorDataList.length > 20) {
          sensorDataList.removeAt(0);
        }
      });
    });
  }

  List<FlSpot> getTempSpots() {
    List<FlSpot> spots = [];

    for (int i = 0;
        i < sensorDataList.length;
        i++) {
      spots.add(
        FlSpot(
          i.toDouble(),
          sensorDataList[i].temperature,
        ),
      );
    }

    return spots;
  }

  List<FlSpot> getGasSpots() {
    List<FlSpot> spots = [];

    for (int i = 0;
        i < sensorDataList.length;
        i++) {
      spots.add(
        FlSpot(
          i.toDouble(),
          sensorDataList[i].gas.toDouble(),
        ),
      );
    }

    return spots;
  }

  Color getStatusColor() {
    if (currentTemp > 50 || currentGas > 300) {
      return Colors.red;
    }

    if (currentTemp > 40 || currentGas > 200) {
      return Colors.orange;
    }

    return Colors.green;
  }

  String getStatusText() {
    if (currentTemp > 50 || currentGas > 300) {
      return "NGUY HIỂM";
    }

    if (currentTemp > 40 || currentGas > 200) {
      return "CẢNH BÁO";
    }

    return "AN TOÀN";
  }

  @override
  void dispose() {
    mqttService.dispose();
    super.dispose();
  }

  Widget buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 38,
              color: color,
            ),

            const SizedBox(height: 12),

            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildChart({
    required String title,
    required List<FlSpot> spots,
    required Color color,
  }) {
    return Container(
      height: 260,
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,

                gridData:
                    FlGridData(show: true),

                borderData:
                    FlBorderData(show: false),

                titlesData:
                    FlTitlesData(show: false),

                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 4,

                    belowBarData:
                        BarAreaData(
                      show: true,
                      color:
                          color.withOpacity(0.2),
                    ),

                    dotData: FlDotData(
                      show: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xfff1f5f9),

      appBar: AppBar(
        title: const Text(
          "Realtime Analytics",
        ),
        backgroundColor:
            const Color(0xff1e293b),
        foregroundColor: Colors.white,
      ),

    body: SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: Column(
                children: [
                  // STATUS CARD
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(
                            22),
                    decoration: BoxDecoration(
                      color: getStatusColor(),
                      borderRadius:
                          BorderRadius
                              .circular(22),
                    ),
                    child: Column(
                      children: [
                        Container(
  width: double.infinity,
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: connected
        ? Colors.green
        : Colors.orange,
    borderRadius: BorderRadius.circular(16),
  ),
  child: Row(
    mainAxisAlignment:
        MainAxisAlignment.center,
    children: [
      Icon(
        connected
            ? Icons.wifi
            : Icons.wifi_off,
        color: Colors.white,
      ),

      const SizedBox(width: 10),

      Text(
        connected
            ? "MQTT Đã kết nối"
            : "Đang chờ dữ liệu realtime...",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
),

const SizedBox(height: 20),
                        const Icon(
                          Icons.warning,
                          color: Colors.white,
                          size: 50,
                        ),

                        const SizedBox(
                            height: 12),

                        Text(
                          getStatusText(),
                          style:
                              const TextStyle(
                            color:
                                Colors.white,
                            fontSize: 28,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // INFO CARD
                  Row(
                    children: [
                      buildInfoCard(
                        title: "Nhiệt độ",
                        value:
                            "${currentTemp.toStringAsFixed(1)}°C",
                        icon:
                            Icons.thermostat,
                        color: Colors.red,
                      ),

                      const SizedBox(width: 16),

                      buildInfoCard(
                        title: "Khí gas",
                        value:
                            "${currentGas.toStringAsFixed(0)} ppm",
                        icon: Icons.cloud,
                        color: Colors.orange,
                      ),
                    ],
                  ),

                  // TEMP CHART
                  buildChart(
                    title:
                        "Biểu đồ nhiệt độ",
                    spots: getTempSpots(),
                    color: Colors.red,
                  ),

                  // GAS CHART
                  buildChart(
                    title:
                        "Biểu đồ khí gas",
                    spots: getGasSpots(),
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
    );
  }
}