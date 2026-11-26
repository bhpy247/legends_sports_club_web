import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/widgets/app_shell.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/features/admin/presentation/admin_settings_hub_screen.dart';
import 'package:legends_sports_club/features/announcements/presentation/announcements_screen.dart';
import 'package:legends_sports_club/features/auctions/presentation/auction_teams_hub_screen.dart';
import 'package:legends_sports_club/features/auth/presentation/login_screen.dart';
import 'package:legends_sports_club/features/dashboard/presentation/dashboard_screen.dart';
import 'package:legends_sports_club/features/home/presentation/public_landing_screen.dart';
import 'package:legends_sports_club/features/matches/presentation/matches_screen.dart';
import 'package:legends_sports_club/features/members/presentation/members_screen.dart';
import 'package:legends_sports_club/features/player/presentation/player_home_screen.dart';
import 'package:legends_sports_club/features/player/presentation/player_profile_screen.dart';
import 'package:legends_sports_club/features/player/presentation/player_tournament_detail_screen.dart';
import 'package:legends_sports_club/features/player/presentation/player_tournaments_screen.dart';
import 'package:legends_sports_club/features/registrations/presentation/public_registration_screen.dart';
import 'package:legends_sports_club/features/registrations/presentation/registration_management_screen.dart';
import 'package:legends_sports_club/features/tournaments/presentation/tournament_detail_screen.dart';
import 'package:legends_sports_club/features/tournaments/presentation/tournaments_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class _RouterRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

bool _isPublicPath(String path) {
  return path == '/' ||
      path == '/login' ||
      path == '/tournaments' ||
      path.startsWith('/tournaments/') ||
      path == '/register' ||
      path == '/matches' ||
      path == '/announcements';
}

bool _isPlayerPath(String path) => path.startsWith('/player');

bool _isAdminOnlyPath(String path) =>
    path == '/admin/settings' || path == '/admin/users';

bool _isManagementPath(String path) =>
    path == '/admin/home' ||
    path == '/registrations' ||
    path == '/members' ||
    path == '/auction' ||
    path == '/teams';

bool _isPathAllowedForRole(String path, AuthState auth) {
  if (_isPublicPath(path)) return true;
  if (!auth.isAuthenticated) return false;
  final role = auth.role!;

  if (_isPlayerPath(path)) return role == UserRole.player;
  if (_isAdminOnlyPath(path)) return role == UserRole.admin;
  if (_isManagementPath(path)) return role.isOrganizerOrAdmin;
  return true;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _RouterRefreshListenable();
  ref.listen<AuthState>(authStateProvider, (_, _) => refreshListenable.refresh());
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final path = state.uri.path;

      // Redirect authenticated users away from /login to their home page
      if (path == '/login' && auth.isAuthenticated) {
        final from = state.uri.queryParameters['from'];
        if (from != null &&
            from.isNotEmpty &&
            _isPathAllowedForRole(from, auth)) {
          return from;
        }
        return auth.role!.homeRoute;
      }

      // Guard player routes
      if (_isPlayerPath(path)) {
        if (!auth.isAuthenticated) {
          return '/login?tab=player&from=${Uri.encodeComponent(path)}';
        }
        if (auth.role != UserRole.player) {
          return auth.role!.homeRoute;
        }
        return null;
      }

      // Guard admin-only settings & user management routes
      if (_isAdminOnlyPath(path)) {
        if (!auth.isAuthenticated) {
          return '/login?tab=admin&from=${Uri.encodeComponent(path)}';
        }
        if (auth.role != UserRole.admin) {
          return auth.role!.homeRoute;
        }
        return null;
      }

      // Guard organizer + admin management routes
      if (_isManagementPath(path)) {
        if (!auth.isAuthenticated) {
          return '/login?tab=admin&from=${Uri.encodeComponent(path)}';
        }
        if (!(auth.role?.isOrganizerOrAdmin ?? false)) {
          return auth.role!.homeRoute;
        }
        return null;
      }

      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            location: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PublicLandingScreen(),
            ),
          ),
          GoRoute(
            path: '/login',
            pageBuilder: (context, state) {
              final tab = state.uri.queryParameters['tab'];
              final from = state.uri.queryParameters['from'];
              return NoTransitionPage(
                child: LoginScreen(initialTab: tab, redirectFrom: from),
              );
            },
          ),
          GoRoute(
            path: '/tournaments',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TournamentsScreen(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return NoTransitionPage(
                    child: TournamentDetailScreen(tournamentId: id),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/register',
            pageBuilder: (context, state) {
              final tournamentId = state.uri.queryParameters['tournamentId'];
              return NoTransitionPage(
                child: PublicRegistrationScreen(
                  initialTournamentId: tournamentId,
                ),
              );
            },
          ),
          GoRoute(
            path: '/matches',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MatchesScreen(),
            ),
          ),
          GoRoute(
            path: '/announcements',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnnouncementsScreen(),
            ),
          ),

          // Player portal routes
          GoRoute(
            path: '/player/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlayerHomeScreen(),
            ),
          ),
          GoRoute(
            path: '/player/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlayerProfileScreen(),
            ),
          ),
          GoRoute(
            path: '/player/tournaments',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlayerTournamentsScreen(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return NoTransitionPage(
                    child: PlayerTournamentDetailScreen(tournamentId: id),
                  );
                },
              ),
            ],
          ),

          // Admin & Organizer routes
          GoRoute(
            path: '/admin/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/registrations',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RegistrationManagementScreen(),
            ),
          ),
          GoRoute(
            path: '/members',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MembersScreen(),
            ),
          ),
          GoRoute(
            path: '/auction',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AuctionTeamsHubScreen(initialIndex: 0),
            ),
          ),
          GoRoute(
            path: '/teams',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AuctionTeamsHubScreen(initialIndex: 1),
            ),
          ),

          // Admin-only routes
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AdminSettingsHubScreen(initialIndex: 0),
            ),
          ),
          GoRoute(
            path: '/admin/users',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AdminSettingsHubScreen(initialIndex: 1),
            ),
          ),
        ],
      ),
    ],
  );
});
