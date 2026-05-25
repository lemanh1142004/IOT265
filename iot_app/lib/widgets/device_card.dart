import 'package:flutter/material.dart';
import 'package:iot_app/l10n/app_localizations.dart';
import 'package:iot_app/models/device.dart';

class DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback onTap;

  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
  });

  IconData _getIcon(DeviceType type) {
    switch (type) {
      case DeviceType.temperature:
        return Icons.thermostat;
      case DeviceType.gas:
        return Icons.cloud;
      case DeviceType.smoke:
        return Icons.air;
      case DeviceType.fan:
        return Icons.toys;
      case DeviceType.warningLight:
        return Icons.warning_rounded;
      case DeviceType.speaker:
        return Icons.volume_up;
    }
  }

  Color _getColor(DeviceType type) {
    switch (type) {
      case DeviceType.temperature:
        return Colors.deepOrange;
      case DeviceType.gas:
        return Colors.purple;
      case DeviceType.smoke:
        return Colors.blueGrey;
      case DeviceType.fan:
        return Colors.blue;
      case DeviceType.warningLight:
        return Colors.amber.shade700;
      case DeviceType.speaker:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _getColor(device.type);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(_getIcon(device.type), color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    device.location,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${device.value} ${device.unit}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: device.isOnline
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.grey.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    device.isOnline ? l10n.online : l10n.offline,
                    style: TextStyle(
                      color: device.isOnline ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}