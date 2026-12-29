import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/data/auth_validators.dart';
import '../data/user_profile.dart';
import 'profile_avatar.dart';

/// Complete LICENSIA User Profile & Editable Account Settings screen:
/// name, email, profile picture, preferred language, learning progress,
/// quiz history, bookmarks, and persisted account settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _orgController;
  late final TextEditingController _photoUrlController;

  String _selectedLanguage = 'English';
  String _selectedAvatar = 'navy_shield';
  bool _notificationsEnabled = true;
  bool _hydrated = false;
  bool _isSaving = false;
  String? _savedBanner;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _orgController = TextEditingController();
    _photoUrlController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hydrated) {
      final profile = AppStateScope.of(context).userProfile;
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _orgController.text = profile.organization;
      _photoUrlController.text = profile.photoUrl ?? '';
      _selectedLanguage = kSupportedLanguages.contains(profile.preferredLanguage)
          ? profile.preferredLanguage
          : 'English';
      _selectedAvatar = profile.avatarPresetId;
      _notificationsEnabled = profile.notificationsEnabled;
      _hydrated = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _orgController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveAccountSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _savedBanner = null;
    });
    final appState = AppStateScope.of(context);
    final urlText = _photoUrlController.text.trim();
    await appState.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      organization: _orgController.text,
      preferredLanguage: _selectedLanguage,
      avatarPresetId: _selectedAvatar,
      photoUrl: urlText.isEmpty ? null : urlText,
      clearPhotoUrl: urlText.isEmpty,
      notificationsEnabled: _notificationsEnabled,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _savedBanner = 'Profile & account settings saved.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final profile = appState.userProfile;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = profile.learningProgress;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: const Text('User Profile'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: profile.name,
                    subtitle: '${profile.email} • ${profile.organization}',
                    trailing: StatusChip(
                      label: profile.preferredLanguage,
                      tone: StatusTone.info,
                      icon: Icons.translate_rounded,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Hero Profile Identity + Learning Progress overview
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 360),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    children: [
                      SectionCard(
                        child: Row(
                          children: [
                            ProfileAvatar(profile: profile, radius: 36),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.name,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.email,
                                    style: textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusChip(
                                        label: appState.isGuest
                                            ? 'Guest Mode'
                                            : appState.isSignedIn
                                                ? 'Active Member'
                                                : 'Local Profile',
                                        tone: appState.isSignedIn
                                            ? StatusTone.success
                                            : StatusTone.info,
                                      ),
                                      StatusChip(
                                        label:
                                            '${profile.bookmarks.length} Bookmarks',
                                        tone: StatusTone.info,
                                        icon: Icons.bookmark_rounded,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.school_rounded,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Learning Progress',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: '${progress.completionPercent}%',
                                  tone: StatusTone.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress.completionRate,
                                minHeight: 10,
                                backgroundColor: colors.primaryContainer,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _MiniStat(
                                  icon: Icons.check_circle_outline_rounded,
                                  label:
                                      '${progress.completedModules}/${progress.totalModules} modules',
                                ),
                                _MiniStat(
                                  icon: Icons.local_fire_department_rounded,
                                  label: '${progress.streakDays}-day streak',
                                ),
                                _MiniStat(
                                  icon: Icons.schedule_rounded,
                                  label:
                                      '${progress.hoursLearned.toStringAsFixed(1)} hrs learned',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quiz History & Bookmarks
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 440),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    children: [
                      SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.quiz_rounded, color: colors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Quiz History',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: '${profile.quizHistory.length} Taken',
                                  tone: StatusTone.info,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (profile.quizHistory.isEmpty)
                              Text(
                                'No quizzes completed yet.',
                                style: textTheme.bodyMedium,
                              )
                            else
                              for (var i = 0;
                                  i < profile.quizHistory.length;
                                  i++) ...[
                                _QuizHistoryRow(entry: profile.quizHistory[i]),
                                if (i < profile.quizHistory.length - 1)
                                  const Divider(height: 16),
                              ],
                          ],
                        ),
                      ),
                      SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.bookmarks_rounded,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Saved Bookmarks',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: '${profile.bookmarks.length} Saved',
                                  tone: StatusTone.info,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (profile.bookmarks.isEmpty)
                              Text(
                                'No bookmarks saved yet.',
                                style: textTheme.bodyMedium,
                              )
                            else
                              for (var i = 0;
                                  i < profile.bookmarks.length;
                                  i++) ...[
                                _BookmarkRow(
                                  item: profile.bookmarks[i],
                                  onOpen: () => context
                                      .go(profile.bookmarks[i].routePath),
                                  onRemove: () => appState
                                      .removeBookmark(profile.bookmarks[i].id),
                                ),
                                if (i < profile.bookmarks.length - 1)
                                  const Divider(height: 16),
                              ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Editable Account Settings Form
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 520),
                  child: SectionCard(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.manage_accounts_rounded,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Editable Account Settings',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Update your name, email, profile picture, preferred language, and notifications.',
                            style: textTheme.bodyMedium,
                          ),
                          if (_savedBanner != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: LicensiaTheme.success
                                    .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: LicensiaTheme.success
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: LicensiaTheme.success,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _savedBanner!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: LicensiaTheme.success,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Text(
                            'Profile Picture Style',
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final preset in kAvatarPresets)
                                InkWell(
                                  key: ValueKey('avatar_preset_$preset'),
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () =>
                                      setState(() => _selectedAvatar = preset),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _selectedAvatar == preset
                                            ? colors.primary
                                            : Colors.transparent,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: ProfileAvatar(
                                      profile: profile.copyWith(
                                        avatarPresetId: preset,
                                        clearPhotoUrl: true,
                                      ),
                                      radius: 20,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          ResponsiveGrid(
                            mobileColumns: 1,
                            tabletColumns: 2,
                            desktopColumns: 2,
                            children: [
                              TextFormField(
                                key: const ValueKey('profile_name_field'),
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(Icons.person_outline_rounded),
                                ),
                                validator: AuthValidators.validateName,
                              ),
                              TextFormField(
                                key: const ValueKey('profile_email_field'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: AuthValidators.validateEmail,
                              ),
                              TextFormField(
                                key: const ValueKey('profile_org_field'),
                                controller: _orgController,
                                decoration: const InputDecoration(
                                  labelText: 'Organization / Workspace',
                                  prefixIcon: Icon(Icons.business_outlined),
                                ),
                              ),
                              DropdownButtonFormField<String>(
                                key: const ValueKey('profile_language_field'),
                                initialValue: _selectedLanguage,
                                decoration: const InputDecoration(
                                  labelText: 'Preferred Language',
                                  prefixIcon: Icon(Icons.translate_rounded),
                                ),
                                items: [
                                  for (final lang in kSupportedLanguages)
                                    DropdownMenuItem<String>(
                                      value: lang,
                                      child: Text(lang),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedLanguage = val);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const ValueKey('profile_photo_url_field'),
                            controller: _photoUrlController,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: 'Custom Profile Picture URL (optional)',
                              hintText: 'https://example.com/avatar.png',
                              prefixIcon: Icon(Icons.image_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Renewal & Legal Update Alerts'),
                            subtitle: const Text(
                              'Receive reminders for license expiries and compliance checks',
                            ),
                            value: _notificationsEnabled,
                            onChanged: (val) =>
                                setState(() => _notificationsEnabled = val),
                          ),
                          const SizedBox(height: 16),
                          LicensiaButton(
                            key: const ValueKey('profile_save_btn'),
                            label: 'Save Account Settings',
                            icon: Icons.save_rounded,
                            isLoading: _isSaving,
                            onPressed: _saveAccountSettings,
                          ),
                        ],
                      ),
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
        ),
      ],
    );
  }
}

class _QuizHistoryRow extends StatelessWidget {
  const _QuizHistoryRow({required this.entry});

  final QuizHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.topicTitle,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Score: ${entry.score}/${entry.totalQuestions} • ${entry.completedAt}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatusChip(
          label: '${entry.percentage}%',
          tone: entry.passed ? StatusTone.success : StatusTone.warning,
        ),
      ],
    );
  }
}

class _BookmarkRow extends StatelessWidget {
  const _BookmarkRow({
    required this.item,
    required this.onOpen,
    required this.onRemove,
  });

  final BookmarkItem item;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.category} • Saved ${item.savedAt}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        IconButton(
          key: ValueKey('remove_bookmark_${item.id}'),
          tooltip: 'Remove bookmark',
          icon: const Icon(Icons.bookmark_remove_outlined),
          onPressed: onRemove,
        ),
      ],
    );
  }
}
