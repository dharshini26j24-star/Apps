import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/firebase_database_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/notifications_dialog.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/voice_navigation_sheet.dart';
import '../../profile/presentation/profile_avatar.dart';

/// Application settings: account/logout, theme persistence, and diagnostics.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final layout = ResponsiveLayout.of(context);
    final user = appState.currentUser;
    final profile = appState.userProfile;
    final s = AppStrings.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: ResponsiveLayout.pagePadding(context),
            children: [
              AnimatedFadeSlide(
                child: PageHeader(
                  title: s.navSettings,
                  subtitle:
                      'Manage your account session, language, display theme, and notifications.',
                ),
              ),
              const SizedBox(height: 18),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 380),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.settingsLanguageTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.settingsLanguageSubtitle,
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      const LanguageSwitcher(),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          LicensiaButton(
                            key: const ValueKey('settings_notifications_btn'),
                            label: s.settingsNotificationsTitle,
                            icon: Icons.notifications_active_outlined,
                            variant: LicensiaButtonVariant.secondary,
                            onPressed: () =>
                                showLocalizedNotificationsDialog(context),
                          ),
                          LicensiaButton(
                            key: const ValueKey(
                                'settings_notification_center_btn'),
                            label: appState.notificationPrefs.masterEnabled
                                ? 'Reminder Settings (${appState.notificationPrefs.enabledCategoryCount}/4 On)'
                                : 'Reminder Settings (Paused)',
                            icon: Icons.tune_rounded,
                            onPressed: () =>
                                context.push(AppRoutes.notifications),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 420),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Account & Session',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusChip(
                            label: user == null
                                ? 'Signed Out'
                                : user.isGuest
                                    ? 'Guest Access'
                                    : user.emailVerified
                                        ? 'Verified'
                                        : 'Unverified',
                            tone: user == null
                                ? StatusTone.info
                                : user.isGuest
                                    ? StatusTone.warning
                                    : user.emailVerified
                                        ? StatusTone.success
                                        : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ProfileAvatar(profile: profile, radius: 22),
                        title: Text(user?.displayName ?? profile.name),
                        subtitle: Text(
                          '${user?.email ?? profile.email} • ${profile.preferredLanguage} • ${appState.authProviderLabel}',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          LicensiaButton(
                            key: const ValueKey('settings_open_profile_btn'),
                            label: s.btnOpenProfile,
                            icon: Icons.manage_accounts_rounded,
                            onPressed: () => context.push(AppRoutes.profile),
                          ),
                          if (user == null || user.isGuest)
                            LicensiaButton(
                              label: 'Sign In / Register',
                              icon: Icons.login_rounded,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () => context.push(AppRoutes.login),
                            ),
                          if (user != null &&
                              !user.isGuest &&
                              !user.emailVerified)
                            LicensiaButton(
                              label: 'Verify Email',
                              icon: Icons.mark_email_unread_outlined,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () =>
                                  context.push(AppRoutes.verifyEmail),
                            ),
                          if (user != null)
                            LicensiaButton(
                              key: const ValueKey('settings_logout_btn'),
                              label: s.btnLogout,
                              icon: Icons.logout_rounded,
                              variant: LicensiaButtonVariant.outline,
                              onPressed: () async {
                                await appState.signOut();
                                if (context.mounted) {
                                  context.go(AppRoutes.welcome);
                                }
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 480),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.settingsAppearance,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {appState.themeMode},
                        onSelectionChanged: (selection) {
                          appState.setThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 510),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.accessibility_new_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Accessibility & Assistive Tools',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          StatusChip(
                            label: '${(appState.fontScale * 100).round()}% Font',
                            tone: StatusTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Adjust font scale, enable WCAG high-contrast colors, configure Text-to-Speech speed, and use voice-friendly navigation.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Adjustable Font Size',
                        style: textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            key: const ValueKey('font_scale_small'),
                            label: const Text('Small (90%)'),
                            selected: (appState.fontScale - 0.9).abs() < 0.03,
                            onSelected: (_) => appState.setFontScale(0.9),
                          ),
                          ChoiceChip(
                            key: const ValueKey('font_scale_normal'),
                            label: const Text('Normal (100%)'),
                            selected: (appState.fontScale - 1.0).abs() < 0.03,
                            onSelected: (_) => appState.setFontScale(1.0),
                          ),
                          ChoiceChip(
                            key: const ValueKey('font_scale_large'),
                            label: const Text('Large (120%)'),
                            selected: (appState.fontScale - 1.2).abs() < 0.03,
                            onSelected: (_) => appState.setFontScale(1.2),
                          ),
                          ChoiceChip(
                            key: const ValueKey('font_scale_xlarge'),
                            label: const Text('Extra Large (135%)'),
                            selected: (appState.fontScale - 1.35).abs() < 0.03,
                            onSelected: (_) => appState.setFontScale(1.35),
                          ),
                        ],
                      ),
                      Slider(
                        key: const ValueKey('font_scale_slider'),
                        value: appState.fontScale,
                        min: 0.85,
                        max: 1.4,
                        divisions: 11,
                        label: '${(appState.fontScale * 100).round()}%',
                        onChanged: (v) => appState.setFontScale(v),
                      ),
                      const Divider(height: 16),
                      SwitchListTile(
                        key: const ValueKey('high_contrast_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text('High-Contrast Colour Mode (WCAG AAA)'),
                        subtitle: const Text(
                          'Boosts text, button, and border contrast for low-vision clarity',
                        ),
                        value: appState.highContrast,
                        onChanged: (val) => appState.setHighContrast(val),
                      ),
                      const Divider(height: 16),
                      Text(
                        'Text-to-Speech Rate (${(appState.speechRate * 100).round()}%)',
                        style: textTheme.labelLarge,
                      ),
                      Slider(
                        key: const ValueKey('tts_rate_slider'),
                        value: appState.speechRate,
                        min: 0.3,
                        max: 1.0,
                        divisions: 7,
                        label: '${(appState.speechRate * 100).round()}%',
                        onChanged: (v) => appState.setSpeechRate(v),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          SpeakButton(
                            key: const ValueKey('settings_tts_test_btn'),
                            text: appState.isTamil
                                ? 'LICENSIA சட்ட விழிப்புணர்வு மற்றும் உரிம செயலிக்கு வரவேற்கிறோம்.'
                                : 'Welcome to LICENSIA. Text-to-speech accessibility is active.',
                          ),
                          LicensiaButton(
                            key: const ValueKey('settings_voice_nav_btn'),
                            label: 'Voice Navigation',
                            icon: Icons.mic_rounded,
                            variant: LicensiaButtonVariant.secondary,
                            onPressed: () =>
                                showVoiceNavigationDialog(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 525),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            appState.syncStatus.isOnline
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_off_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Offline Storage & Firebase Sync',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          StatusChip(
                            label: appState.syncStatus.isOnline
                                ? 'Online'
                                : 'Offline',
                            tone: appState.syncStatus.isOnline
                                ? StatusTone.success
                                : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${appState.syncStatus.backendLabel} • '
                        '${appState.downloadedLessonCount}/9 lessons offline • '
                        '${appState.syncStatus.pendingChanges} pending sync'
                        '${appState.syncStatus.lastSyncedAt != null ? ' • Synced ${appState.syncStatus.lastSyncedAt}' : ''}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        key: const ValueKey('offline_mode_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Offline Reading Mode'),
                        subtitle: const Text(
                          'Queue learning progress & quiz scores locally; auto-syncs to Firebase when back online',
                        ),
                        value: appState.isOfflineMode,
                        onChanged: (offline) =>
                            appState.setManualOfflineMode(offline),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          LicensiaButton(
                            key: const ValueKey('settings_sync_now_btn'),
                            label: 'Sync Now',
                            icon: Icons.sync_rounded,
                            isLoading: appState.syncStatus.isSyncing,
                            onPressed: appState.isOfflineMode
                                ? null
                                : () => appState.syncNow(),
                          ),
                          LicensiaButton(
                            label: 'Download All Lessons',
                            icon: Icons.download_for_offline_rounded,
                            variant: LicensiaButtonVariant.secondary,
                            onPressed: () =>
                                appState.downloadAllLessonsForOffline(),
                          ),
                          if (appState.downloadedLessonCount > 0)
                            LicensiaButton(
                              label: 'Clear Downloads',
                              icon: Icons.delete_outline_rounded,
                              variant: LicensiaButtonVariant.outline,
                              onPressed: () =>
                                  appState.clearDownloadedLessons(),
                            ),
                        ],
                      ),
                      const Divider(height: 22),
                      Text(
                        'Firebase Stack: Auth • Cloud Firestore (7 Collections) • Storage • Cloud Functions',
                        style: textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final col in FirestoreCollections.all)
                            StatusChip(label: col, tone: StatusTone.info),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          LicensiaButton(
                            key: const ValueKey('settings_seed_db_btn'),
                            label: 'Seed 7 Collections',
                            icon: Icons.storage_rounded,
                            variant: LicensiaButtonVariant.secondary,
                            onPressed: () async {
                              final counts =
                                  await appState.seedFirebaseCollections();
                              if (!context.mounted) return;
                              final totalDocs = counts.values
                                  .fold<int>(0, (sum, n) => sum + n);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Synced all ${counts.length} Firestore collections ($totalDocs documents).',
                                    ),
                                  ),
                                );
                            },
                          ),
                          LicensiaButton(
                            key: const ValueKey('settings_storage_backup_btn'),
                            label: 'Backup to Storage',
                            icon: Icons.cloud_upload_outlined,
                            variant: LicensiaButtonVariant.outline,
                            onPressed: () async {
                              final asset = await appState
                                  .exportProfileBackupToStorage();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Saved backup to Firebase Storage (${asset.storagePath}).',
                                    ),
                                  ),
                                );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 540),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Runtime & Architecture',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.devices_rounded),
                        title: const Text('Target & Viewport'),
                        subtitle: Text(
                          '${AppConfig.platformLabel} • ${AppConfig.layoutLabel(layout)} • v${AppConfig.appVersion}',
                        ),
                      ),
                      const Divider(height: 12),
                      ListTile(
                        key: const ValueKey('settings_admin_portal_tile'),
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.admin_panel_settings_outlined),
                        title: const Text('Administrator Portal (RBAC)'),
                        subtitle: Text(
                          'Separate role-protected console for users, lessons, licences, materials & quizzes • Role: ${appState.currentRoleLabel}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.admin),
                      ),
                      const Divider(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('LICENSIA Introduction'),
                        subtitle: const Text(
                          'View purpose, benefits, and legal awareness objectives',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.go(AppRoutes.welcome),
                      ),
                      const Divider(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.water_drop_outlined),
                        title: const Text('Legacy RainWater Module'),
                        subtitle: const Text(
                          'Preserved starter application from template',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.legacyRainwater),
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
  }
}
