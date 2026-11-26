import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/data/mock/demo_store.dart';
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

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._store);
  final DemoStore _store;

  @override
  Future<AuthSession?> getCurrentSession() async {
    final session = _store.authSession;
    if (session == null) return null;
    final user = _store.demoUsers.cast<DemoUser?>().firstWhere(
          (u) => u?.id == session.userId,
          orElse: () => null,
        );
    if (user == null || !user.isActive) {
      await _store.persistSession(null);
      return null;
    }
    // Always reflect latest role if updated by admin
    if (session.role != user.role) {
      final synced = AuthSession(
        userId: user.id,
        role: user.role,
        loggedInAt: session.loggedInAt,
      );
      await _store.persistSession(synced);
      return synced;
    }
    return session;
  }

  @override
  Future<AuthSession> loginWithUserId(String userId) async {
    final user = _store.demoUsers.firstWhere(
      (u) => u.id == userId,
      orElse: () => throw StateError('Demo account not found.'),
    );
    if (!user.isActive) {
      throw StateError(
        'This demo account (${user.displayName}) is currently deactivated.',
      );
    }
    final session = AuthSession(
      userId: user.id,
      role: user.role,
      loggedInAt: DateTime.now(),
    );
    await _store.persistSession(session);
    return session;
  }

  @override
  Future<AuthSession> loginWithCredentials({
    required String identifier,
    required String passcode,
  }) async {
    final q = identifier.trim().toLowerCase();
    final user = _store.demoUsers.cast<DemoUser?>().firstWhere(
          (u) =>
              u != null &&
              (u.email.toLowerCase() == q || u.username.toLowerCase() == q),
          orElse: () => null,
        );
    if (user == null || user.demoPasscode != passcode.trim()) {
      throw StateError('Invalid demo email/username or demo passcode.');
    }
    if (!user.isActive) {
      throw StateError('This demo account has been deactivated by an Admin.');
    }
    final session = AuthSession(
      userId: user.id,
      role: user.role,
      loggedInAt: DateTime.now(),
    );
    await _store.persistSession(session);
    return session;
  }

  @override
  Future<void> logout() async {
    await _store.persistSession(null);
  }
}

class MockUserManagementRepository implements UserManagementRepository {
  MockUserManagementRepository(this._store);
  final DemoStore _store;

  int _activeAdminCount({String? excludingUserId}) {
    return _store.demoUsers
        .where((u) =>
            u.id != excludingUserId &&
            u.isActive &&
            u.role == UserRole.admin)
        .length;
  }

  @override
  Future<List<DemoUser>> getUsers() async {
    return List.unmodifiable(_store.demoUsers);
  }

  @override
  Future<List<RoleAuditLog>> getRoleAuditLogs() async {
    return List.unmodifiable(_store.roleAuditLogs);
  }

  @override
  Future<DemoUser> updateUserRole({
    required String userId,
    required UserRole newRole,
    required String actorName,
  }) async {
    final existing = _store.demoUsers.firstWhere(
      (u) => u.id == userId,
      orElse: () => throw StateError('User account not found.'),
    );

    if (existing.role == UserRole.admin &&
        newRole != UserRole.admin &&
        _activeAdminCount(excludingUserId: userId) == 0) {
      throw StateError(
        'Cannot change role: at least one active Admin account is required.',
      );
    }

    final updated = existing.copyWith(role: newRole);
    _store.demoUsers = _store.demoUsers
        .map((u) => u.id == userId ? updated : u)
        .toList();

    _store.roleAuditLogs = [
      RoleAuditLog(
        id: 'raudit_${DateTime.now().microsecondsSinceEpoch}',
        targetUserId: updated.id,
        targetUserName: updated.displayName,
        previousRole: existing.role,
        newRole: newRole,
        actionSummary:
            'Changed role from ${existing.role.label} to ${newRole.label}',
        changedBy: actorName,
        timestamp: DateTime.now(),
      ),
      ..._store.roleAuditLogs,
    ];

    if (_store.authSession?.userId == userId) {
      _store.authSession = AuthSession(
        userId: updated.id,
        role: newRole,
        loggedInAt: _store.authSession!.loggedInAt,
      );
    }

    _store.addActivity(
      title: 'Role Updated: ${updated.displayName}',
      description: 'Changed from ${existing.role.label} to ${newRole.label}.',
      type: ActivityType.announcement,
    );
    await _store.persist();
    return updated;
  }

