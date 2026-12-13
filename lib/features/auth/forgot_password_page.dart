import 'package:berseri/core/components/app_back_button.dart';
import 'package:berseri/core/components/app_spacing.dart';
import 'package:berseri/core/components/brand.dart';
import 'package:berseri/core/components/custom_button.dart';
import 'package:berseri/core/components/custom_textfield.dart';
import 'package:berseri/features/auth/auth_errors.dart';
import 'package:berseri/features/auth/auth_paths.dart';
import 'package:berseri/features/auth/auth_repository.dart';
import 'package:berseri/features/auth/auth_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();

  bool _submitting = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final error = AuthRules.emailError(_emailController.text);
    if (error != null) {
      _showMessage(error);
      return;
    }

    setState(() => _submitting = true);

    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordResetEmail(_emailController.text.trim());
      if (!mounted) return;
      setState(() => _sent = true);
    } catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(loginPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = _emailController.text.trim();

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.lg,
            AppSpacing.gutter,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBackButton(),

              const SizedBox(height: AppSpacing.xxl),

              Text(
                'Forgot Password',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              Text(
                _sent
                    ? 'Check your inbox and open the reset link on this device '
                          'to choose a new password.'
                    : 'Enter the email address for your account and we will '
                          'send you a reset link.',
                style: BrandText.body(context),
              ),

              const SizedBox(height: AppSpacing.xxl),

              if (_sent) ...[
                _SentCard(email: email),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _sent = false),
                    child: const Text('Send another link'),
                  ),
                ),
              ] else ...[
                CustomTextfield(
                  label: 'Email address',
                  hint: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                ),
                const SizedBox(height: AppSpacing.xxxl),
                CustomButton(
                  text: 'Send reset link',
                  onPressed: _submit,
                  isLoading: _submitting,
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              Center(
                child: TextButton(
                  onPressed: _backToLogin,
                  child: const Text('Back to login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SentCard extends StatelessWidget {
  const _SentCard({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.mark_email_unread_outlined,
            color: BrandText.accent(context),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Reset link sent', style: BrandText.title(context)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            email.isEmpty ? 'Check your inbox.' : 'We sent it to $email.',
            style: BrandText.body(context),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'The link expires in one hour. Did not get it? Check spam, then '
            'send another link.',
            style: BrandText.body(context),
          ),
        ],
      ),
    );
  }
}
