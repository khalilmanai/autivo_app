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
  void dispose() { _passwordController.dispose(); _confirmPasswordController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final authVM = context.watch<AuthViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return ColoredBox(
      color: scheme.background,
      child: CurvedBackground(enableAnimation: false, child: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppBreakpoint.formMaxWidth), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(alignment: AlignmentDirectional.centerStart, child: AppButton(
            isText: true,
            width: AppIconSize.hero,
            height: AppIconSize.hero,
            onPressed: () => context.push('/login'),
            child: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, size: AppIconSize.md),
          )).animate().fadeIn(),
          const VGap(AppSpacing.md),
          Container(width: 64, height: 64, decoration: BoxDecoration(color: scheme.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(AppRadius.lg)), child: Center(child: HugeIcon(icon: HugeIcons.strokeRoundedSquareLock02, size: AppIconSize.xl, color: scheme.primary))).animate(delay: 40.ms).fadeIn(),
          const VGap(AppSpacing.lg),
          Text(t.auth.resetPasswordTitle, style: tt.h2.copyWith(fontWeight: FontWeight.w800)).animate(delay: 60.ms).fadeIn(),
          const VGap(AppSpacing.xs),
          Text(t.auth.resetPasswordSubtitle, style: tt.muted).animate(delay: 80.ms).fadeIn(),
          const VGap(AppSpacing.xl),
          AppCard(padding: const EdgeInsets.all(AppSpacing.lg), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppTextField(obscureText: true, controller: _passwordController, label: t.auth.newPassword, textInputAction: TextInputAction.next, validator: Validators.password, prefixIcon: const Padding(padding: EdgeInsets.only(left: AppSpacing.sm, right: AppSpacing.xs), child: HugeIcon(icon: HugeIcons.strokeRoundedLockPassword, size: AppIconSize.sm)), autofillHints: const [AutofillHints.newPassword]),
            const VGap(AppSpacing.md),
            AppTextField(obscureText: true, controller: _confirmPasswordController, label: t.auth.confirmPassword, textInputAction: TextInputAction.done, validator: (v) => Validators.confirmPassword(v, _passwordController.text), prefixIcon: const Padding(padding: EdgeInsets.only(left: AppSpacing.sm, right: AppSpacing.xs), child: HugeIcon(icon: HugeIcons.strokeRoundedLockKey, size: AppIconSize.sm))),
            const VGap(AppSpacing.lg),
            AppPrimaryButton(
              label: t.auth.resetPassword,
              onPressed: authVM.isLoading ? null : _submit,
              isLoading: authVM.isLoading,
            ),
            ErrorFeedback(error: authVM.error),
          ]))).animate(delay: 120.ms).fadeIn().slideY(begin: .05, end: 0),
        ]))),
      ))),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final t = Translations.of(context);
    final ok = await context.read<AuthViewModel>().resetPassword(token: widget.token, password: _passwordController.text);
    if (ok && mounted) {
      ShadToaster.of(context).show(ShadToast(description: Text(t.profile.passwordChanged)));
      context.go('/login');
    }
  }
}
