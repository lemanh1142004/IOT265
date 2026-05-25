enum DeviceType {
  temperature,
  gas,
  smoke,
  fan,
  warningLight,
  speaker,
}

class Device {
  final String id;
  final String name;
  final DeviceType type;
  final String location;
  final bool isOnline;
  final String status;
  final double value;
  final String unit;
  final bool isOn;
  final String lastUpdated;

  const Device({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.isOnline,
    required this.status,
    required this.value,
    required this.unit,
    required this.isOn,
    required this.lastUpdated,
  });
}