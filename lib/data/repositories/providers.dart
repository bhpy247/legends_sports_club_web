import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/data/mock/demo_store.dart';
import 'package:legends_sports_club/data/mock/mock_club_repositories.dart';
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
import 'package:legends_sports_club/data/repositories/club_repositories.dart';

/// Overridden at bootstrap in main() with the initialized DemoStore.
final demoStoreProvider = Provider<DemoStore>((ref) {
  throw UnimplementedError('demoStoreProvider must be overridden in ProviderScope');
});

// Repository interface providers
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(ref.watch(demoStoreProvider)),
);

final userManagementRepositoryProvider = Provider<UserManagementRepository>(
  (ref) => MockUserManagementRepository(ref.watch(demoStoreProvider)),
);

final clubSettingsRepositoryProvider = Provider<ClubSettingsRepository>(
  (ref) => MockClubSettingsRepository(ref.watch(demoStoreProvider)),
);

final tournamentRepositoryProvider = Provider<TournamentRepository>(
  (ref) => MockTournamentRepository(ref.watch(demoStoreProvider)),
);

final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => MockRegistrationRepository(ref.watch(demoStoreProvider)),
);

final memberRepositoryProvider = Provider<MemberRepository>(
  (ref) => MockMemberRepository(ref.watch(demoStoreProvider)),
);

final auctionRepositoryProvider = Provider<AuctionRepository>(
  (ref) => MockAuctionRepository(ref.watch(demoStoreProvider)),
);

final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => MockTeamRepository(ref.watch(demoStoreProvider)),
);

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => MockMatchRepository(ref.watch(demoStoreProvider)),
);

final announcementRepositoryProvider = Provider<AnnouncementRepository>(
  (ref) => MockAnnouncementRepository(ref.watch(demoStoreProvider)),
);

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => MockActivityRepository(ref.watch(demoStoreProvider)),
);

final demoControlRepositoryProvider = Provider<DemoControlRepository>(
  (ref) => MockDemoControlRepository(ref.watch(demoStoreProvider)),
);

// Authentication & User state

class AuthState {
  const AuthState({this.session, this.user});

  final AuthSession? session;
  final DemoUser? user;

  bool get isAuthenticated => session != null && user != null;
  UserRole? get role => user?.role ?? session?.role;
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final store = ref.watch(demoStoreProvider);
    final session = store.authSession;
    if (session == null) return const AuthState();
    final user = store.demoUsers.cast<DemoUser?>().firstWhere(
          (u) => u?.id == session.userId && (u?.isActive ?? false),
          orElse: () => null,
        );
    if (user == null) return const AuthState();
    return AuthState(
      session: AuthSession(
        userId: user.id,
        role: user.role,
        loggedInAt: session.loggedInAt,
      ),
      user: user,
    );
  }

  Future<AuthState> loginAsUser(String userId) async {
    final session = await ref.read(authRepositoryProvider).loginWithUserId(userId);
    final users = await ref.read(userManagementRepositoryProvider).getUsers();
    final user = users.firstWhere((u) => u.id == session.userId);
    state = AuthState(session: session, user: user);
    return state;
  }

  Future<AuthState> loginWithCredentials({
    required String identifier,
    required String passcode,
  }) async {
    final session = await ref
        .read(authRepositoryProvider)
        .loginWithCredentials(identifier: identifier, passcode: passcode);
    final users = await ref.read(userManagementRepositoryProvider).getUsers();
    final user = users.firstWhere((u) => u.id == session.userId);
    state = AuthState(session: session, user: user);
    return state;
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }

  void syncFromUsers(List<DemoUser> users) {
    final currentId = state.user?.id;
    if (currentId == null) return;
    final updated = users.cast<DemoUser?>().firstWhere(
          (u) => u?.id == currentId,
          orElse: () => null,
        );
    if (updated == null || !updated.isActive) {
      state = const AuthState();
      return;
    }
    state = AuthState(
      session: AuthSession(
        userId: updated.id,
        role: updated.role,
        loggedInAt: state.session?.loggedInAt ?? DateTime.now(),
      ),
      user: updated,
    );
  }
}

final authStateProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class DemoUsersNotifier extends AsyncNotifier<List<DemoUser>> {
  @override
  Future<List<DemoUser>> build() {
    return ref.watch(userManagementRepositoryProvider).getUsers();
  }

  Future<void> updateUserRole({
    required String userId,
    required UserRole newRole,
    required String actorName,
  }) async {
    await ref.read(userManagementRepositoryProvider).updateUserRole(
          userId: userId,
          newRole: newRole,
          actorName: actorName,
        );
    final refreshed = await ref.read(userManagementRepositoryProvider).getUsers();
    ref.read(authStateProvider.notifier).syncFromUsers(refreshed);
    ref.invalidateSelf();
    ref.invalidate(roleAuditLogsProvider);
    ref.invalidate(activitiesProvider);
  }

  Future<void> toggleUserActive({
    required String userId,
    required String actorName,
  }) async {
    await ref.read(userManagementRepositoryProvider).toggleUserActive(
          userId: userId,
          actorName: actorName,
        );
    final refreshed = await ref.read(userManagementRepositoryProvider).getUsers();
    ref.read(authStateProvider.notifier).syncFromUsers(refreshed);
    ref.invalidateSelf();
    ref.invalidate(roleAuditLogsProvider);
  }

  Future<void> linkUserToMember({
    required String userId,
    required String? memberId,
    required String actorName,
  }) async {
    await ref.read(userManagementRepositoryProvider).linkUserToMember(
          userId: userId,
          memberId: memberId,
          actorName: actorName,
        );
    final refreshed = await ref.read(userManagementRepositoryProvider).getUsers();
    ref.read(authStateProvider.notifier).syncFromUsers(refreshed);
    ref.invalidateSelf();
    ref.invalidate(roleAuditLogsProvider);
  }
}

final demoUsersProvider =
    AsyncNotifierProvider<DemoUsersNotifier, List<DemoUser>>(
  DemoUsersNotifier.new,
);

final roleAuditLogsProvider = FutureProvider<List<RoleAuditLog>>((ref) {
  return ref.watch(userManagementRepositoryProvider).getRoleAuditLogs();
});

class ClubSettingsNotifier extends AsyncNotifier<ClubSettings> {
  @override
  Future<ClubSettings> build() {
    return ref.watch(clubSettingsRepositoryProvider).getSettings();
  }

  Future<void> updateSettings(ClubSettings settings) async {
    await ref.read(clubSettingsRepositoryProvider).updateSettings(settings);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }
}

final clubSettingsProvider =
    AsyncNotifierProvider<ClubSettingsNotifier, ClubSettings>(
  ClubSettingsNotifier.new,
);

// Feature Notifiers

class TournamentsNotifier extends AsyncNotifier<List<Tournament>> {
  @override
  Future<List<Tournament>> build() {
    return ref.watch(tournamentRepositoryProvider).getTournaments();
  }

  Future<void> createTournament(Tournament tournament) async {
    await ref.read(tournamentRepositoryProvider).createTournament(tournament);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }

  Future<void> updateTournament(Tournament tournament) async {
    await ref.read(tournamentRepositoryProvider).updateTournament(tournament);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }

  Future<void> togglePublished(String id) async {
    await ref.read(tournamentRepositoryProvider).togglePublished(id);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }

  Future<void> toggleRegistrationOpen(String id) async {
    await ref.read(tournamentRepositoryProvider).toggleRegistrationOpen(id);
    ref.invalidateSelf();
  }
}

final tournamentsProvider =
    AsyncNotifierProvider<TournamentsNotifier, List<Tournament>>(
  TournamentsNotifier.new,
);

class RegistrationsNotifier extends AsyncNotifier<List<Registration>> {
  @override
  Future<List<Registration>> build() {
    return ref.watch(registrationRepositoryProvider).getRegistrations();
  }

  Future<Registration> submitRegistration(Registration registration) async {
    final saved = await ref
        .read(registrationRepositoryProvider)
        .submitRegistration(registration);
    ref.invalidateSelf();
    ref.invalidate(allPersonsProvider);
    ref.invalidate(activitiesProvider);
    return saved;
  }

  Future<void> updateStatus({
    required String registrationId,
    required RegistrationStatus status,
    PaymentStatus? paymentStatus,
  }) async {
    await ref.read(registrationRepositoryProvider).updateRegistrationStatus(
          registrationId: registrationId,
          status: status,
          paymentStatus: paymentStatus,
        );
    ref.invalidateSelf();
  }

  Future<void> linkGuestToMember({
    required String registrationId,
    required String memberId,
  }) async {
    await ref.read(registrationRepositoryProvider).linkRegistrationToMember(
          registrationId: registrationId,
          memberId: memberId,
        );
    ref.invalidateSelf();
    ref.invalidate(allPersonsProvider);
    ref.invalidate(activitiesProvider);
  }
}