  @override
  Future<DemoUser> toggleUserActive({
    required String userId,
    required String actorName,
  }) async {
    final existing = _store.demoUsers.firstWhere(
      (u) => u.id == userId,
      orElse: () => throw StateError('User account not found.'),
    );

    if (existing.isActive &&
        existing.role == UserRole.admin &&
        _activeAdminCount(excludingUserId: userId) == 0) {
      throw StateError(
        'Cannot deactivate the last active Admin account.',
      );
    }

    final updated = existing.copyWith(isActive: !existing.isActive);
    _store.demoUsers = _store.demoUsers
        .map((u) => u.id == userId ? updated : u)
        .toList();

    _store.roleAuditLogs = [
      RoleAuditLog(
        id: 'raudit_${DateTime.now().microsecondsSinceEpoch}',
        targetUserId: updated.id,
        targetUserName: updated.displayName,
        previousRole: existing.role,
        newRole: existing.role,
        actionSummary: updated.isActive
            ? 'Reactivated demo account'
            : 'Deactivated demo account',
        changedBy: actorName,
        timestamp: DateTime.now(),
      ),
      ..._store.roleAuditLogs,
    ];

    if (!updated.isActive && _store.authSession?.userId == userId) {
      _store.authSession = null;
    }

    await _store.persist();
    return updated;
  }

  @override
  Future<DemoUser> linkUserToMember({
    required String userId,
    required String? memberId,
    required String actorName,
  }) async {
    final existing = _store.demoUsers.firstWhere(
      (u) => u.id == userId,
      orElse: () => throw StateError('User account not found.'),
    );

    Member? linkedMember;
    if (memberId != null) {
      linkedMember = _store.members.firstWhere(
        (m) => m.id == memberId,
        orElse: () => throw StateError('Member record not found.'),
      );
    }

    final updated = existing.copyWith(
      memberId: memberId,
      clearMemberId: memberId == null,
    );
    _store.demoUsers = _store.demoUsers
        .map((u) => u.id == userId ? updated : u)
        .toList();

    _store.roleAuditLogs = [
      RoleAuditLog(
        id: 'raudit_${DateTime.now().microsecondsSinceEpoch}',
        targetUserId: updated.id,
        targetUserName: updated.displayName,
        previousRole: existing.role,
        newRole: existing.role,
        actionSummary: linkedMember != null
            ? 'Linked account to ${linkedMember.memberCode} (${linkedMember.fullName})'
            : 'Unlinked member profile from account',
        changedBy: actorName,
        timestamp: DateTime.now(),
      ),
      ..._store.roleAuditLogs,
    ];

    await _store.persist();
    return updated;
  }
}

class MockClubSettingsRepository implements ClubSettingsRepository {
  MockClubSettingsRepository(this._store);
  final DemoStore _store;

  @override
  Future<ClubSettings> getSettings() async => _store.clubSettings;

  @override
  Future<ClubSettings> updateSettings(ClubSettings settings) async {
    _store.clubSettings = settings;
    _store.addActivity(
      title: 'Club Settings Updated',
      description: 'Saved club configuration for ${settings.seasonLabel}.',
      type: ActivityType.tournament,
    );
    await _store.persist();
    return settings;
  }
}

class MockTournamentRepository implements TournamentRepository {
  MockTournamentRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<Tournament>> getTournaments() async {
    return List.unmodifiable(_store.tournaments);
  }

  @override
  Future<Tournament> createTournament(Tournament tournament) async {
    _store.tournaments = [tournament, ..._store.tournaments];
    _store.addActivity(
      title: 'Tournament Created',
      description: '${tournament.title} (${tournament.sport.label}) added.',
      type: ActivityType.tournament,
    );
    await _store.persist();
    return tournament;
  }

