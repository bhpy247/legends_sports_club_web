import 'package:flutter/material.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/features/admin/presentation/admin_users_screen.dart';
import 'package:legends_sports_club/features/admin/presentation/club_settings_screen.dart';

class AdminSettingsHubScreen extends StatefulWidget {
  const AdminSettingsHubScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AdminSettingsHubScreen> createState() => _AdminSettingsHubScreenState();
}

class _AdminSettingsHubScreenState extends State<AdminSettingsHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialIndex.clamp(0, 1),
    );
  }

  @override
  void didUpdateWidget(covariant AdminSettingsHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _tabController.animateTo(widget.initialIndex.clamp(0, 1));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: AppColors.surface,
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: AppColors.navy,
                unselectedLabelColor: AppColors.textMuted,
                indicatorColor: AppColors.purple,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.tune_rounded, size: 18),
                    text: 'Club Settings',
                  ),
                  Tab(
                    icon: Icon(Icons.admin_panel_settings_outlined, size: 18),
                    text: 'Users & Roles',
                  ),
                ],
              ),
              const Divider(height: 1),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: const [
              ClubSettingsScreen(),
              AdminUsersScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
