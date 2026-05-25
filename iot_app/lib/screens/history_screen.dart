import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// 🔥 API service
import 'package:iot_app/services/api_service.dart';
import 'package:iot_app/l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> historyData = [];
  bool isLoading = true;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _loadHistory();

    // 🔥 POLLING mỗi 3 giây
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {
        _loadHistory();
      },
    );
  }

  Future<void> _loadHistory() async {
    try {
      final data = await ApiService.getHistory();

      if (!mounted) return;

      setState(() {
        historyData = data.reversed.toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Lỗi tải lịch sử: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1A1F26)
          : const Color(0xFFF6F8FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'Analytics History',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _loadHistory,

        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : historyData.isEmpty
                ? const Center(
                    child: Text("Không có dữ liệu lịch sử"),
                  )
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LEGEND
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF262A34)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceAround,
                            children: [
                              _buildLegendItem(
                                  Colors.orange,
                                  l10n.temperature),
                              _buildLegendItem(
                                  Colors.blue,
                                  'Humidity'),
                              _buildLegendItem(
                                  Colors.purple,
                                  l10n.gas),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Biểu đồ cảm biến (Auto update 3s)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // CHART
                        Container(
                          height: 320,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF262A34)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: LineChart(
                            LineChartData(
                              minY: 0,
                              gridData: const FlGridData(
                                  show: true,
                                  drawVerticalLine: false),
                              titlesData: const FlTitlesData(
                                rightTitles: AxisTitles(
                                    sideTitles:
                                        SideTitles(showTitles: false)),
                                topTitles: AxisTitles(
                                    sideTitles:
                                        SideTitles(showTitles: false)),
                              ),
                              borderData: FlBorderData(show: false),

                              lineBarsData: [
                                // TEMP
                                LineChartBarData(
                                  isCurved: true,
                                  color: Colors.orange,
                                  barWidth: 3,
                                  dotData:
                                      const FlDotData(show: false),
                                  spots: historyData
                                      .asMap()
                                      .entries
                                      .map((e) {
                                    final val =
                                        e.value['temperature'] ?? 0;
                                    return FlSpot(
                                      e.key.toDouble(),
                                      (val as num).toDouble(),
                                    );
                                  }).toList(),
                                ),

                                // HUMIDITY
                                LineChartBarData(
                                  isCurved: true,
                                  color: Colors.blue,
                                  barWidth: 3,
                                  dotData:
                                      const FlDotData(show: false),
                                  spots: historyData
                                      .asMap()
                                      .entries
                                      .map((e) {
                                    final val =
                                        e.value['humidity'] ?? 0;
                                    return FlSpot(
                                      e.key.toDouble(),
                                      (val as num).toDouble(),
                                    );
                                  }).toList(),
                                ),

                                // GAS
                                LineChartBarData(
                                  isCurved: true,
                                  color: Colors.purple,
                                  barWidth: 2,
                                  dotData:
                                      const FlDotData(show: false),
                                  spots: historyData
                                      .asMap()
                                      .entries
                                      .map((e) {
                                    final val = e.value['gas'] ?? 0;
                                    double gas =
                                        (val as num).toDouble();

                                    if (gas > 500) gas /= 10;

                                    return FlSpot(
                                      e.key.toDouble(),
                                      gas,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          '* Dữ liệu tự cập nhật mỗi 3 giây từ server',
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}