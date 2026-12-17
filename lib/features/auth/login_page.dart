import 'package:berseri/core/components/app_radius.dart';
import 'package:berseri/core/components/app_spacing.dart';
import 'package:berseri/core/components/brand.dart';
import 'package:berseri/core/components/custom_button.dart';
import 'package:berseri/core/components/custom_logo.dart';
import 'package:berseri/core/components/custom_textfield.dart';
import 'package:berseri/features/auth/auth_errors.dart';
import 'package:berseri/features/auth/auth_notice.dart';
import 'package:berseri/features/auth/auth_paths.dart';
import 'package:berseri/features/auth/auth_repository.dart';
import 'package:berseri/features/auth/auth_rules.dart';
import 'package:berseri/features/auth/google_sign_in_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  bool _googleSubmitting = false;

  String? _notice;
  bool _noticeIsError = true;
  final _noticeKey = GlobalKey();

  bool get _busy => _submitting || _googleSubmitting;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;

    final error =
        AuthRules.emailError(_emailController.text) ??
        (_passwordController.text.isEmpty
            ? 'Please enter your password.'
            : null);

    if (error != null) {
      _showMessage(error);
      return;
    }

    setState(() {
      _submitting = true;
      _notice = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;

    setState(() {
      _googleSubmitting = true;
      _notice = null;
    });

    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      context.go('/');
    } on GoogleSignInCancelled {
      // The user dismissed the account picker; leave the form untouched.
    } catch (error) {
      if (!mounted) return;
      _showMessage(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _googleSubmitting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    setState(() {
      _notice = message;
      _noticeIsError = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final noticeContext = _noticeKey.currentContext;
      if (!mounted || noticeContext == null) return;
      Scrollable.ensureVisible(
        noticeContext,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        alignment: 0.2,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),

                  const Center(child: BerseriMark(size: 48)),

                  const SizedBox(height: 40),

                  RichText(
                    text: TextSpan(
                      style: BrandText.headline(context, fontSize: 28),
                      children: [
                        const TextSpan(text: 'Know Your Skin '),
                        TextSpan(
                          text: 'Better',
                          style: TextStyle(color: scheme.primary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    'Discover what your skin truly needs.',
                    style: BrandText.body(context),
                  ),

                  if (_notice != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AuthNotice(
                      key: _noticeKey,
                      message: _notice!,
                      isError: _noticeIsError,
                    ),
                  ],

                  const SizedBox(height: 36),

                  CustomTextfield(
                    label: 'Email address',
                    hint: 'name@example.com',
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailController,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  CustomTextfield(
                    label: 'Password',
                    hint: 'min. 8 characters with 1 unique character',
                    controller: _passwordController,
                    isPassword: true,
                    labelAction: GestureDetector(
                      onTap: () => context.push(forgotPasswordPath),
                      child: Text(
                        'Forgot?',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: BrandText.accent(context),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  CustomButton(
                    text: 'Login',
                    onPressed: _googleSubmitting ? null : _submit,
                    isLoading: _submitting,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Text(
                          'or continue with',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      Expanded(
                        child: _SocialButton(
                          label: 'Google',
                          isLoading: _googleSubmitting,
                          onTap: _busy ? null : _signInWithGoogle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: _SocialButton(
                          label: 'Apple',
                          onTap: _busy
                              ? null
                              : () {
                                  // TODO: Apple sign-in
                                },
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'New to Berseri? ',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => context.go('/auth/register'),
                                child: Text(
                                  'Create an account',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: BrandText.accent(context),
                                    decoration: TextDecoration.underline,
                                    decorationColor: BrandText.accent(context),
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        child: SizedBox(
          height: 50,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.primary,
                    ),
                  )
                : Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
