import 'package:berseri/core/components/app_back_button.dart';
import 'package:berseri/core/components/app_spacing.dart';
import 'package:berseri/core/components/brand.dart';
import 'package:berseri/core/components/custom_button.dart';
import 'package:berseri/core/components/custom_textfield.dart';
import 'package:berseri/features/auth/auth_errors.dart';
import 'package:berseri/features/auth/auth_paths.dart';
import 'package:berseri/features/auth/auth_recovery.dart';
import 'package:berseri/features/auth/auth_repository.dart';
import 'package:berseri/features/auth/auth_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validationError() {
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.isEmpty || confirm.isEmpty) {
      return 'Please fill in every field.';
    }

    final passwordError = AuthRules.passwordError(password);
    if (passwordError != null) return passwordError;

    if (password != confirm) return 'New passwords do not match.';
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _requestNewLink() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error));
      return;
    }

    authRecovery.clear();
    if (!mounted) return;
    context.go(forgotPasswordPath);
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final error = _validationError();
    if (error != null) {
      _showMessage(error);
      return;
    }

    setState(() => _submitting = true);

    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(_passwordController.text);
      authRecovery.clear();
      if (!mounted) return;
      _showMessage('Password updated. You are signed in.');
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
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
                'Choose A New Password',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Set a new password for your account. You will stay signed in '
                'on this device.',
                style: BrandText.body(context),
              ),

              const SizedBox(height: AppSpacing.xxl),

              CustomTextfield(
                label: 'New password',
                hint: 'min. ${AuthRules.minPasswordLength} characters',
                controller: _passwordController,
                isPassword: true,
              ),

              const SizedBox(height: AppSpacing.xl),

              CustomTextfield(
                label: 'Confirm new password',
                hint: 're-enter your new password',
                controller: _confirmController,
                isPassword: true,
              ),

              const SizedBox(height: AppSpacing.xxxl),

              CustomButton(
                text: 'Save new password',
                onPressed: _submit,
                isLoading: _submitting,
              ),

              const SizedBox(height: AppSpacing.lg),

              Center(
                child: TextButton(
                  onPressed: _requestNewLink,
                  child: const Text('Request a new link'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
