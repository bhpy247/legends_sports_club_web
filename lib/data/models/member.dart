import 'package:legends_sports_club/data/models/sport_type.dart';

enum MembershipTier {
  annual('Annual'),
  lifetime('Lifetime'),
  weekend('Weekend'),
  youth('Youth');

  const MembershipTier(this.label);
  final String label;

  static MembershipTier fromName(String value) {
    return MembershipTier.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => MembershipTier.annual,
    );
  }
}

enum SkillLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  competitive('Competitive'),
  pro('Club Pro');

  const SkillLevel(this.label);
  final String label;

  static SkillLevel fromName(String value) {
    return SkillLevel.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => SkillLevel.intermediate,
    );
  }
}

class Member {
  const Member({
    required this.id,
    required this.memberCode,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.ageGroup,
    required this.membershipTier,
    required this.isActive,
    required this.primarySport,
    required this.secondarySports,
    required this.skillLevel,
    required this.joinedDate,
    required this.tournamentsPlayed,
    required this.matchesWon,
    required this.area,
    required this.pastTournaments,
    this.isGuestProfile = false,
    this.playingPreference,
    this.avatarPreset = 'navy',
  });

  final String id;
  final String memberCode;
  final String fullName;
  final String phone;
  final String email;
  final String ageGroup;
  final MembershipTier membershipTier;
  final bool isActive;
  final SportType primarySport;
  final List<SportType> secondarySports;
  final SkillLevel skillLevel;
  final DateTime joinedDate;
  final int tournamentsPlayed;
  final int matchesWon;
  final String area;
  final List<String> pastTournaments;
  final bool isGuestProfile;
  final String? playingPreference;
  final String avatarPreset;

  String get effectivePlayingPreference =>
      playingPreference ?? primarySport.defaultPreferences.first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'L';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Member copyWith({
    String? id,
    String? memberCode,
    String? fullName,
    String? phone,
    String? email,
    String? ageGroup,
    MembershipTier? membershipTier,
    bool? isActive,
    SportType? primarySport,
    List<SportType>? secondarySports,
    SkillLevel? skillLevel,
    DateTime? joinedDate,
    int? tournamentsPlayed,
    int? matchesWon,
    String? area,
    List<String>? pastTournaments,
    bool? isGuestProfile,
    String? playingPreference,
    String? avatarPreset,
  }) {
    return Member(
      id: id ?? this.id,
      memberCode: memberCode ?? this.memberCode,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      ageGroup: ageGroup ?? this.ageGroup,
      membershipTier: membershipTier ?? this.membershipTier,
      isActive: isActive ?? this.isActive,
      primarySport: primarySport ?? this.primarySport,
      secondarySports: secondarySports ?? this.secondarySports,
      skillLevel: skillLevel ?? this.skillLevel,
      joinedDate: joinedDate ?? this.joinedDate,
      tournamentsPlayed: tournamentsPlayed ?? this.tournamentsPlayed,
      matchesWon: matchesWon ?? this.matchesWon,
      area: area ?? this.area,
      pastTournaments: pastTournaments ?? this.pastTournaments,
      isGuestProfile: isGuestProfile ?? this.isGuestProfile,
      playingPreference: playingPreference ?? this.playingPreference,
      avatarPreset: avatarPreset ?? this.avatarPreset,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberCode': memberCode,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'ageGroup': ageGroup,
        'membershipTier': membershipTier.name,
        'isActive': isActive,
        'primarySport': primarySport.id,
        'secondarySports': secondarySports.map((s) => s.id).toList(),
        'skillLevel': skillLevel.name,
        'joinedDate': joinedDate.toIso8601String(),
        'tournamentsPlayed': tournamentsPlayed,
        'matchesWon': matchesWon,
        'area': area,
        'pastTournaments': pastTournaments,
        'isGuestProfile': isGuestProfile,
        'playingPreference': playingPreference,
        'avatarPreset': avatarPreset,
      };

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        id: json['id'] as String,
        memberCode: json['memberCode'] as String,
        fullName: json['fullName'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        ageGroup: json['ageGroup'] as String,
        membershipTier: MembershipTier.fromName(json['membershipTier'] as String),
        isActive: json['isActive'] as bool,
        primarySport: SportType.fromId(json['primarySport'] as String),
        secondarySports: (json['secondarySports'] as List<dynamic>)
            .map((e) => SportType.fromId(e as String))
            .toList(),
        skillLevel: SkillLevel.fromName(json['skillLevel'] as String),
        joinedDate: DateTime.parse(json['joinedDate'] as String),
        tournamentsPlayed: json['tournamentsPlayed'] as int,
        matchesWon: json['matchesWon'] as int,
        area: json['area'] as String,
        pastTournaments: (json['pastTournaments'] as List<dynamic>)
            .map((e) => e as String)
            .toList(),
        isGuestProfile: (json['isGuestProfile'] as bool?) ?? false,
        playingPreference: json['playingPreference'] as String?,
        avatarPreset: (json['avatarPreset'] as String?) ?? 'navy',
      );
}
