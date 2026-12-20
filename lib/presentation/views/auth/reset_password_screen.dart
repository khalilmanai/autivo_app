import 'package:flutter/services.dart' show AutofillHints, TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/curved_background.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;
  const ResetPasswordScreen({required this.token, super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final authVM = context.watch<AuthViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(
        enableAnimation: false,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.gutter),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoint.formMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppButton(
                        isText: true,
                        width: AppIconSize.hero,
                        height: AppIconSize.hero,
                        onPressed: () => context.push('/login'),
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedArrowLeft01,
                          size: AppIconSize.md,
                        ),
                      ),
                    ),
                    const VGap(AppSpacing.md),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconBadge(
                        size: 56,
                        color: scheme.primary,
                        iconWidget: HugeIcon(
                          icon: HugeIcons.strokeRoundedSquareLock02,
                          size: AppIconSize.xl,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const VGap(AppSpacing.lg),
                    Text(
                      t.auth.resetPasswordTitle,
                      style: tt.h2.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.xs),
                    Text(t.auth.resetPasswordSubtitle, style: tt.muted),
                    const VGap(AppSpacing.xl),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              obscureText: true,
                              controller: _passwordController,
                              label: t.auth.newPassword,
                              textInputAction: TextInputAction.next,
                              validator: Validators.password,
                              prefixIcon: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: AppSpacing.sm,
                                  end: AppSpacing.xs,
                                ),
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedLockPassword,
                                  size: AppIconSize.sm,
                                  color: scheme.mutedForeground,
                                ),
                              ),
                              autofillHints: const [AutofillHints.newPassword],
                            ),
                            const VGap(AppSpacing.md),
                            AppTextField(
                              obscureText: true,
                              controller: _confirmPasswordController,
                              label: t.auth.confirmPassword,
                              textInputAction: TextInputAction.done,
                              validator: (v) => Validators.confirmPassword(
                                v,
                                _passwordController.text,
                              ),
                              onSubmitted: (_) => _submit(),
                              prefixIcon: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: AppSpacing.sm,
                                  end: AppSpacing.xs,
                                ),
                                child: HugeIcon(
                                  icon: HugeIcons.strokeRoundedLockKey,
                                  size: AppIconSize.sm,
                                  color: scheme.mutedForeground,
                                ),
                              ),
                            ),
                            const VGap(AppSpacing.lg),
                            AppPrimaryButton(
                              label: t.auth.resetPassword,
                              onPressed: authVM.isLoading ? null : _submit,
                              isLoading: authVM.isLoading,
                            ),
                            ErrorFeedback(error: authVM.error),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(duration: 240.ms).slideY(begin: .04, end: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final t = Translations.of(context);
    final ok = await context.read<AuthViewModel>().resetPassword(
      token: widget.token,
      password: _passwordController.text,
    );
    if (ok && mounted) {
      ShadToaster.of(context).show(
        ShadToast(description: Text(t.profile.passwordChanged)),
      );
      context.go('/login');
    }
  }
}
