import 'package:flutter/material.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/features/auctions/presentation/auction_screen.dart';
import 'package:legends_sports_club/features/teams/presentation/teams_screen.dart';

class AuctionTeamsHubScreen extends StatefulWidget {
  const AuctionTeamsHubScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AuctionTeamsHubScreen> createState() => _AuctionTeamsHubScreenState();
}

class _AuctionTeamsHubScreenState extends State<AuctionTeamsHubScreen>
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
  void didUpdateWidget(covariant AuctionTeamsHubScreen oldWidget) {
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
                indicatorColor: AppColors.green,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.gavel_rounded, size: 18),
                    text: 'Player Auction Desk',
                  ),
                  Tab(
                    icon: Icon(Icons.shield_outlined, size: 18),
                    text: 'Franchise Teams & Squads',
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
              AuctionScreen(),
              TeamsScreen(),
            ],
          ),
        ),
      ],
    );
  }
}
