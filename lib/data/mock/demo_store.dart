import 'dart:convert';

import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/data/mock/seed_data.dart';
import 'package:legends_sports_club/data/models/activity_item.dart';
import 'package:legends_sports_club/data/models/announcement.dart';
import 'package:legends_sports_club/data/models/auction_log.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/models/auction_team.dart';
import 'package:legends_sports_club/data/models/auth_session.dart';
import 'package:legends_sports_club/data/models/club_settings.dart';
import 'package:legends_sports_club/data/models/demo_user.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/tournament.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory demo store backed by SharedPreferences (localStorage on web)
/// so interactive changes and demo sessions persist across refreshes and can be reset anytime.
class DemoStore {
  DemoStore._(
    this._prefs, {
    required this.members,
    required this.tournaments,
    required this.registrations,
    required this.auctionTeams,
    required this.auctionPlayers,
    required this.auctionLogs,
    required this.matches,
    required this.announcements,
    required this.activities,
    required this.demoUsers,
    required this.roleAuditLogs,
    required this.clubSettings,
    this.authSession,
  });

  final SharedPreferences? _prefs;

  List<Member> members;
  List<Tournament> tournaments;
  List<Registration> registrations;
  List<AuctionTeam> auctionTeams;
  List<AuctionPlayer> auctionPlayers;
  List<AuctionLog> auctionLogs;
  List<MatchItem> matches;
  List<Announcement> announcements;
  List<ActivityItem> activities;
  List<DemoUser> demoUsers;
  List<RoleAuditLog> roleAuditLogs;
  ClubSettings clubSettings;
  AuthSession? authSession;