  @override
  Future<Tournament> updateTournament(Tournament tournament) async {
    _store.tournaments = _store.tournaments
        .map((t) => t.id == tournament.id ? tournament : t)
        .toList();
    _store.addActivity(
      title: 'Tournament Updated',
      description: 'Updated details for ${tournament.title}.',
      type: ActivityType.tournament,
    );
    await _store.persist();
    return tournament;
  }

  @override
  Future<Tournament> togglePublished(String tournamentId) async {
    late Tournament updated;
    _store.tournaments = _store.tournaments.map((t) {
      if (t.id == tournamentId) {
        updated = t.copyWith(isPublished: !t.isPublished);
        return updated;
      }
      return t;
    }).toList();
    _store.addActivity(
      title: updated.isPublished ? 'Tournament Published' : 'Tournament Unpublished',
      description:
          '${updated.title} is now ${updated.isPublished ? "visible" : "hidden"}.',
      type: ActivityType.tournament,
    );
    await _store.persist();
    return updated;
  }

  @override
  Future<Tournament> toggleRegistrationOpen(String tournamentId) async {
    late Tournament updated;
    _store.tournaments = _store.tournaments.map((t) {
      if (t.id == tournamentId) {
        updated = t.copyWith(registrationOpen: !t.registrationOpen);
        return updated;
      }
      return t;
    }).toList();
    await _store.persist();
    return updated;
  }
}

class MockRegistrationRepository implements RegistrationRepository {
  MockRegistrationRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<Registration>> getRegistrations({
    String? tournamentId,
    String? memberId,
  }) async {
    final list = _store.registrations.where((r) {
      if (tournamentId != null && r.tournamentId != tournamentId) return false;
      if (memberId != null && r.memberId != memberId) return false;
      return true;
    }).toList();
    return List.unmodifiable(list);
  }

  @override
  Future<Registration> submitRegistration(Registration registration) async {
    final tournament = _store.tournaments.firstWhere(
      (t) => t.id == registration.tournamentId,
      orElse: () => throw StateError('Tournament not found.'),
    );

    if (!tournament.registrationOpen) {
      throw StateError(
          'Registrations are currently closed for ${tournament.title}.');
    }

    if (registration.participantType == ParticipantType.guest &&
        !_store.clubSettings.allowGuestRegistrations) {
      throw StateError('Guest registrations are currently paused by Club Admin.');
    }

    final currentCount = _store.registrations
        .where((r) =>
            r.tournamentId == registration.tournamentId &&
            r.status != RegistrationStatus.cancelled)
        .length;

    if (currentCount >= tournament.maxParticipants) {
      throw StateError(
          'Tournament capacity (${tournament.maxParticipants}) is full.');
    }

    // Prevent duplicate active registration for linked person/member ID
    if (_store.clubSettings.preventDuplicateRegistrations &&
        registration.memberId != null) {
      final hasDuplicate = _store.registrations.any(
        (r) =>
            r.tournamentId == registration.tournamentId &&
            r.memberId == registration.memberId &&
            r.status != RegistrationStatus.cancelled,
      );
      if (hasDuplicate) {
        throw StateError(
          'You are already registered for ${tournament.title}. Duplicate registrations are not allowed.',
        );
      }
    }

    // For public guest registration, always create a dedicated guest person record
    // and never auto-link to an existing member solely by phone number.
    var savedReg = registration;
    if (registration.participantType == ParticipantType.guest &&
        registration.memberId == null) {
      final guestCount =
          _store.members.where((m) => m.isGuestProfile).length + 1;
      final guestId = 'guest_${DateTime.now().microsecondsSinceEpoch}';
      final guestPerson = Member(
        id: guestId,
        memberCode: 'GST-${guestCount.toString().padLeft(3, '0')}',
        fullName: registration.fullName,
        phone: registration.mobileNumber,
        email: 'guest$guestCount@example.in',
        ageGroup: 'Adult',
        membershipTier: MembershipTier.weekend,
        isActive: true,
        primarySport: tournament.sport,
        secondarySports: const [],
        skillLevel: SkillLevel.intermediate,
        joinedDate: DateTime.now(),
        tournamentsPlayed: 1,
        matchesWon: 0,
        area: 'Guest Visitor',
        pastTournaments: const [],
        isGuestProfile: true,
        playingPreference: registration.playingPreference,
      );
      _store.members = [..._store.members, guestPerson];
      savedReg = savedReg.copyWith(memberId: guestId);
    }

    if (savedReg.referenceCode.isEmpty) {
      final nextRef = 1001 + _store.registrations.length;
      savedReg = savedReg.copyWith(referenceCode: 'LSC-REG-$nextRef');
    }

    _store.registrations = [savedReg, ..._store.registrations];
    _store.addActivity(
      title: 'New Tournament Registration',
      description:
          '${savedReg.fullName} (${savedReg.participantType.label}) joined ${tournament.title}.',
      type: ActivityType.registration,
    );
    await _store.persist();
    return savedReg;
  }

