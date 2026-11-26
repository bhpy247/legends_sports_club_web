enum PlayerRole {
  batsman('Batsman'),
  bowler('Bowler'),
  allRounder('All-Rounder'),
  wicketkeeper('Wicketkeeper');

  const PlayerRole(this.label);
  final String label;

  static PlayerRole fromName(String value) {
    return PlayerRole.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => PlayerRole.allRounder,
    );
  }
}

enum AuctionPlayerStatus {
  available('In Pool'),
  sold('Sold'),
  unsold('Unsold');

  const AuctionPlayerStatus(this.label);
  final String label;

  static AuctionPlayerStatus fromName(String value) {
    return AuctionPlayerStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => AuctionPlayerStatus.available,
    );
  }
}

class AuctionPlayer {
  const AuctionPlayer({
    required this.id,
    required this.name,
    required this.role,
    required this.battingStyle,
    required this.bowlingStyle,
    required this.age,
    required this.isClubMember,
    required this.basePrice,
    required this.status,
    required this.rating,
    this.soldPrice,
    this.teamId,
  });

  final String id;
  final String name;
  final PlayerRole role;
  final String battingStyle;
  final String bowlingStyle;
  final int age;
  final bool isClubMember;
  final int basePrice;
  final int? soldPrice;
  final String? teamId;
  final AuctionPlayerStatus status;
  final double rating;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AuctionPlayer copyWith({
    String? id,
    String? name,
    PlayerRole? role,
    String? battingStyle,
    String? bowlingStyle,
    int? age,
    bool? isClubMember,
    int? basePrice,
    int? soldPrice,
    bool clearSoldPrice = false,
    String? teamId,
    bool clearTeamId = false,
    AuctionPlayerStatus? status,
    double? rating,
  }) {
    return AuctionPlayer(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      battingStyle: battingStyle ?? this.battingStyle,
      bowlingStyle: bowlingStyle ?? this.bowlingStyle,
      age: age ?? this.age,
      isClubMember: isClubMember ?? this.isClubMember,
      basePrice: basePrice ?? this.basePrice,
      soldPrice: clearSoldPrice ? null : (soldPrice ?? this.soldPrice),
      teamId: clearTeamId ? null : (teamId ?? this.teamId),
      status: status ?? this.status,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'battingStyle': battingStyle,
        'bowlingStyle': bowlingStyle,
        'age': age,
        'isClubMember': isClubMember,
        'basePrice': basePrice,
        'soldPrice': soldPrice,
        'teamId': teamId,
        'status': status.name,
        'rating': rating,
      };

  factory AuctionPlayer.fromJson(Map<String, dynamic> json) => AuctionPlayer(
        id: json['id'] as String,
        name: json['name'] as String,
        role: PlayerRole.fromName(json['role'] as String),
        battingStyle: json['battingStyle'] as String,
        bowlingStyle: json['bowlingStyle'] as String,
        age: json['age'] as int,
        isClubMember: json['isClubMember'] as bool,
        basePrice: json['basePrice'] as int,
        soldPrice: json['soldPrice'] as int?,
        teamId: json['teamId'] as String?,
        status: AuctionPlayerStatus.fromName(json['status'] as String),
        rating: (json['rating'] as num).toDouble(),
      );
}
