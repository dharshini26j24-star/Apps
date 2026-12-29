import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/section_card.dart';
import '../data/auth_service.dart';
import '../data/auth_validators.dart';

/// Password reset screen backed by Firebase sendPasswordResetEmail.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final appState = AppStateScope.of(context);
    try {
      await appState.sendPasswordResetEmail(_emailController.text);
      if (!mounted) return;
      setState(() => _emailSent = true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AnimatedFadeSlide(
                child: SectionCard(
                  padding: const EdgeInsets.all(26),
                  child: _emailSent
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(
                              Icons.mark_email_read_rounded,
                              size: 48,
                              color: LicensiaTheme.success,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Reset Link Sent',
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'We sent password reset instructions to ${_emailController.text.trim()}. Check your inbox and follow the link to set a new password.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 22),
                            LicensiaButton(
                              label: 'Back to Sign In',
                              icon: Icons.login_rounded,
                              onPressed: () => context.go(AppRoutes.login),
                            ),
                          ],
                        )
                      : Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Forgot your password?',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Enter the email linked to your LICENSIA account and we will send a password reset link.',
                                style: textTheme.bodyMedium,
                              ),
                              if (_errorMessage != null) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: LicensiaTheme.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              TextFormField(
                                key: const ValueKey('forgot_email_field'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email address',
                                  hintText: 'you@organization.com',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: AuthValidators.validateEmail,
                              ),
                              const SizedBox(height: 20),
                              LicensiaButton(
                                key: const ValueKey('forgot_submit_btn'),
                                label: 'Send Reset Link',
                                icon: Icons.send_rounded,
                                isLoading: _isSubmitting,
                                onPressed: _handleReset,
                              ),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: () => context.go(AppRoutes.login),
                                child: const Text('Return to Sign In'),
                              ),
                            ],
                          ),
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
