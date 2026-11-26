import 'package:legends_sports_club/core/constants/app_constants.dart';

class ClubSettings {
  const ClubSettings({
    this.clubName = AppConstants.clubName,
    this.seasonLabel = 'Season 2026–27',
    this.allowGuestRegistrations = true,
    this.preventDuplicateRegistrations = true,
    this.enableWhatsAppBroadcasts = true,
    this.defaultTeamPurse = AppConstants.defaultTeamPurse,
  });

  final String clubName;
  final String seasonLabel;
  final bool allowGuestRegistrations;
  final bool preventDuplicateRegistrations;
  final bool enableWhatsAppBroadcasts;
  final int defaultTeamPurse;

  ClubSettings copyWith({
    String? clubName,
    String? seasonLabel,
    bool? allowGuestRegistrations,
    bool? preventDuplicateRegistrations,
    bool? enableWhatsAppBroadcasts,
    int? defaultTeamPurse,
  }) {
    return ClubSettings(
      clubName: clubName ?? this.clubName,
      seasonLabel: seasonLabel ?? this.seasonLabel,
      allowGuestRegistrations:
          allowGuestRegistrations ?? this.allowGuestRegistrations,
      preventDuplicateRegistrations:
          preventDuplicateRegistrations ?? this.preventDuplicateRegistrations,
      enableWhatsAppBroadcasts:
          enableWhatsAppBroadcasts ?? this.enableWhatsAppBroadcasts,
      defaultTeamPurse: defaultTeamPurse ?? this.defaultTeamPurse,
    );
  }

  Map<String, dynamic> toJson() => {
        'clubName': clubName,
        'seasonLabel': seasonLabel,
        'allowGuestRegistrations': allowGuestRegistrations,
        'preventDuplicateRegistrations': preventDuplicateRegistrations,
        'enableWhatsAppBroadcasts': enableWhatsAppBroadcasts,
        'defaultTeamPurse': defaultTeamPurse,
      };

  factory ClubSettings.fromJson(Map<String, dynamic> json) => ClubSettings(
        clubName: (json['clubName'] as String?) ?? AppConstants.clubName,
        seasonLabel: (json['seasonLabel'] as String?) ?? 'Season 2026–27',
        allowGuestRegistrations:
            (json['allowGuestRegistrations'] as bool?) ?? true,
        preventDuplicateRegistrations:
            (json['preventDuplicateRegistrations'] as bool?) ?? true,
        enableWhatsAppBroadcasts:
            (json['enableWhatsAppBroadcasts'] as bool?) ?? true,
        defaultTeamPurse:
            (json['defaultTeamPurse'] as int?) ?? AppConstants.defaultTeamPurse,
      );
}
