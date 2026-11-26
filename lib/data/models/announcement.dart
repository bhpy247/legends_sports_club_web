import 'package:legends_sports_club/data/models/sport_type.dart';

enum AnnouncementCategory {
  tournament('Tournament'),
  auction('Auction'),
  schedule('Match Schedule'),
  general('Club Notice');

  const AnnouncementCategory(this.label);
  final String label;

  static AnnouncementCategory fromName(String value) {
    return AnnouncementCategory.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => AnnouncementCategory.general,
    );
  }
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isPublished,
    required this.isPinned,
    required this.createdAt,
    required this.authorName,
    this.sport,
  });

  final String id;
  final String title;
  final String body;
  final AnnouncementCategory category;
  final SportType? sport;
  final bool isPublished;
  final bool isPinned;
  final DateTime createdAt;
  final String authorName;

  String toWhatsAppText() {
    final buffer = StringBuffer()
      ..writeln('*LEGENDS SPORTS CLUB*')
      ..writeln('*$title*')
      ..writeln('');
    if (sport != null) {
      buffer.writeln('Sport: ${sport!.label}');
    }
    buffer
      ..writeln(body)
      ..writeln('')
      ..writeln('— Posted by $authorName');
    return buffer.toString();
  }

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    AnnouncementCategory? category,
    SportType? sport,
    bool clearSport = false,
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    String? authorName,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      sport: clearSport ? null : (sport ?? this.sport),
      isPublished: isPublished ?? this.isPublished,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      authorName: authorName ?? this.authorName,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'sport': sport?.id,
        'isPublished': isPublished,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
        'authorName': authorName,
      };

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        category: AnnouncementCategory.fromName(json['category'] as String),
        sport: json['sport'] != null ? SportType.fromId(json['sport'] as String) : null,
        isPublished: json['isPublished'] as bool,
        isPinned: json['isPinned'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
        authorName: json['authorName'] as String,
      );
}
