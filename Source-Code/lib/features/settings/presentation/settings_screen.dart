import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/notifications_dialog.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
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
                      LicensiaButton(
                        key: const ValueKey('settings_notifications_btn'),
                        label: s.settingsNotificationsTitle,
                        icon: Icons.notifications_active_outlined,
                        variant: LicensiaButtonVariant.secondary,
                        onPressed: () =>
                            showLocalizedNotificationsDialog(context),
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
