import 'package:flutter/material.dart';
import 'package:iot_app/models/device.dart';
import 'package:iot_app/screens/device_detail_screen.dart';
import 'package:iot_app/widgets/device_card.dart';

class DeviceListScreen extends StatelessWidget {
  final List<Device> devices;

  const DeviceListScreen({
    super.key,
    required this.devices,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Devices'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: devices.length,
        itemBuilder: (context, index) {
          final device = devices[index];
          return DeviceCard(
            device: device,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeviceDetailScreen(device: device),
                ),
              );
            },
          );
        },
      ),
    );
  }
}