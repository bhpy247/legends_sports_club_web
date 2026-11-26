/// Application-wide constants for the Legends Sports Club interactive demo.
class AppConstants {
  const AppConstants._();

  static const String clubName = 'Legends Sports Club';
  static const String clubShortName = 'LSC';
  static const String clubTagline = 'Community Athletics • Tournaments • Player Auctions';
  static const String demoBadgeLabel = 'DEMO MODE';
  static const String demoDisclaimer =
      'Local interactive preview • Sample data stored locally in your browser (not synced to a server)';
  static const String localStorageKey = 'lsc_demo_store_v1_2';
  static const String authSessionStorageKey = 'lsc_demo_auth_session_v1';

  static const int defaultTeamPurse = 100000;
  static const int minTeamSquadTarget = 4;
  static const int maxTeamSquadLimit = 9;
  static const int bidStepAmount = 1000;
}