final registrationsProvider =
    AsyncNotifierProvider<RegistrationsNotifier, List<Registration>>(
  RegistrationsNotifier.new,
);

class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() {
    return ref.watch(memberRepositoryProvider).getMembers(includeGuests: false);
  }

  Future<Member> updateProfile({
    required String memberId,
    required String fullName,
    required String email,
    required String phone,
    required String playingPreference,
    required String avatarPreset,
  }) async {
    final updated = await ref.read(memberRepositoryProvider).updateMemberProfile(
          memberId: memberId,
          fullName: fullName,
          email: email,
          phone: phone,
          playingPreference: playingPreference,
          avatarPreset: avatarPreset,
        );
    ref.invalidateSelf();
    ref.invalidate(allPersonsProvider);
    ref.invalidate(demoUsersProvider);
    ref.invalidate(registrationsProvider);
    ref.invalidate(activitiesProvider);
    final users = await ref.read(userManagementRepositoryProvider).getUsers();
    ref.read(authStateProvider.notifier).syncFromUsers(users);
    return updated;
  }
}

final membersProvider = AsyncNotifierProvider<MembersNotifier, List<Member>>(
  MembersNotifier.new,
);

final allPersonsProvider = FutureProvider<List<Member>>((ref) {
  return ref.watch(memberRepositoryProvider).getMembers(includeGuests: true);
});

/// Currently logged-in player's linked Member profile (null if not a player or unlinked).
final currentPlayerMemberProvider = Provider<Member?>((ref) {
  final auth = ref.watch(authStateProvider);
  final memberId = auth.user?.memberId;
  if (memberId == null) return null;
  final members = ref.watch(allPersonsProvider).value ??
      ref.watch(membersProvider).value ??
      const <Member>[];
  return members.cast<Member?>().firstWhere(
        (m) => m?.id == memberId,
        orElse: () => null,
      );
});

/// Registrations belonging strictly to the currently logged-in player's person ID.
final currentPlayerRegistrationsProvider = Provider<List<Registration>>((ref) {
  final auth = ref.watch(authStateProvider);
  final memberId = auth.user?.memberId;
  if (memberId == null) return const [];
  final allRegs = ref.watch(registrationsProvider).value ?? const [];
  return allRegs.where((r) => r.memberId == memberId).toList();
});

class AuctionPlayersNotifier extends AsyncNotifier<List<AuctionPlayer>> {
  @override
  Future<List<AuctionPlayer>> build() {
    return ref.watch(auctionRepositoryProvider).getPlayers();
  }

  Future<void> recordSale({
    required String playerId,
    required String teamId,
    required int salePrice,
    String? note,
  }) async {
    await ref.read(auctionRepositoryProvider).recordSale(
          playerId: playerId,
          teamId: teamId,
          salePrice: salePrice,
          note: note,
        );
    ref.invalidateSelf();
    ref.invalidate(auctionLogsProvider);
    ref.invalidate(activitiesProvider);
  }

  Future<void> markUnsold({required String playerId, String? note}) async {
    await ref
        .read(auctionRepositoryProvider)
        .markUnsold(playerId: playerId, note: note);
    ref.invalidateSelf();
    ref.invalidate(auctionLogsProvider);
    ref.invalidate(activitiesProvider);
  }

  Future<void> returnToPool(String playerId) async {
    await ref.read(auctionRepositoryProvider).returnToPool(playerId);
    ref.invalidateSelf();
    ref.invalidate(auctionLogsProvider);
  }
}

final auctionPlayersProvider =
    AsyncNotifierProvider<AuctionPlayersNotifier, List<AuctionPlayer>>(
  AuctionPlayersNotifier.new,
);

final auctionLogsProvider = FutureProvider<List<AuctionLog>>((ref) {
  return ref.watch(auctionRepositoryProvider).getLogs();
});

final auctionTeamsProvider = FutureProvider<List<AuctionTeam>>((ref) {
  return ref.watch(teamRepositoryProvider).getTeams();
});

class MatchesNotifier extends AsyncNotifier<List<MatchItem>> {
  @override
  Future<List<MatchItem>> build() {
    return ref.watch(matchRepositoryProvider).getMatches();
  }

