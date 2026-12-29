import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/auth_service.dart';

/// Email verification screen allowing users to resend verification emails
/// and refresh their Firebase verification status.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isBusy = false;
  String? _statusMessage;

  Future<void> _resendEmail() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    final appState = AppStateScope.of(context);
    try {
      await appState.sendEmailVerification();
      if (!mounted) return;
      setState(
        () => _statusMessage = 'Verification email resent. Check your inbox.',
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _checkVerified() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    final appState = AppStateScope.of(context);
    try {
      final verified = await appState.refreshVerificationStatus();
      if (!mounted) return;
      if (verified) {
        context.go(AppRoutes.dashboard);
      } else {
        setState(
          () => _statusMessage =
              'Email not verified yet. Open the link in your inbox, then tap refresh.',
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signOut() async {
    final appState = AppStateScope.of(context);
    await appState.signOut();
    if (!mounted) return;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final email = appState.userEmail ?? 'your email address';

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AnimatedFadeSlide(
                child: SectionCard(
                  padding: const EdgeInsets.all(26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.mark_email_unread_rounded,
                        size: 52,
                        color: LicensiaTheme.primaryBlue,
                      ),
                      const SizedBox(height: 14),
                      const Center(
                        child: StatusChip(
                          label: 'Verification Required',
                          tone: StatusTone.warning,
                          icon: Icons.verified_outlined,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Verify your email address',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We sent a verification link to $email. Confirm your email to unlock full LICENSIA account protection.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _statusMessage!,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: LicensiaTheme.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      LicensiaButton(
                        key: const ValueKey('verify_refresh_btn'),
                        label: "I've Verified — Refresh",
                        icon: Icons.refresh_rounded,
                        isLoading: _isBusy,
                        onPressed: _checkVerified,
                      ),
                      const SizedBox(height: 10),
                      LicensiaButton(
                        key: const ValueKey('verify_resend_btn'),
                        label: 'Resend Verification Email',
                        icon: Icons.email_outlined,
                        variant: LicensiaButtonVariant.outline,
                        onPressed: _isBusy ? null : _resendEmail,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _signOut,
                        child: const Text('Sign out and return to Welcome'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