  static Future<DemoStore> create() async {
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.localStorageKey);
      final rawSession = prefs.getString(AppConstants.authSessionStorageKey);
      AuthSession? restoredSession;
      if (rawSession != null && rawSession.isNotEmpty) {
        restoredSession = AuthSession.fromJson(
          jsonDecode(rawSession) as Map<String, dynamic>,
        );
      }

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return DemoStore._fromJson(
          decoded,
          prefs: prefs,
          authSession: restoredSession,
        );
      }

      final fresh = DemoStore.seeded(prefs: prefs);
      fresh.authSession = restoredSession;
      await fresh.persist();
      return fresh;
    } catch (_) {
      // Fall back to fresh seed data if storage is unavailable or invalid.
    }
    final fresh = DemoStore.seeded(prefs: prefs);
    await fresh.persist();
    return fresh;
  }

  factory DemoStore.seeded({SharedPreferences? prefs}) {
    final members = SeedData.buildMembers();
    return DemoStore._(
      prefs,
      members: members,
      tournaments: SeedData.buildTournaments(),
      registrations: SeedData.buildRegistrations(members),
      auctionTeams: SeedData.buildAuctionTeams(),
      auctionPlayers: SeedData.buildAuctionPlayers(),
      auctionLogs: SeedData.buildAuctionLogs(),
      matches: SeedData.buildMatches(),
      announcements: SeedData.buildAnnouncements(),
      activities: SeedData.buildActivities(),
      demoUsers: SeedData.buildDemoUsers(members),
      roleAuditLogs: SeedData.buildRoleAuditLogs(),
      clubSettings: SeedData.buildClubSettings(),
      authSession: null,
    );
  }

  factory DemoStore._fromJson(
    Map<String, dynamic> json, {
    SharedPreferences? prefs,
    AuthSession? authSession,
  }) {
    final members = (json['members'] as List<dynamic>)
        .map((e) => Member.fromJson(e as Map<String, dynamic>))
        .toList();

    final demoUsersRaw = json['demoUsers'] as List<dynamic>?;
    final roleAuditsRaw = json['roleAuditLogs'] as List<dynamic>?;
    final settingsRaw = json['clubSettings'] as Map<String, dynamic>?;

    return DemoStore._(
      prefs,
      members: members,
      tournaments: (json['tournaments'] as List<dynamic>)
          .map((e) => Tournament.fromJson(e as Map<String, dynamic>))
          .toList(),
      registrations: (json['registrations'] as List<dynamic>)
          .map((e) => Registration.fromJson(e as Map<String, dynamic>))
          .toList(),
      auctionTeams: (json['auctionTeams'] as List<dynamic>)
          .map((e) => AuctionTeam.fromJson(e as Map<String, dynamic>))
          .toList(),
      auctionPlayers: (json['auctionPlayers'] as List<dynamic>)
          .map((e) => AuctionPlayer.fromJson(e as Map<String, dynamic>))
          .toList(),
      auctionLogs: (json['auctionLogs'] as List<dynamic>)
          .map((e) => AuctionLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      matches: (json['matches'] as List<dynamic>)
          .map((e) => MatchItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      announcements: (json['announcements'] as List<dynamic>)
          .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
          .toList(),
      activities: (json['activities'] as List<dynamic>)
          .map((e) => ActivityItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      demoUsers: demoUsersRaw != null
          ? demoUsersRaw
              .map((e) => DemoUser.fromJson(e as Map<String, dynamic>))
              .toList()
          : SeedData.buildDemoUsers(members),
      roleAuditLogs: roleAuditsRaw != null
          ? roleAuditsRaw
              .map((e) => RoleAuditLog.fromJson(e as Map<String, dynamic>))
              .toList()
          : SeedData.buildRoleAuditLogs(),
      clubSettings: settingsRaw != null
          ? ClubSettings.fromJson(settingsRaw)
          : SeedData.buildClubSettings(),
      authSession: authSession,
    );
  }

  Map<String, dynamic> toJson() => {
        'members': members.map((e) => e.toJson()).toList(),
        'tournaments': tournaments.map((e) => e.toJson()).toList(),
        'registrations': registrations.map((e) => e.toJson()).toList(),
        'auctionTeams': auctionTeams.map((e) => e.toJson()).toList(),
        'auctionPlayers': auctionPlayers.map((e) => e.toJson()).toList(),
        'auctionLogs': auctionLogs.map((e) => e.toJson()).toList(),
        'matches': matches.map((e) => e.toJson()).toList(),
        'announcements': announcements.map((e) => e.toJson()).toList(),
        'activities': activities.map((e) => e.toJson()).toList(),
        'demoUsers': demoUsers.map((e) => e.toJson()).toList(),
        'roleAuditLogs': roleAuditLogs.map((e) => e.toJson()).toList(),
        'clubSettings': clubSettings.toJson(),
      };

  Future<void> persist() async {
    if (_prefs == null) return;
    try {
      await _prefs.setString(
        AppConstants.localStorageKey,
        jsonEncode(toJson()),
      );
      if (authSession != null) {
        await _prefs.setString(
          AppConstants.authSessionStorageKey,
          jsonEncode(authSession!.toJson()),
        );
      } else {
        await _prefs.remove(AppConstants.authSessionStorageKey);
      }
    } catch (_) {
      // Ignore persistence errors in restricted environments.
    }
  }

  Future<void> persistSession(AuthSession? session) async {
    authSession = session;
    if (_prefs == null) return;
    try {
      if (session != null) {
        await _prefs.setString(
          AppConstants.authSessionStorageKey,
          jsonEncode(session.toJson()),
        );
      } else {
        await _prefs.remove(AppConstants.authSessionStorageKey);
      }
    } catch (_) {
      // Ignore persistence errors in restricted environments.
    }
  }

  Future<void> resetToSeed() async {
    final fresh = DemoStore.seeded(prefs: _prefs);
    members = fresh.members;
    tournaments = fresh.tournaments;
    registrations = fresh.registrations;
    auctionTeams = fresh.auctionTeams;
    auctionPlayers = fresh.auctionPlayers;
    auctionLogs = fresh.auctionLogs;
    matches = fresh.matches;
    announcements = fresh.announcements;
    activities = fresh.activities;
    demoUsers = fresh.demoUsers;
    roleAuditLogs = fresh.roleAuditLogs;
    clubSettings = fresh.clubSettings;
    authSession = null;
    await persist();
  }

  void addActivity({
    required String title,
    required String description,
    required ActivityType type,
  }) {
    activities = [
      ActivityItem(
        id: 'act_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        description: description,
        type: type,
        timestamp: DateTime.now(),
      ),
      ...activities,
    ].take(25).toList();
  }
}
