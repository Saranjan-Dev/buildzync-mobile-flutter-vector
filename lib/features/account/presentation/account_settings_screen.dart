import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/state/session_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/user_profile.dart';
import '../../../shared/widgets/state_views.dart';
import '../../auth/application/auth_notifier.dart';
import '../application/account_provider.dart';

/// `OWN-SCR-033` — Account, Profile & App Settings (`/account`).
class AccountSettingsScreen extends ConsumerStatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  ConsumerState<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends ConsumerState<AccountSettingsScreen> {
  Future<void> _openEditProfileSheet(UserProfile profile) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: profile.name);
    final phoneCtrl = TextEditingController(text: profile.phone);
    final addressCtrl = TextEditingController(text: profile.address);
    final nicCtrl = TextEditingController(text: profile.nicNumber);
    var isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusCard),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space20,
                AppTokens.space20,
                MediaQuery.of(sheetContext).viewInsets.bottom +
                    AppTokens.space24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Edit Owner Profile',
                        style: AppTypography.sectionHeading,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('account_edit_name_field'),
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name cannot be empty.'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        key: const Key('account_edit_phone_field'),
                        controller: phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Mobile Number',
                        ),
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        controller: addressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Primary Address',
                        ),
                      ),
                      const SizedBox(height: AppTokens.space12),
                      TextFormField(
                        controller: nicCtrl,
                        decoration: const InputDecoration(
                          labelText: 'NIC Number',
                        ),
                      ),
                      const SizedBox(height: AppTokens.space16),
                      ElevatedButton(
                        key: const Key('account_edit_save_button'),
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                setModalState(() => isSaving = true);
                                try {
                                  await ref
                                      .read(accountActionsProvider.notifier)
                                      .updateProfile(
                                        name: nameCtrl.text,
                                        phone: phoneCtrl.text,
                                        address: addressCtrl.text,
                                        nicNumber: nicCtrl.text,
                                      );
                                  if (!sheetContext.mounted) return;
                                  Navigator.of(sheetContext).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Profile updated.'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (sheetContext.mounted) {
                                    setModalState(() => isSaving = false);
                                  }
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                }
                              },
                        child: Text(isSaving ? 'Saving...' : 'Save Changes'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    nicCtrl.dispose();
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out of BuildZync?'),
        content: const Text(
          'You will return to the welcome screen and need to sign in again to access active projects.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('account_sign_out_confirm_button'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }

  void _showSupportDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('BuildZync Support Desk'),
        content: const Text(
          'For account verification, tender disputes, or technical assistance, contact support@buildzync.lk or +94 11 234 5678 (Mon–Sat, 8:30 AM – 6:00 PM).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final currentLocale = AppLocale.fromCode(session.localeCode);

    if (!session.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Account & Settings')),
        body: ListView(
          padding: const EdgeInsets.all(AppTokens.space16),
          children: [
            Card(
              color: AppColors.primaryLight,
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Guest Browsing Mode',
                      style: AppTypography.sectionHeading,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    const Text(
                      'Sign in or register as a Project Owner to create project briefs, invite CIDA contractors, and manage active builds.',
                      style: AppTypography.secondaryBody,
                    ),
                    const SizedBox(height: AppTokens.space16),
                    ElevatedButton.icon(
                      key: const Key('account_guest_signin_button'),
                      onPressed: () =>
                          context.push(AppRoutes.authPath(mode: 'login')),
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Sign In / Register'),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    OutlinedButton(
                      onPressed: () => context.go(AppRoutes.welcome),
                      child: const Text('Back to Welcome'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            _LanguageSwitcherCard(
              currentLocale: currentLocale,
              onChanged: (code) => ref
                  .read(accountActionsProvider.notifier)
                  .updateLanguage(code),
            ),
          ],
        ),
      );
    }

    final profileAsync = ref.watch(accountProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Account & Settings')),
      body: profileAsync.when(
        loading: () => const LoadingStateView(message: 'Loading profile...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(accountProfileProvider),
        ),
        data: (profile) {
          final effectiveName = session.user?.name.isNotEmpty == true
              ? session.user!.name
              : profile.name;
          final effectiveEmail = session.user?.email.isNotEmpty == true
              ? session.user!.email
              : profile.email;
          final effectiveProfile = profile.copyWith(
            name: effectiveName,
            email: effectiveEmail,
          );
          final initial = effectiveName.isNotEmpty
              ? effectiveName[0].toUpperCase()
              : 'O';

          return ListView(
            padding: const EdgeInsets.all(AppTokens.space16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              initial,
                              style: AppTypography.sectionHeading.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTokens.space16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  effectiveProfile.name,
                                  style: AppTypography.sectionHeading,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  effectiveProfile.email,
                                  style: AppTypography.secondaryBody,
                                ),
                                if (effectiveProfile.phone.isNotEmpty)
                                  Text(
                                    effectiveProfile.phone,
                                    style: AppTypography.caption,
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: const Key('account_edit_profile_button'),
                            tooltip: 'Edit Profile',
                            onPressed: () =>
                                _openEditProfileSheet(effectiveProfile),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                      if (effectiveProfile.address.isNotEmpty ||
                          effectiveProfile.nicNumber.isNotEmpty) ...[
                        const Divider(height: AppTokens.space20),
                        if (effectiveProfile.address.isNotEmpty)
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              Expanded(
                                child: Text(
                                  effectiveProfile.address,
                                  style: AppTypography.caption,
                                ),
                              ),
                            ],
                          ),
                        if (effectiveProfile.nicNumber.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.space4),
                          Row(
                            children: [
                              const Icon(
                                Icons.badge_outlined,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              Text(
                                'NIC: ${effectiveProfile.nicNumber}',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              _LanguageSwitcherCard(
                currentLocale: currentLocale,
                onChanged: (code) => ref
                    .read(accountActionsProvider.notifier)
                    .updateLanguage(code),
              ),
              const SizedBox(height: AppTokens.space12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.security_outlined,
                        color: AppColors.navy,
                      ),
                      title: const Text(
                        'Security & Session',
                        style: AppTypography.cardTitle,
                      ),
                      subtitle: const Text(
                        'Authenticated Project Owner session with secure token storage.',
                        style: AppTypography.caption,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.support_agent_outlined,
                        color: AppColors.info,
                      ),
                      title: const Text(
                        'Support Desk',
                        style: AppTypography.cardTitle,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _showSupportDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space20),
              OutlinedButton.icon(
                key: const Key('account_sign_out_button'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                onPressed: _confirmSignOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out'),
              ),
              const SizedBox(height: AppTokens.space24),
            ],
          );
        },
      ),
    );
  }
}

class _LanguageSwitcherCard extends StatelessWidget {
  const _LanguageSwitcherCard({
    required this.currentLocale,
    required this.onChanged,
  });

  final AppLocale currentLocale;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('App Language', style: AppTypography.cardTitle),
            const SizedBox(height: AppTokens.space4),
            const Text(
              'Switch interface language across English, தமிழ், and සිංහල.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppTokens.space12),
            Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              children: AppLocale.values.map((locale) {
                return ChoiceChip(
                  key: Key('account_lang_${locale.code}'),
                  label: Text(locale.displayLabel),
                  selected: currentLocale == locale,
                  selectedColor: AppColors.primaryLight,
                  onSelected: (_) => onChanged(locale.code),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
