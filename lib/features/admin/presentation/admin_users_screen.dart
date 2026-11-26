import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:legends_sports_club/core/theme/app_colors.dart';
import 'package:legends_sports_club/core/utils/formatters.dart';
import 'package:legends_sports_club/core/utils/responsive.dart';
import 'package:legends_sports_club/data/models/demo_user.dart';
import 'package:legends_sports_club/data/models/member.dart';
import 'package:legends_sports_club/data/models/user_role.dart';
import 'package:legends_sports_club/data/repositories/providers.dart';
import 'package:legends_sports_club/shared/widgets/section_header.dart';
import 'package:legends_sports_club/shared/widgets/state_views.dart';
import 'package:legends_sports_club/shared/widgets/status_badge.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _search = '';
  UserRole? _roleFilter;

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.danger : AppColors.navy,
        content: Text(msg),
      ),
    );
  }

  Future<void> _changeRole(
    DemoUser target,
    UserRole newRole,
    String actorName,
  ) async {
    if (target.role == newRole) return;
    try {
      await ref.read(demoUsersProvider.notifier).updateUserRole(
            userId: target.id,
            newRole: newRole,
            actorName: actorName,
          );
      _showSnack('Updated ${target.displayName} to ${newRole.label}.');
    } catch (err) {
      _showSnack(
        err.toString().replaceFirst('Bad state: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _toggleActive(DemoUser target, String actorName) async {
    try {
      await ref.read(demoUsersProvider.notifier).toggleUserActive(
            userId: target.id,
            actorName: actorName,
          );
      _showSnack(
        target.isActive
            ? '${target.displayName} deactivated.'
            : '${target.displayName} reactivated.',
      );
    } catch (err) {
      _showSnack(
        err.toString().replaceFirst('Bad state: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _openUserDetailsAndLinkDialog(
    DemoUser user,
    List<Member> members,
    String actorName,
  ) async {
    String? selectedMemberId = user.memberId;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(user.avatarColorValue),
                child: Text(
                  user.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${user.username} • ${user.email}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(
                      label: user.role.label,
                      foreground: user.role.badgeColor,
                      background: user.role.badgeSoftColor,
                      showDot: false,
                    ),
                    StatusBadge(
                      label: user.isActive ? 'Active' : 'Deactivated',
                      foreground:
                          user.isActive ? AppColors.green : AppColors.danger,
                      background: user.isActive
                          ? AppColors.greenSoft
                          : AppColors.dangerSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: members.any((m) => m.id == selectedMemberId)
                      ? selectedMemberId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Linked Club Member Record',
                    helperText:
                        'Links this demo login to a member profile and tournament registrations.',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('No linked member record'),
                    ),
                    ...members.map(
                      (m) => DropdownMenuItem<String?>(
                        value: m.id,
                        child: Text(
                          '${m.memberCode} — ${m.fullName} (${m.primarySport.label})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedMemberId = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await ref.read(demoUsersProvider.notifier).linkUserToMember(
                      userId: user.id,
                      memberId: selectedMemberId,
                      actorName: actorName,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                _showSnack('Updated member link for ${user.displayName}.');
              },
              child: const Text('Save Member Link'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(demoUsersProvider);
    final auditsAsync = ref.watch(roleAuditLogsProvider);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final auth = ref.watch(authStateProvider);
    final actorName = '${auth.user?.displayName ?? "Admin"} (Admin)';

    return usersAsync.when(
      loading: () => const LoadingStateView(message: 'Loading demo accounts...'),
      error: (err, _) => ErrorStateView(
        error: err,
        onRetry: () => ref.invalidate(demoUsersProvider),
      ),
      data: (users) {
        final memberById = {for (final m in members) m.id: m};
        final audits = auditsAsync.value ?? const <RoleAuditLog>[];

        final filtered = users.where((u) {
          if (_roleFilter != null && u.role != _roleFilter) return false;
          if (_search.trim().isNotEmpty) {
            final q = _search.toLowerCase();
            if (!u.displayName.toLowerCase().contains(q) &&
                !u.username.toLowerCase().contains(q) &&
                !u.email.toLowerCase().contains(q)) {
              return false;
            }
          }
          return true;
        }).toList();

        final activeAdmins = users
            .where((u) => u.isActive && u.role == UserRole.admin)
            .length;
        final isDesktop = Responsive.isDesktop(context);

        final accountsCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: Responsive.isMobile(context)
                          ? double.infinity
                          : 260,
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search account name or email...',
                          prefixIcon: Icon(Icons.search_rounded),
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _search = v),
                      ),
                    ),
                    SizedBox(
                      width: 170,
                      child: DropdownButtonFormField<UserRole?>(
                        initialValue: _roleFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Role Filter',
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<UserRole?>(
                            value: null,
                            child: Text('All Roles'),
                          ),
                          ...UserRole.values.map(
                            (r) => DropdownMenuItem<UserRole?>(
                              value: r,
                              child: Text(r.label),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _roleFilter = v),
                      ),
                    ),
                    StatusBadge(
                      label: '$activeAdmins active Admin',
                      foreground: AppColors.purple,
                      background: AppColors.purpleSoft,
                      showDot: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  const EmptyStateView(
                    icon: Icons.manage_accounts_outlined,
                    title: 'No matching accounts',
                    description: 'Adjust the search or role filter.',
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < filtered.length; i++) ...[
                        if (i > 0) const Divider(height: 18),
                        _UserAccountRow(
                          user: filtered[i],
                          linkedMember: filtered[i].memberId != null
                              ? memberById[filtered[i].memberId]
                              : null,
                          onRoleChanged: (role) =>
                              _changeRole(filtered[i], role, actorName),
                          onToggleActive: () =>
                              _toggleActive(filtered[i], actorName),
                          onInspectAndLink: () =>
                              _openUserDetailsAndLinkDialog(
                            filtered[i],
                            members,
                            actorName,
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        );

        final auditCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Role & Account Audit History',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chronological log of demo role assignments and member links.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                if (audits.isEmpty)
                  const Text('No role changes recorded yet.')
                else
                  for (var i = 0; i < audits.take(12).length; i++) ...[
                    if (i > 0) const Divider(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 18,
                          color: AppColors.purple,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                audits[i].targetUserName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                audits[i].actionSummary,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${audits[i].changedBy} • ${Formatters.relativeTime(audits[i].timestamp)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
              ],
            ),
          ),
        );

        return SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'User & Role Management (Admin Only)',
                    subtitle:
                        'Assign ADMIN, ORGANIZER, or PLAYER roles, manage account status, and link player accounts to member records.',
                  ),
                  const SizedBox(height: 16),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: accountsCard),
                        const SizedBox(width: 20),
                        Expanded(flex: 4, child: auditCard),
                      ],
                    )
                  else
                    Column(
                      children: [
                        accountsCard,
                        const SizedBox(height: 18),
                        auditCard,
                      ],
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

class _UserAccountRow extends StatelessWidget {
  const _UserAccountRow({
    required this.user,
    required this.linkedMember,
    required this.onRoleChanged,
    required this.onToggleActive,
    required this.onInspectAndLink,
  });

  final DemoUser user;
  final Member? linkedMember;
  final ValueChanged<UserRole> onRoleChanged;
  final VoidCallback onToggleActive;
  final VoidCallback onInspectAndLink;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
                      StatusBadge(
                        label: user.isActive ? 'Active' : 'Inactive',
                        foreground:
                            user.isActive ? AppColors.green : AppColors.danger,
                        background: user.isActive
                            ? AppColors.greenSoft
                            : AppColors.dangerSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${user.username} • ${user.email}${linkedMember != null ? " • Linked: ${linkedMember!.memberCode} (${linkedMember!.fullName})" : ""}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 160,
              child: DropdownButtonFormField<UserRole>(
                initialValue: user.role,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Assign Role',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                items: UserRole.values
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.label),
                        ))
                    .toList(),
                onChanged: (r) {
                  if (r != null) onRoleChanged(r);
                },
              ),
            ),
            OutlinedButton.icon(
              onPressed: onInspectAndLink,
              icon: const Icon(Icons.link_rounded, size: 17),
              label: Text(
                linkedMember != null ? 'Change Member Link' : 'Link Member',
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor:
                    user.isActive ? AppColors.danger : AppColors.green,
              ),
              onPressed: onToggleActive,
              icon: Icon(
                user.isActive
                    ? Icons.person_off_outlined
                    : Icons.check_circle_outline_rounded,
                size: 17,
              ),
              label: Text(user.isActive ? 'Deactivate' : 'Activate'),
            ),
          ],
        ),
      ],
    );
  }
}
