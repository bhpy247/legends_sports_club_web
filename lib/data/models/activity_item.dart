enum ActivityType {
  registration,
  tournament,
  auction,
  match,
  announcement,
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.timestamp,
  });

  final String id;
  final String title;
  final String description;
  final ActivityType type;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        type: ActivityType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ActivityType.tournament,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
