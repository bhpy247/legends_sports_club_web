import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:legends_sports_club/core/router/app_router.dart';
import 'package:legends_sports_club/data/mock/demo_store.dart';
import 'package:legends_sports_club/data/mock/mock_club_repositories.dart';
import 'package:legends_sports_club/data/models/auction_player.dart';
import 'package:legends_sports_club/data/models/match_item.dart';
import 'package:legends_sports_club/data/models/registration.dart';
import 'package:legends_sports_club/data/models/sport_type.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase 1.2 Repositories, Auth & Validations', () {
    test('seed data contains expected counts and 8 demo accounts', () {
      final store = DemoStore.seeded();
      expect(store.members.length, 120);
      expect(SportType.values.length, 6);
      expect(store.tournaments.length, 4);
      expect(store.registrations.length, inInclusiveRange(40, 60));
      expect(store.auctionTeams.length, 4);
      expect(store.auctionPlayers.length, 25);
      expect(store.matches.length, 10);
      expect(store.announcements.length, 5);

      expect(store.demoUsers.length, 8);
      expect(store.demoUsers.where((u) => u.role == UserRole.admin).length, 1);
      expect(
          store.demoUsers.where((u) => u.role == UserRole.organizer).length, 2);
      final players =
          store.demoUsers.where((u) => u.role == UserRole.player).toList();
      expect(players.length, 5);
      expect(players.every((p) => p.memberId != null), isTrue);
    });

    test('browser refresh restores demo session and reset clears it', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await DemoStore.create();
      final authRepo = MockAuthRepository(store);

      expect(await authRepo.getCurrentSession(), isNull);

      final session = await authRepo.loginWithUserId('usr_player_1');
      expect(session.role, UserRole.player);

      // Simulate browser refresh
      final reloadedStore = await DemoStore.create();
      final reloadedAuth = MockAuthRepository(reloadedStore);
      final restored = await reloadedAuth.getCurrentSession();
      expect(restored, isNotNull);
      expect(restored!.userId, 'usr_player_1');
      expect(restored.role, UserRole.player);

      // Logout clears session
      await reloadedAuth.logout();
      expect(await reloadedAuth.getCurrentSession(), isNull);

      // Reset Demo Data clears session & restores seeded records
      final reloadedControl = MockDemoControlRepository(reloadedStore);
      await reloadedAuth.loginWithUserId('usr_admin_1');
      expect(reloadedStore.authSession, isNotNull);
      await reloadedControl.resetDemoData();
      expect(reloadedStore.authSession, isNull);
      expect(await reloadedAuth.getCurrentSession(), isNull);
    });

    test('duplicate player registration prevented; guest creates guest person',
        () async {
      final store = DemoStore.seeded();
      final regRepo = MockRegistrationRepository(store);
      const openTournament = 'trn_pickleball_2026';

      await regRepo.submitRegistration(
        Registration(
          id: 'reg_player_new',
          tournamentId: openTournament,
          fullName: store.members.first.fullName,
          mobileNumber: store.members.first.phone,
          participantType: ParticipantType.member,
          memberId: 'mem_1',
          playingPreference: 'Singles',
          notes: '',
          registeredAt: DateTime.now(),
          status: RegistrationStatus.confirmed,
        ),
      );

      expect(
        () => regRepo.submitRegistration(
          Registration(
            id: 'reg_player_dup',
            tournamentId: openTournament,
            fullName: store.members.first.fullName,
            mobileNumber: store.members.first.phone,
            participantType: ParticipantType.member,
            memberId: 'mem_1',
            playingPreference: 'Singles',
            notes: '',
            registeredAt: DateTime.now(),
            status: RegistrationStatus.confirmed,
          ),
        ),
        throwsStateError,
      );

      final guestReg = await regRepo.submitRegistration(
        Registration(
          id: 'reg_guest_new',
          tournamentId: openTournament,
          fullName: 'Guest Visitor One',
          mobileNumber: store.members[1].phone,
          participantType: ParticipantType.guest,
          playingPreference: 'Doubles',
          notes: 'Guest entry',
          registeredAt: DateTime.now(),
          status: RegistrationStatus.confirmed,
        ),
      );
      expect(guestReg.memberId, isNot('mem_2'));
    });

    test('admin last-active guard, auction sale, and match update validations',
        () async {
      final store = DemoStore.seeded();
      final userRepo = MockUserManagementRepository(store);
      final auctionRepo = MockAuctionRepository(store);
      final matchRepo = MockMatchRepository(store);

      expect(
        () => userRepo.updateUserRole(
          userId: 'usr_admin_1',
          newRole: UserRole.organizer,
          actorName: 'Admin',
        ),
        throwsStateError,
      );

      final poolPlayer = store.auctionPlayers
          .firstWhere((p) => p.status == AuctionPlayerStatus.available);
      await auctionRepo.recordSale(
        playerId: poolPlayer.id,
        teamId: 'team_strikers',
        salePrice: poolPlayer.basePrice + 2000,
      );
      expect(
        store.auctionPlayers.firstWhere((p) => p.id == poolPlayer.id).status,
        AuctionPlayerStatus.sold,
      );

      final updatedMatch = await matchRepo.updateMatchResult(
        matchId: 'mat_3',
        scoreA: '175/4 (20.0)',
        scoreB: '160/9 (20.0)',
        status: MatchStatus.completed,
        winnerName: 'Legends Strikers',
        resultSummary: 'Legends Strikers won by 15 runs',
      );
      expect(updatedMatch.status, MatchStatus.completed);
    });
  });

  group('Phase 1.2 End-to-End User Journeys & Route Guards', () {
    testWidgets(
        'Public visitor -> Home -> View Tournament -> Register -> Confirmation',
        (tester) async {
      final store = DemoStore.seeded();
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [demoStoreProvider.overrideWithValue(store)],
          child: const LegendsSportsClubApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Public landing page shows 3 clear actions + no desktop sidebar
      expect(find.text('View Tournaments'), findsOneWidget);
      expect(find.text('Player Login'), findsOneWidget);
      expect(find.text('Admin Login'), findsOneWidget);

      await tester.tap(find.text('View Tournaments').first);
      await tester.pumpAndSettle();
      expect(find.text('Club Tournaments'), findsOneWidget);

      // Register without login
      await tester.tap(find.text('Register Now').first);
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Full Name *'), 'Rohan Guest');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Mobile Number *'),
          '+91 99001 77777');
      final submitBtn = find.text('Confirm Registration');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Registration Confirmed!'), findsOneWidget);
    });

    testWidgets(
        'Player -> Login -> Player Home -> My Tournaments -> Profile -> Unauthorized Redirect -> Logout',
        (tester) async {
      final store = DemoStore.seeded();
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer(
        overrides: [demoStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const LegendsSportsClubApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Logged-out visitor attempting protected /admin/home -> redirected to /login
      final router = container.read(routerProvider);
      router.go('/admin/home');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/login');

      // Switch to Player Login tab & sign in as Rohan Patel
      await tester.tap(find.text('Player Login').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rohan Patel').first);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/player/home');
      expect(find.text('1. Enrolled Tournaments'), findsOneWidget);
      expect(find.text('2. Next Match'), findsOneWidget);
      expect(find.text('3. My Profile'), findsOneWidget);
      expect(find.text('My Tournaments'), findsWidgets);
      expect(find.text('Settings'), findsNothing);

      // Unauthorized URL for Player -> redirects to /player/home
      router.go('/admin/settings');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/player/home');

      // Navigate My Tournaments & Profile
      await tester.tap(find.text('My Tournaments').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile').first);
      await tester.pumpAndSettle();
      expect(find.text('My Player Profile'), findsOneWidget);

      // Mobile bottom nav check for Player (strictly 3 items: Home, My Tournaments, Profile)
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDestination), findsNWidgets(3));
      for (final tab in ['Home', 'My Tournaments', 'Profile']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
      }

      // Logout returns to /
      await tester.tap(find.byTooltip('Logout (Rohan Patel)').first);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');
    });

    testWidgets(
        'Admin & Organizer pathways, Settings access, and Logout behave cleanly',
        (tester) async {
      final store = DemoStore.seeded();
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final container = ProviderContainer(
        overrides: [demoStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const LegendsSportsClubApp(),
        ),
      );
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);

      // 1. Organizer Login
      await tester.tap(find.text('Admin Login').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Divyesh').first);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/admin/home');
      // Settings must be hidden from Organizer
      expect(find.text('Settings'), findsNothing);

      // Unauthorized /admin/settings redirects Organizer to /admin/home
      router.go('/admin/settings');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/admin/home');

      // Organizer visits Auction & Teams hub and Registrations
      await tester.tap(find.text('Auction & Teams').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Registrations').first);
      await tester.pumpAndSettle();

      // Logout back to /
      await tester.tap(find.text('Logout').first);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');

      // 2. Admin Login
      await tester.tap(find.text('Admin Login').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hit Bhai').first);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/admin/home');
      expect(find.text('Manage Tournaments'), findsWidgets);
      expect(find.text('Registrations'), findsWidgets);
      expect(find.text('Club Members'), findsWidgets);
      // Admin sees primary + secondary navigation including Settings
      for (final item in [
        'Manage Tournaments',
        'Registrations',
        'Matches',
        'Club Members',
        'Auction & Teams',
        'Announcements',
        'Settings',
      ]) {
        final navFinder = find.text(item).first;
        await tester.ensureVisible(navFinder);
        await tester.pumpAndSettle();
        await tester.tap(navFinder);
        await tester.pumpAndSettle();
      }
      expect(find.text('Club Settings (Admin Only)'), findsOneWidget);

      // Admin mobile view uses Drawer (not bottom nav)
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
    });
  });
}
