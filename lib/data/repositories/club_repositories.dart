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
import 'package:legends_sports_club/data/models/user_role.dart';

/// Repository interfaces enabling a clean swap from mock data & simulated auth
/// to Supabase Auth and PostgreSQL repositories in future phases.
abstract class AuthRepository {
  Future<AuthSession?> getCurrentSession();
  Future<AuthSession> loginWithUserId(String userId);
  Future<AuthSession> loginWithCredentials({
    required String identifier,
    required String passcode,
  });
  Future<void> logout();
}

abstract class UserManagementRepository {
  Future<List<DemoUser>> getUsers();
  Future<List<RoleAuditLog>> getRoleAuditLogs();
  Future<DemoUser> updateUserRole({
    required String userId,
    required UserRole newRole,
    required String actorName,
  });
  Future<DemoUser> toggleUserActive({
    required String userId,
    required String actorName,
  });
  Future<DemoUser> linkUserToMember({
    required String userId,
    required String? memberId,
    required String actorName,
  });
}

abstract class ClubSettingsRepository {
  Future<ClubSettings> getSettings();
  Future<ClubSettings> updateSettings(ClubSettings settings);
}

abstract class TournamentRepository {
  Future<List<Tournament>> getTournaments();
  Future<Tournament> createTournament(Tournament tournament);
  Future<Tournament> updateTournament(Tournament tournament);
  Future<Tournament> togglePublished(String tournamentId);
  Future<Tournament> toggleRegistrationOpen(String tournamentId);
}

abstract class RegistrationRepository {
  Future<List<Registration>> getRegistrations({
    String? tournamentId,
    String? memberId,
  });
  Future<Registration> submitRegistration(Registration registration);
  Future<Registration> updateRegistrationStatus({
    required String registrationId,
    required RegistrationStatus status,
    PaymentStatus? paymentStatus,
  });
  Future<Registration> linkRegistrationToMember({
    required String registrationId,
    required String memberId,
  });
}

abstract class MemberRepository {
  Future<List<Member>> getMembers({bool includeGuests = false});
  Future<Member?> getMemberById(String memberId);
  Future<Member> updateMemberProfile({
    required String memberId,
    required String fullName,
    required String email,
    required String phone,
    required String playingPreference,
    required String avatarPreset,
  });
}

abstract class AuctionRepository {
  Future<List<AuctionPlayer>> getPlayers();
  Future<List<AuctionLog>> getLogs();
  Future<void> recordSale({
    required String playerId,
    required String teamId,
    required int salePrice,
    String? note,
  });
  Future<void> markUnsold({
    required String playerId,
    String? note,
  });
  Future<void> returnToPool(String playerId);
}

abstract class TeamRepository {
  Future<List<AuctionTeam>> getTeams();
}

abstract class MatchRepository {
  Future<List<MatchItem>> getMatches();
  Future<MatchItem> updateMatchResult({
    required String matchId,
    required String scoreA,
    required String scoreB,
    required MatchStatus status,
    String? winnerName,
    String? resultSummary,
  });
}

abstract class AnnouncementRepository {
  Future<List<Announcement>> getAnnouncements();
  Future<Announcement> createAnnouncement(Announcement announcement);
  Future<Announcement> togglePublished(String announcementId);
}

abstract class ActivityRepository {
  Future<List<ActivityItem>> getRecentActivities();
}

abstract class DemoControlRepository {
  Future<void> resetDemoData();
}
