import 'package:flutter/material.dart';
import 'package:iot_app/l10n/app_localizations.dart';
import 'package:iot_app/models/device.dart';

class DeviceDetailScreen extends StatelessWidget {
  final Device device;

  const DeviceDetailScreen({
    super.key,
    required this.device,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'safe':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'danger':
        return Colors.red;
      default:
        return Colors.blueGrey;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _statusColor(device.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(device.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('${l10n.location}: ${device.location}'),
                  Text('${l10n.status}: ${_translateStatus(l10n, device.status).toUpperCase()}'),
                  Text('${l10n.online}: ${device.isOnline ? l10n.yes : l10n.no}'),
                  Text('${l10n.lastUpdated}: ${device.lastUpdated}'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _infoCard(
              title: l10n.currentValue,
              content: '${device.value} ${device.unit}',
              icon: Icons.analytics,
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: l10n.threshold,
              content: l10n.customThresholdLater,
              icon: Icons.tune,
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: l10n.history,
              content: l10n.chartLater,
              icon: Icons.show_chart,
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: l10n.deviceMode,
              content: device.isOn ? l10n.activeOn : l10n.standbyOff,
              icon: Icons.settings_remote,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.red.withValues(alpha: 0.1),
            child: Icon(icon, color: Colors.red),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}