  @override
  Future<Registration> updateRegistrationStatus({
    required String registrationId,
    required RegistrationStatus status,
    PaymentStatus? paymentStatus,
  }) async {
    late Registration updated;
    _store.registrations = _store.registrations.map((r) {
      if (r.id == registrationId) {
        updated = r.copyWith(
          status: status,
          paymentStatus: paymentStatus ?? r.paymentStatus,
        );
        return updated;
      }
      return r;
    }).toList();
    await _store.persist();
    return updated;
  }

  @override
  Future<Registration> linkRegistrationToMember({
    required String registrationId,
    required String memberId,
  }) async {
    final targetMember = _store.members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => throw StateError('Member record not found.'),
    );

    final existingReg = _store.registrations.firstWhere(
      (r) => r.id == registrationId,
      orElse: () => throw StateError('Registration not found.'),
    );

    final duplicateOnTarget = _store.registrations.any(
      (r) =>
          r.id != registrationId &&
          r.tournamentId == existingReg.tournamentId &&
          r.memberId == memberId &&
          r.status != RegistrationStatus.cancelled,
    );
    if (duplicateOnTarget) {
      throw StateError(
        '${targetMember.fullName} already has an active registration for this tournament.',
      );
    }

    final updated = existingReg.copyWith(
      memberId: targetMember.id,
      participantType: ParticipantType.member,
      fullName: targetMember.fullName,
      mobileNumber: targetMember.phone,
    );

    _store.registrations = _store.registrations
        .map((r) => r.id == registrationId ? updated : r)
        .toList();

    _store.addActivity(
      title: 'Guest Registration Linked',
      description:
          'Linked ${existingReg.effectiveReference} to ${targetMember.memberCode} (${targetMember.fullName}).',
      type: ActivityType.registration,
    );
    await _store.persist();
    return updated;
  }
}

class MockMemberRepository implements MemberRepository {
  MockMemberRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<Member>> getMembers({bool includeGuests = false}) async {
    final list = includeGuests
        ? _store.members
        : _store.members.where((m) => !m.isGuestProfile).toList();
    return List.unmodifiable(list);
  }

  @override
  Future<Member?> getMemberById(String memberId) async {
    return _store.members.cast<Member?>().firstWhere(
          (m) => m?.id == memberId,
          orElse: () => null,
        );
  }

  @override
  Future<Member> updateMemberProfile({
    required String memberId,
    required String fullName,
    required String email,
    required String phone,
    required String playingPreference,
    required String avatarPreset,
  }) async {
    final existing = _store.members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => throw StateError('Member profile not found.'),
    );

    final updated = existing.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      playingPreference: playingPreference,
      avatarPreset: avatarPreset,
    );

    _store.members = _store.members
        .map((m) => m.id == memberId ? updated : m)
        .toList();

    // Keep linked demo user display name & email in sync
    _store.demoUsers = _store.demoUsers.map((u) {
      if (u.memberId == memberId) {
        return u.copyWith(
          displayName: updated.fullName,
          email: updated.email,
        );
      }
      return u;
    }).toList();

    // Keep active registrations' name & mobile consistent with updated person profile
    _store.registrations = _store.registrations.map((r) {
      if (r.memberId == memberId) {
        return r.copyWith(
          fullName: updated.fullName,
          mobileNumber: updated.phone,
        );
      }
      return r;
    }).toList();

    _store.addActivity(
      title: 'Player Profile Updated',
      description: '${updated.fullName} updated their member profile.',
      type: ActivityType.registration,
    );

    await _store.persist();
    return updated;
  }
}

