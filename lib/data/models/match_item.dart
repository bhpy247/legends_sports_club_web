import 'package:legends_sports_club/data/models/sport_type.dart';

enum MatchStatus {
  scheduled('Scheduled'),
  live('Live'),
  completed('Completed');

  const MatchStatus(this.label);
  final String label;

  static MatchStatus fromName(String value) {
    return MatchStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => MatchStatus.scheduled,
    );
  }
}

class MatchItem {
  const MatchItem({
    required this.id,
    required this.tournamentId,
    required this.sport,
    required this.roundName,
    required this.teamAName,
    required this.teamBName,
    required this.scoreA,
    required this.scoreB,
    required this.status,
    required this.scheduledAt,
    required this.venue,
    this.winnerName,
    this.resultSummary,
  });

  final String id;
  final String tournamentId;
  final SportType sport;
  final String roundName;
  final String teamAName;
  final String teamBName;
  final String scoreA;
  final String scoreB;
  final MatchStatus status;
  final String? winnerName;
  final String? resultSummary;
  final DateTime scheduledAt;
  final String venue;

  MatchItem copyWith({
    String? id,
    String? tournamentId,
    SportType? sport,
    String? roundName,
    String? teamAName,
    String? teamBName,
    String? scoreA,
    String? scoreB,
    MatchStatus? status,
    String? winnerName,
    bool clearWinner = false,
    String? resultSummary,
    bool clearSummary = false,
    DateTime? scheduledAt,
    String? venue,
  }) {
    return MatchItem(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      sport: sport ?? this.sport,
      roundName: roundName ?? this.roundName,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      status: status ?? this.status,
      winnerName: clearWinner ? null : (winnerName ?? this.winnerName),
      resultSummary: clearSummary ? null : (resultSummary ?? this.resultSummary),
      scheduledAt: scheduledAt ?? this.scheduledAt,
      venue: venue ?? this.venue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tournamentId': tournamentId,
        'sport': sport.id,
        'roundName': roundName,
        'teamAName': teamAName,
        'teamBName': teamBName,
        'scoreA': scoreA,
        'scoreB': scoreB,
        'status': status.name,
        'winnerName': winnerName,
        'resultSummary': resultSummary,
        'scheduledAt': scheduledAt.toIso8601String(),
        'venue': venue,
      };

  factory MatchItem.fromJson(Map<String, dynamic> json) => MatchItem(
        id: json['id'] as String,
        tournamentId: json['tournamentId'] as String,
        sport: SportType.fromId(json['sport'] as String),
        roundName: json['roundName'] as String,
        teamAName: json['teamAName'] as String,
        teamBName: json['teamBName'] as String,
        scoreA: json['scoreA'] as String,
        scoreB: json['scoreB'] as String,
        status: MatchStatus.fromName(json['status'] as String),
        winnerName: json['winnerName'] as String?,
        resultSummary: json['resultSummary'] as String?,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        venue: json['venue'] as String,
      );
}