  Future<void> updateResult({
    required String matchId,
    required String scoreA,
    required String scoreB,
    required MatchStatus status,
    String? winnerName,
    String? resultSummary,
  }) async {
    await ref.read(matchRepositoryProvider).updateMatchResult(
          matchId: matchId,
          scoreA: scoreA,
          scoreB: scoreB,
          status: status,
          winnerName: winnerName,
          resultSummary: resultSummary,
        );
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }
}

final matchesProvider =
    AsyncNotifierProvider<MatchesNotifier, List<MatchItem>>(
  MatchesNotifier.new,
);

class AnnouncementsNotifier extends AsyncNotifier<List<Announcement>> {
  @override
  Future<List<Announcement>> build() {
    return ref.watch(announcementRepositoryProvider).getAnnouncements();
  }

  Future<void> createAnnouncement(Announcement announcement) async {
    await ref.read(announcementRepositoryProvider).createAnnouncement(announcement);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }

  Future<void> togglePublished(String id) async {
    await ref.read(announcementRepositoryProvider).togglePublished(id);
    ref.invalidateSelf();
    ref.invalidate(activitiesProvider);
  }
}

final announcementsProvider =
    AsyncNotifierProvider<AnnouncementsNotifier, List<Announcement>>(
  AnnouncementsNotifier.new,
);

final activitiesProvider = FutureProvider<List<ActivityItem>>((ref) {
  return ref.watch(activityRepositoryProvider).getRecentActivities();
});

/// Derived helper: team summary combining AuctionTeam with live squad & purse calculations.
class TeamBudgetSummary {
  const TeamBudgetSummary({
    required this.team,
    required this.squad,
    required this.spentAmount,
    required this.remainingPurse,
  });

  final AuctionTeam team;
  final List<AuctionPlayer> squad;
  final int spentAmount;
  final int remainingPurse;

  double get purseUsedRatio =>
      team.totalPurse == 0 ? 0 : spentAmount / team.totalPurse;
}

final teamSummariesProvider = Provider<AsyncValue<List<TeamBudgetSummary>>>((ref) {
  final teamsAsync = ref.watch(auctionTeamsProvider);
  final playersAsync = ref.watch(auctionPlayersProvider);

  if (teamsAsync.isLoading || playersAsync.isLoading) {
    return const AsyncValue.loading();
  }
  if (teamsAsync.hasError) {
    return AsyncValue.error(teamsAsync.error!, teamsAsync.stackTrace!);
  }
  if (playersAsync.hasError) {
    return AsyncValue.error(playersAsync.error!, playersAsync.stackTrace!);
  }

  final teams = teamsAsync.value ?? const [];
  final players = playersAsync.value ?? const [];

  final summaries = teams.map((team) {
    final squad = players
        .where((p) => p.teamId == team.id && p.status == AuctionPlayerStatus.sold)
        .toList();
    final spent = squad.fold<int>(0, (sum, p) => sum + (p.soldPrice ?? 0));
    return TeamBudgetSummary(
      team: team,
      squad: squad,
      spentAmount: spent,
      remainingPurse: team.totalPurse - spent,
    );
  }).toList();

  return AsyncValue.data(summaries);
});

/// Derived registration count map keyed by tournamentId.
final tournamentRegistrationCountsProvider = Provider<Map<String, int>>((ref) {
  final regs = ref.watch(registrationsProvider).value ?? const [];
  final map = <String, int>{};
  for (final r in regs) {
    if (r.status != RegistrationStatus.cancelled) {
      map[r.tournamentId] = (map[r.tournamentId] ?? 0) + 1;
    }
  }
  return map;
});

/// Resets all demo data (including users & active session) back to seed state.
Future<void> resetAllDemoData(WidgetRef ref) async {
  await ref.read(demoControlRepositoryProvider).resetDemoData();
  ref.invalidate(authStateProvider);
  ref.invalidate(demoUsersProvider);
  ref.invalidate(roleAuditLogsProvider);
  ref.invalidate(clubSettingsProvider);
  ref.invalidate(membersProvider);
  ref.invalidate(allPersonsProvider);
  ref.invalidate(tournamentsProvider);
  ref.invalidate(registrationsProvider);
  ref.invalidate(auctionTeamsProvider);
  ref.invalidate(auctionPlayersProvider);
  ref.invalidate(auctionLogsProvider);
  ref.invalidate(matchesProvider);
  ref.invalidate(announcementsProvider);
  ref.invalidate(activitiesProvider);
}
