import 'package:legends_sports_club/data/models/sport_type.dart';

enum TournamentStatus {
  upcoming('Upcoming'),
  registrationOpen('Registration Open'),
  ongoing('In Progress'),
  completed('Completed');

  const TournamentStatus(this.label);
  final String label;

  static TournamentStatus fromName(String value) {
    return TournamentStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => TournamentStatus.upcoming,
    );
  }
}

class Tournament {
  const Tournament({
    required this.id,
    required this.title,
    required this.sport,
    required this.description,
    required this.venue,
    required this.startDate,
    required this.endDate,
    required this.registrationDeadline,
    required this.status,
    required this.isPublished,
    required this.registrationOpen,
    required this.maxParticipants,
    required this.entryFee,
    required this.format,
    required this.prizePool,
    this.hasAuction = false,
  });

  final String id;
  final String title;
  final SportType sport;
  final String description;
  final String venue;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime registrationDeadline;
  final TournamentStatus status;
  final bool isPublished;
  final bool registrationOpen;
  final int maxParticipants;
  final int entryFee;
  final String format;
  final String prizePool;
  final bool hasAuction;

  Tournament copyWith({
    String? id,
    String? title,
    SportType? sport,
    String? description,
    String? venue,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? registrationDeadline,
    TournamentStatus? status,
    bool? isPublished,
    bool? registrationOpen,
    int? maxParticipants,
    int? entryFee,
    String? format,
    String? prizePool,
    bool? hasAuction,
  }) {
    return Tournament(
      id: id ?? this.id,
      title: title ?? this.title,
      sport: sport ?? this.sport,
      description: description ?? this.description,
      venue: venue ?? this.venue,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      registrationDeadline: registrationDeadline ?? this.registrationDeadline,
      status: status ?? this.status,
      isPublished: isPublished ?? this.isPublished,
      registrationOpen: registrationOpen ?? this.registrationOpen,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      entryFee: entryFee ?? this.entryFee,
      format: format ?? this.format,
      prizePool: prizePool ?? this.prizePool,
      hasAuction: hasAuction ?? this.hasAuction,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'sport': sport.id,
        'description': description,
        'venue': venue,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'registrationDeadline': registrationDeadline.toIso8601String(),
        'status': status.name,
        'isPublished': isPublished,
        'registrationOpen': registrationOpen,
        'maxParticipants': maxParticipants,
        'entryFee': entryFee,
        'format': format,
        'prizePool': prizePool,
        'hasAuction': hasAuction,
      };

  factory Tournament.fromJson(Map<String, dynamic> json) => Tournament(
        id: json['id'] as String,
        title: json['title'] as String,
        sport: SportType.fromId(json['sport'] as String),
        description: json['description'] as String,
        venue: json['venue'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        registrationDeadline: DateTime.parse(json['registrationDeadline'] as String),
        status: TournamentStatus.fromName(json['status'] as String),
        isPublished: json['isPublished'] as bool,
        registrationOpen: json['registrationOpen'] as bool,
        maxParticipants: json['maxParticipants'] as int,
        entryFee: json['entryFee'] as int,
        format: json['format'] as String,
        prizePool: json['prizePool'] as String,
        hasAuction: (json['hasAuction'] as bool?) ?? false,
      );
}