class MockAuctionRepository implements AuctionRepository {
  MockAuctionRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<AuctionPlayer>> getPlayers() async {
    return List.unmodifiable(_store.auctionPlayers);
  }

  @override
  Future<List<AuctionLog>> getLogs() async {
    return List.unmodifiable(_store.auctionLogs);
  }

  @override
  Future<void> recordSale({
    required String playerId,
    required String teamId,
    required int salePrice,
    String? note,
  }) async {
    final player = _store.auctionPlayers.firstWhere(
      (p) => p.id == playerId,
      orElse: () => throw StateError('Player not found.'),
    );
    final team = _store.auctionTeams.firstWhere(
      (t) => t.id == teamId,
      orElse: () => throw StateError('Team not found.'),
    );

    if (salePrice < player.basePrice) {
      throw StateError(
        'Sale amount (${Formatters.currency(salePrice)}) cannot be less than base price (${Formatters.currency(player.basePrice)}).',
      );
    }

    final teamPlayers = _store.auctionPlayers
        .where((p) =>
            p.teamId == teamId &&
            p.status == AuctionPlayerStatus.sold &&
            p.id != playerId)
        .toList();

    if (teamPlayers.length >= AppConstants.maxTeamSquadLimit) {
      throw StateError(
        '${team.name} already reached the max squad size of ${AppConstants.maxTeamSquadLimit} players.',
      );
    }

    final spent = teamPlayers.fold<int>(0, (sum, p) => sum + (p.soldPrice ?? 0));
    final remaining = team.totalPurse - spent;

    if (salePrice > remaining) {
      throw StateError(
        'Insufficient purse for ${team.name}. Remaining budget is ${Formatters.currency(remaining)}.',
      );
    }

    _store.auctionPlayers = _store.auctionPlayers.map((p) {
      if (p.id == playerId) {
        return p.copyWith(
          status: AuctionPlayerStatus.sold,
          teamId: teamId,
          soldPrice: salePrice,
        );
      }
      return p;
    }).toList();

    _store.auctionLogs = [
      AuctionLog(
        id: 'alog_${DateTime.now().microsecondsSinceEpoch}',
        playerId: player.id,
        playerName: player.name,
        teamId: team.id,
        teamName: team.name,
        action: AuctionActionType.sold,
        amount: salePrice,
        timestamp: DateTime.now(),
        note: note,
      ),
      ..._store.auctionLogs,
    ];

    _store.addActivity(
      title: '${player.name} sold to ${team.name}',
      description:
          'Hammer price ${Formatters.currency(salePrice)} recorded in auction.',
      type: ActivityType.auction,
    );

    await _store.persist();
  }

  @override
  Future<void> markUnsold({
    required String playerId,
    String? note,
  }) async {
    final player = _store.auctionPlayers.firstWhere(
      (p) => p.id == playerId,
      orElse: () => throw StateError('Player not found.'),
    );

    _store.auctionPlayers = _store.auctionPlayers.map((p) {
      if (p.id == playerId) {
        return p.copyWith(
          status: AuctionPlayerStatus.unsold,
          clearTeamId: true,
          clearSoldPrice: true,
        );
      }
      return p;
    }).toList();

    _store.auctionLogs = [
      AuctionLog(
        id: 'alog_${DateTime.now().microsecondsSinceEpoch}',
        playerId: player.id,
        playerName: player.name,
        action: AuctionActionType.unsold,
        amount: player.basePrice,
        timestamp: DateTime.now(),
        note: note ??
            'Marked unsold at base price ${Formatters.currency(player.basePrice)}',
      ),
      ..._store.auctionLogs,
    ];

    _store.addActivity(
      title: '${player.name} marked Unsold',
      description: 'Moved from active pool to unsold list.',
      type: ActivityType.auction,
    );

    await _store.persist();
  }

