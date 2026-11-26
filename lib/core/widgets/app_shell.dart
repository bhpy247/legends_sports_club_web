import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/constants/app_constants.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/confirm_dialog.dart';
import 'package:legends_sports_club/shared/widgets/demo_mode_banner.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class NavDestinationItem {
  const NavDestinationItem({
    required this.route,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.selectedIcon,
    this.isSecondary = false,
    this.matchPrefixes = const [],
  });

  final String route;
  final String label;
  final String shortLabel;
  final IconData icon;
  final IconData selectedIcon;
  final bool isSecondary;
  final List<String> matchPrefixes;

  bool matches(String location) {
    if (location == route || location.startsWith('$route/')) return true;
    for (final prefix in matchPrefixes) {
      if (location == prefix || location.startsWith('$prefix/')) return true;
    }
    return false;
  }
}

List<NavDestinationItem> navItemsForRole(UserRole? role) {
  if (role == UserRole.player) {
    // Strictly 3 navigation items for Players: Home, My Tournaments, Profile
    return const [
      NavDestinationItem(
        route: '/player/home',
        label: 'Home',
        shortLabel: 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      NavDestinationItem(
        route: '/player/tournaments',
        label: 'My Tournaments',
        shortLabel: 'My Tournaments',
        icon: Icons.emoji_events_outlined,
        selectedIcon: Icons.emoji_events_rounded,
      ),
      NavDestinationItem(
        route: '/player/profile',
        label: 'Profile',
        shortLabel: 'Profile',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
  }

  if (role == UserRole.organizer || role == UserRole.admin) {
    return [
      const NavDestinationItem(
        route: '/admin/home',
        label: 'Dashboard',
        shortLabel: 'Dashboard',
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard_rounded,
      ),
      const NavDestinationItem(
        route: '/tournaments',
        label: 'Manage Tournaments',
        shortLabel: 'Tournaments',
        icon: Icons.emoji_events_outlined,
        selectedIcon: Icons.emoji_events_rounded,
      ),
      const NavDestinationItem(
        route: '/registrations',
        label: 'Registrations',
        shortLabel: 'Registrations',
        icon: Icons.assignment_turned_in_outlined,
        selectedIcon: Icons.assignment_turned_in_rounded,
      ),
      const NavDestinationItem(
        route: '/matches',
        label: 'Matches',
        shortLabel: 'Matches',
        icon: Icons.scoreboard_outlined,
        selectedIcon: Icons.scoreboard_rounded,
      ),
      const NavDestinationItem(
        route: '/members',
        label: 'Club Members',
        shortLabel: 'Members',
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
      ),
      // Secondary tools grouped cleanly below primary tasks
      const NavDestinationItem(
        route: '/auction',
        label: 'Auction & Teams',
        shortLabel: 'Auction',
        icon: Icons.gavel_outlined,
        selectedIcon: Icons.gavel_rounded,
        isSecondary: true,
        matchPrefixes: ['/teams'],
      ),
      const NavDestinationItem(
        route: '/announcements',
        label: 'Announcements',
        shortLabel: 'Notices',
        icon: Icons.campaign_outlined,
        selectedIcon: Icons.campaign_rounded,
        isSecondary: true,
      ),
      if (role == UserRole.admin)
        const NavDestinationItem(
          route: '/admin/settings',
          label: 'Settings',
          shortLabel: 'Settings',
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings_rounded,
          isSecondary: true,
          matchPrefixes: ['/admin/users'],
        ),
    ];
  }

  return const [];
}

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  String _currentTitle(List<NavDestinationItem> items) {
    if (location == '/') return AppConstants.clubName;
    if (location == '/login') return 'Sign In';
    if (location == '/register') return 'Register';
    if (location.startsWith('/player/tournaments/')) return 'My Tournament';
    if (location.startsWith('/tournaments/')) return 'Tournament Details';
    for (final item in items) {
      if (item.matches(location)) return item.label;
    }
    if (location.startsWith('/tournaments')) return 'Tournaments';
    if (location.startsWith('/matches')) return 'Matches';
    if (location.startsWith('/announcements')) return 'Announcements';
    return AppConstants.clubName;
  }

  Future<void> _handleResetDemo(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset Demo Data?',
      message:
          'This restores all tournaments, registrations, members, auction bids, matches, announcements, demo accounts, and signs out any active session.',
      confirmLabel: 'Reset Data',
      confirmColor: AppColors.amberDark,
    );
    if (!confirmed) return;

    await resetAllDemoData(ref);
    if (context.mounted) {
      context.go('/');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo data restored to original seed state.'),
        ),
      );
    }
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await ref.read(authStateProvider.notifier).logout();
    if (context.mounted) {
      context.go('/');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out of Demo Mode.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final isAuthenticated = auth.isAuthenticated;
    final role = auth.role;
    final navItems = navItemsForRole(role);
    final isDesktop = Responsive.isDesktop(context);

    // 1. Public Visitor Layout (minimal top header, no sidebar)
    if (!isAuthenticated) {
      return Scaffold(
        appBar: _PublicTopBar(
          location: location,
          isDesktop: isDesktop,
          onResetDemo: () => _handleResetDemo(context, ref),
        ),
        body: child,
      );
    }

    // 2. Authenticated Desktop Layout (Sidebar only after login)
    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _AuthenticatedSidebar(
              items: navItems,
              auth: auth,
              location: location,
              onSelect: (route) => context.go(route),
              onResetDemo: () => _handleResetDemo(context, ref),
              onLogout: () => _handleLogout(context, ref),
            ),
            Expanded(
              child: Column(
                children: [
                  _AuthenticatedTopBar(
                    title: _currentTitle(navItems),
                    auth: auth,
                    onResetDemo: () => _handleResetDemo(context, ref),
                    onLogout: () => _handleLogout(context, ref),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 3. Authenticated Mobile / Tablet Layout:
    //    - 3-item Bottom Navigation for Players
    //    - Drawer for Administrators & Organizers
    final isPlayer = role == UserRole.player;
    final selectedIdx = navItems.indexWhere((item) => item.matches(location));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: isPlayer ? 14 : 4,
        title: Row(
          children: [
            if (isPlayer) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.amber,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                _currentTitle(navItems),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const DemoModeBadge(compact: true),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout (${auth.user!.displayName})',
            onPressed: () => _handleLogout(context, ref),
            icon: const Icon(Icons.logout_rounded),
          ),
          IconButton(
            tooltip: 'Reset Demo Data',
            onPressed: () => _handleResetDemo(context, ref),
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      drawer: isPlayer
          ? null
          : Drawer(
              backgroundColor: AppColors.navy,
              child: SafeArea(
                child: _SidebarContent(
                  items: navItems,
                  auth: auth,
                  location: location,
                  onSelect: (route) {
                    Navigator.of(context).pop();
                    context.go(route);
                  },
                  onResetDemo: () {
                    Navigator.of(context).pop();
                    _handleResetDemo(context, ref);
                  },
                  onLogout: () {
                    Navigator.of(context).pop();
                    _handleLogout(context, ref);
                  },
                ),
              ),
            ),
      body: child,
      bottomNavigationBar: isPlayer
          ? NavigationBar(
              selectedIndex: selectedIdx >= 0 ? selectedIdx : 0,
              onDestinationSelected: (idx) => context.go(navItems[idx].route),
              destinations: navItems
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon),
                      selectedIcon:
                          Icon(item.selectedIcon, color: AppColors.green),
                      label: item.shortLabel,
                    ),
                  )
                  .toList(),
            )
          : null,
    );
  }
}

class _PublicTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _PublicTopBar({
    required this.location,
    required this.isDesktop,
    required this.onResetDemo,
  });

  final String location;
  final bool isDesktop;
  final VoidCallback onResetDemo;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => context.go('/'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.navy, AppColors.navyLight],
                              ),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: AppColors.amber,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              isDesktop ? AppConstants.clubName : 'Legends SC',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const DemoModeBadge(compact: true),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Reset Demo Data',
            onPressed: onResetDemo,
            icon: const Icon(Icons.restart_alt_rounded, size: 20),
          ),
          if (location != '/login') ...[
            const SizedBox(width: 4),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 16 : 12,
                  vertical: 9,
                ),
              ),
              onPressed: () => context.go('/login'),
              child: const Text('Login'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AuthenticatedTopBar extends StatelessWidget {
  const _AuthenticatedTopBar({
    required this.title,
    required this.auth,
    required this.onResetDemo,
    required this.onLogout,
  });

  final String title;
  final AuthState auth;
  final VoidCallback onResetDemo;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final user = auth.user!;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                const DemoModeBadge(compact: true),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TextButton.icon(
            onPressed: onResetDemo,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Reset Demo'),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Color(user.avatarColorValue),
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  user.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  label: user.role.label,
                  foreground: user.role.badgeColor,
                  background: user.role.badgeSoftColor,
                  showDot: false,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _AuthenticatedSidebar extends StatelessWidget {
  const _AuthenticatedSidebar({
    required this.items,
    required this.auth,
    required this.location,
    required this.onSelect,
    required this.onResetDemo,
    required this.onLogout,
  });

  final List<NavDestinationItem> items;
  final AuthState auth;
  final String location;
  final ValueChanged<String> onSelect;
  final VoidCallback onResetDemo;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 256,
      color: AppColors.navy,
      child: _SidebarContent(
        items: items,
        auth: auth,
        location: location,
        onSelect: onSelect,
        onResetDemo: onResetDemo,
        onLogout: onLogout,
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.items,
    required this.auth,
    required this.location,
    required this.onSelect,
    required this.onResetDemo,
    required this.onLogout,
  });

  final List<NavDestinationItem> items;
  final AuthState auth;
  final String location;
  final ValueChanged<String> onSelect;
  final VoidCallback onResetDemo;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final user = auth.user!;
    final primaryItems = items.where((e) => !e.isSecondary).toList();
    final secondaryItems = items.where((e) => e.isSecondary).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.green, Color(0xFF22C55E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LEGENDS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      '${user.role.label} Portal',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(color: Color(0xFF1E293B), height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            children: [
              for (final item in primaryItems)
                _SidebarNavTile(
                  item: item,
                  selected: item.matches(location),
                  onTap: () => onSelect(item.route),
                ),
              if (secondaryItems.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 18, 12, 6),
                  child: Text(
                    'MORE TOOLS',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                for (final item in secondaryItems)
                  _SidebarNavTile(
                    item: item,
                    selected: item.matches(location),
                    onTap: () => onSelect(item.route),
                  ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2B3E57)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(user.avatarColorValue),
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            user.role.label,
                            style: const TextStyle(
                              color: AppColors.amber,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF3B5270)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        onPressed: onLogout,
                        icon: const Icon(Icons.logout_rounded, size: 15),
                        label:
                            const Text('Logout', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Reset Demo Data',
                      onPressed: onResetDemo,
                      icon: const Icon(
                        Icons.restart_alt_rounded,
                        color: Color(0xFFCBD5E1),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavDestinationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: selected ? AppColors.green : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 19,
                  color: selected ? Colors.white : const Color(0xFFCBD5E1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFFE2E8F0),
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
