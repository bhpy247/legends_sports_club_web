import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/demo_user.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/demo_mode_banner.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

enum LoginMode {
  player,
  admin,
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.initialTab,
    this.redirectFrom,
  });

  final String? initialTab;
  final String? redirectFrom;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passcodeCtrl = TextEditingController(text: 'demo123');

  late LoginMode _mode;
  bool _busy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialTab == 'admin' ? LoginMode.admin : LoginMode.player;
  }

  @override
  void didUpdateWidget(covariant LoginScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab && widget.initialTab != null) {
      _mode = widget.initialTab == 'admin' ? LoginMode.admin : LoginMode.player;
    }
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _signInAsUser(DemoUser user) async {
    setState(() {
      _busy = true;
      _errorMessage = null;
    });
    try {
      final authState =
          await ref.read(authStateProvider.notifier).loginAsUser(user.id);
      if (!mounted) return;
      final role = authState.role ?? UserRole.player;
      final target = widget.redirectFrom;
      if (target != null && target.isNotEmpty) {
        context.go(target);
      } else {
        context.go(role.homeRoute);
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _errorMessage = err.toString().replaceFirst('Bad state: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitCredentials() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _errorMessage = null;
    });
    try {
      final authState = await ref
          .read(authStateProvider.notifier)
          .loginWithCredentials(
            identifier: _identifierCtrl.text,
            passcode: _passcodeCtrl.text,
          );
      if (!mounted) return;
      final role = authState.role ?? UserRole.player;
      context.go(role.homeRoute);
    } catch (err) {
      if (mounted) {
        setState(() {
          _errorMessage = err.toString().replaceFirst('Bad state: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(demoUsersProvider);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final memberById = {for (final m in members) m.id: m};

    return usersAsync.when(
      loading: () => const LoadingStateView(message: 'Loading demo accounts...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(demoUsersProvider),
      ),
      data: (users) {
        final playerAccounts =
            users.where((u) => u.role == UserRole.player).toList();
        final adminAndOrganizerAccounts = users
            .where(
                (u) => u.role == UserRole.admin || u.role == UserRole.organizer)
            .toList();

        final shownAccounts = _mode == LoginMode.player
            ? playerAccounts
            : adminAndOrganizerAccounts;

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back to Home'),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(
                          Responsive.isMobile(context) ? 18 : 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const DemoModeBadge(compact: true),
                              Text(
                                'Simulated demo login • No real password required',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _mode == LoginMode.player
                                ? 'Player Portal Login'
                                : 'Admin & Organizer Login',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _mode == LoginMode.player
                                ? 'Select a seeded club member account below to view your profile, tournament entries, and matches.'
                                : 'Select an Administrator or Organizer demo account. Role permissions are determined automatically by the selected account.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 18),

                          // Role-aware Sign-In Switcher
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<LoginMode>(
                              segments: const [
                                ButtonSegment(
                                  value: LoginMode.player,
                                  icon: Icon(Icons.person_outline_rounded,
                                      size: 18),
                                  label: Text('Player Login'),
                                ),
                                ButtonSegment(
                                  value: LoginMode.admin,
                                  icon: Icon(
                                      Icons.admin_panel_settings_outlined,
                                      size: 18),
                                  label: Text('Admin / Organizer'),
                                ),
                              ],
                              selected: {_mode},
                              onSelectionChanged: (set) {
                                setState(() {
                                  _mode = set.first;
                                  _errorMessage = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 18),

                          if (_errorMessage != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSoft,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColors.danger
                                        .withValues(alpha: 0.35)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: AppColors.danger, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        color: AppColors.danger,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          Text(
                            _mode == LoginMode.player
                                ? 'Select Demo Club Member'
                                : 'Select Demo Staff Account',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          for (final user in shownAccounts)
                            _DemoAccountTile(
                              user: user,
                              linkedMember: user.memberId != null
                                  ? memberById[user.memberId]
                                  : null,
                              busy: _busy,
                              onTap: () => _signInAsUser(user),
                            ),

                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 10),

                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: const Text(
                              'Or enter fictional demo username / email',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: const Text(
                              'Passcode for all demo accounts: demo123',
                              style: TextStyle(fontSize: 12),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        controller: _identifierCtrl,
                                        decoration: InputDecoration(
                                          labelText: 'Demo Email or Username',
                                          hintText: _mode == LoginMode.player
                                              ? 'e.g., player1'
                                              : 'e.g., admin.vikram or org.meenakshi',
                                          prefixIcon: const Icon(
                                              Icons.alternate_email_rounded),
                                        ),
                                        validator: (v) =>
                                            v == null || v.trim().isEmpty
                                                ? 'Enter demo username or email'
                                                : null,
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _passcodeCtrl,
                                        obscureText: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Demo Passcode',
                                          prefixIcon:
                                              Icon(Icons.lock_outline_rounded),
                                        ),
                                        validator: (v) =>
                                            v == null || v.trim().isEmpty
                                                ? 'Enter demo passcode'
                                                : null,
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 46,
                                        child: FilledButton.icon(
                                          onPressed: _busy
                                              ? null
                                              : _submitCredentials,
                                          icon: const Icon(Icons.login_rounded,
                                              size: 18),
                                          label: Text(_busy
                                              ? 'Signing In...'
                                              : 'Sign In'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DemoAccountTile extends StatelessWidget {
  const _DemoAccountTile({
    required this.user,
    required this.linkedMember,
    required this.busy,
    required this.onTap,
  });

  final DemoUser user;
  final Member? linkedMember;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: user.isActive ? AppColors.offWhite : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: busy || !user.isActive ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Color(user.avatarColorValue),
                child: Text(
                  user.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          user.displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        StatusBadge(
                          label: user.role.label,
                          foreground: user.role.badgeColor,
                          background: user.role.badgeSoftColor,
                          showDot: false,
                        ),
                        if (linkedMember != null)
                          StatusBadge(
                            label: linkedMember!.memberCode,
                            foreground: AppColors.navy,
                            background: AppColors.surface,
                            showDot: false,
                          ),
                        if (!user.isActive)
                          const StatusBadge(
                            label: 'Deactivated',
                            foreground: AppColors.danger,
                            background: AppColors.dangerSoft,
                            showDot: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      linkedMember != null
                          ? '${user.username} • ${linkedMember!.primarySport.label}'
                          : '${user.username} • ${user.email}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: busy || !user.isActive ? null : onTap,
                  child: const Text('Sign In'),
                ),
              ] else
                const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
