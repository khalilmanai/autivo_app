import 'package:flutter/services.dart' show TextInputAction;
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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() { _emailController.dispose(); super.dispose(); }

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
            onPressed: () => context.pop(),
            child: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, size: AppIconSize.md),
          )).animate().fadeIn(),
          const VGap(AppSpacing.md),
          Container(width: 64, height: 64, decoration: BoxDecoration(color: scheme.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(AppRadius.lg)), child: Center(child: HugeIcon(icon: HugeIcons.strokeRoundedLockKey, size: AppIconSize.xl, color: scheme.primary))).animate(delay: 40.ms).fadeIn().scale(begin: const Offset(.95,.95), end: const Offset(1,1)),
          const VGap(AppSpacing.lg),
          Text(t.auth.resetPassword, style: tt.h2.copyWith(fontWeight: FontWeight.w800)).animate(delay: 60.ms).fadeIn(),
          const VGap(AppSpacing.xs),
          Text(t.auth.forgotPasswordSubtitle, style: tt.muted).animate(delay: 80.ms).fadeIn(),
          const VGap(AppSpacing.xl),
          AppCard(padding: const EdgeInsets.all(AppSpacing.lg), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppTextField(controller: _emailController, label: t.auth.email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.done, validator: Validators.email, prefixIcon: const Padding(padding: EdgeInsets.only(left: AppSpacing.sm, right: AppSpacing.xs), child: HugeIcon(icon: HugeIcons.strokeRoundedMail01, size: AppIconSize.sm)), onSubmitted: (_) => _submit()),
            const VGap(AppSpacing.lg),
            AppPrimaryButton(
              label: t.auth.sendResetLink,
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
    final authVM = context.read<AuthViewModel>();
    if (authVM.isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    final t = Translations.of(context);
    final ok = await authVM.forgotPassword(_emailController.text.trim());
    if (ok && mounted) {
      ShadToaster.of(context).show(ShadToast(description: Text(t.common.success)));
      context.pop();
    }
  }
}
