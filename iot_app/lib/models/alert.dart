class AlertModel {
  final String id;
  final String title;
  final String location;
  final String level;
  final String time;
  final String description;

  const AlertModel({
    required this.id,
    required this.title,
    required this.location,
    required this.level,
    required this.time,
    required this.description,
  });
}