  @override
  Future<void> returnToPool(String playerId) async {
    final player = _store.auctionPlayers.firstWhere(
      (p) => p.id == playerId,
      orElse: () => throw StateError('Player not found.'),
    );

    _store.auctionPlayers = _store.auctionPlayers.map((p) {
      if (p.id == playerId) {
        return p.copyWith(
          status: AuctionPlayerStatus.available,
          clearTeamId: true,
          clearSoldPrice: true,
        );
      }
      return p;
    }).toList();

    _store.auctionLogs = [
      AuctionLog(
        id: 'alog_${DateTime.now().microsecondsSinceEpoch}',
        playerId: player.id,
        playerName: player.name,
        action: AuctionActionType.returnedToPool,
        amount: player.basePrice,
        timestamp: DateTime.now(),
        note: 'Returned to active auction pool',
      ),
      ..._store.auctionLogs,
    ];

    await _store.persist();
  }
}

class MockTeamRepository implements TeamRepository {
  MockTeamRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<AuctionTeam>> getTeams() async {
    return List.unmodifiable(_store.auctionTeams);
  }
}

class MockMatchRepository implements MatchRepository {
  MockMatchRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<MatchItem>> getMatches() async {
    return List.unmodifiable(_store.matches);
  }

  @override
  Future<MatchItem> updateMatchResult({
    required String matchId,
    required String scoreA,
    required String scoreB,
    required MatchStatus status,
    String? winnerName,
    String? resultSummary,
  }) async {
    late MatchItem updated;
    _store.matches = _store.matches.map((m) {
      if (m.id == matchId) {
        updated = m.copyWith(
          scoreA: scoreA,
          scoreB: scoreB,
          status: status,
          winnerName: winnerName,
          clearWinner: winnerName == null || winnerName.isEmpty,
          resultSummary: resultSummary,
          clearSummary: resultSummary == null || resultSummary.isEmpty,
        );
        return updated;
      }
      return m;
    }).toList();

    _store.addActivity(
      title: 'Match Updated: ${updated.teamAName} vs ${updated.teamBName}',
      description: updated.resultSummary?.isNotEmpty == true
          ? updated.resultSummary!
          : 'Status changed to ${updated.status.label}.',
      type: ActivityType.match,
    );

    await _store.persist();
    return updated;
  }
}

class MockAnnouncementRepository implements AnnouncementRepository {
  MockAnnouncementRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<Announcement>> getAnnouncements() async {
    return List.unmodifiable(_store.announcements);
  }

  @override
  Future<Announcement> createAnnouncement(Announcement announcement) async {
    _store.announcements = [announcement, ..._store.announcements];
    _store.addActivity(
      title: announcement.isPublished
          ? 'Announcement Published'
          : 'Announcement Draft Saved',
      description: announcement.title,
      type: ActivityType.announcement,
    );
    await _store.persist();
    return announcement;
  }

  @override
  Future<Announcement> togglePublished(String announcementId) async {
    late Announcement updated;
    _store.announcements = _store.announcements.map((a) {
      if (a.id == announcementId) {
        updated = a.copyWith(isPublished: !a.isPublished);
        return updated;
      }
      return a;
    }).toList();
    _store.addActivity(
      title: updated.isPublished
          ? 'Announcement Published'
          : 'Announcement Unpublished',
      description: updated.title,
      type: ActivityType.announcement,
    );
    await _store.persist();
    return updated;
  }
}

class MockActivityRepository implements ActivityRepository {
  MockActivityRepository(this._store);
  final DemoStore _store;

  @override
  Future<List<ActivityItem>> getRecentActivities() async {
    return List.unmodifiable(_store.activities);
  }
}

class MockDemoControlRepository implements DemoControlRepository {
  MockDemoControlRepository(this._store);
  final DemoStore _store;

  @override
  Future<void> resetDemoData() async {
    await _store.resetToSeed();
  }
}
