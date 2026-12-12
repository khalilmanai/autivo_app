import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});
  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _newEmailController = TextEditingController();
  final _currentPasswordForEmailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isChangingEmail = false;
  bool _isChangingPassword = false;

  @override
  void dispose() {
    for (final c in [_newEmailController,_currentPasswordForEmailController,_currentPasswordController,_newPasswordController,_confirmPasswordController]) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final userVM = context.watch<UserViewModel>();
    final authVM = context.watch<AuthViewModel>();
    final busy = userVM.isLoading || authVM.isLoading;

    return AppScaffold(
      title: t.profile.security,
      leading: AppButton(
        isText: true,
        width: 40,
        height: 40,
        onPressed: () => context.pop(),
        child: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, size: 20),
      ),
      body: ListView(padding: const EdgeInsets.all(AppSpacing.gutter), children: [
        _section(context, t.profile.changeEmail, t.profile.changeEmailTitle, HugeIcons.strokeRoundedMailEdit01, [
          Form(key: _emailFormKey, child: Column(children: [
            AppTextField(controller: _newEmailController, label: t.profile.newEmail, hint: t.auth.email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, validator: Validators.email, prefixIcon: const Padding(padding: EdgeInsets.only(left:12,right:8), child: HugeIcon(icon: HugeIcons.strokeRoundedMail01, size: 18))),
            const VGap(AppSpacing.md),
            AppTextField(obscureText: true, controller: _currentPasswordForEmailController, label: t.auth.currentPassword, textInputAction: TextInputAction.done, validator: (v)=>Validators.required(v, fieldName: t.auth.currentPassword), prefixIcon: const Padding(padding: EdgeInsets.only(left:12,right:8), child: HugeIcon(icon: HugeIcons.strokeRoundedLockPassword, size: 18))),
          ])),
          const VGap(AppSpacing.lg),
          AppPrimaryButton(
            label: t.common.save,
            onPressed: (_isChangingEmail || busy) ? null : _changeEmail,
            isLoading: _isChangingEmail || busy,
          ),
          ErrorFeedback(error: userVM.error),
        ]).animate().fadeIn(duration: 240.ms).slideY(begin: .04, end: 0),
        const VGap(AppSpacing.xl),
        _section(context, t.profile.changePassword, t.profile.changePasswordTitle, HugeIcons.strokeRoundedSquareLock02, [
          Form(key: _passwordFormKey, child: Column(children: [
            AppTextField(obscureText: true, controller: _currentPasswordController, label: t.auth.currentPassword, textInputAction: TextInputAction.next, validator: (v)=>Validators.required(v, fieldName: t.auth.currentPassword), prefixIcon: const Padding(padding: EdgeInsets.only(left:12,right:8), child: HugeIcon(icon: HugeIcons.strokeRoundedLockPassword, size: 18))),
            const VGap(AppSpacing.md),
            AppTextField(obscureText: true, controller: _newPasswordController, label: t.auth.newPassword, textInputAction: TextInputAction.next, validator: Validators.password, prefixIcon: const Padding(padding: EdgeInsets.only(left:12,right:8), child: HugeIcon(icon: HugeIcons.strokeRoundedLockKey, size: 18))),
            const VGap(AppSpacing.md),
            AppTextField(obscureText: true, controller: _confirmPasswordController, label: t.auth.confirmPassword, textInputAction: TextInputAction.done, validator: (v)=>Validators.confirmPassword(v, _newPasswordController.text), onSubmitted: (_) => _changePassword(), prefixIcon: const Padding(padding: EdgeInsets.only(left:12,right:8), child: HugeIcon(icon: HugeIcons.strokeRoundedLockKey, size: 18))),
          ])),
          const VGap(AppSpacing.lg),
          AppPrimaryButton(
            label: t.profile.changePassword,
            onPressed: (_isChangingPassword || busy) ? null : _changePassword,
            isLoading: _isChangingPassword || busy,
          ),
          ErrorFeedback(error: userVM.error),
        ]).animate(delay: 60.ms).fadeIn().slideY(begin: .04, end: 0),
        const VGap(AppSpacing.xl),
      ]),
    );
  }

  Widget _section(BuildContext context, String title, String subtitle, dynamic icon, List<Widget> children) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return AppCard(padding: const EdgeInsets.all(AppSpacing.lg), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: scheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)), child: Center(child: HugeIcon(icon: icon, size: 20, color: scheme.primary))), const HGap(12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: tt.large.copyWith(fontWeight: FontWeight.w800)), Text(subtitle, style: tt.muted)]))]),
      const VGap(AppSpacing.lg),
      ...children,
    ]));
  }

  Future<void> _changeEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    setState(() => _isChangingEmail = true);
    final ok = await context.read<UserViewModel>().changeEmail(newEmail: _newEmailController.text.trim(), currentPassword: _currentPasswordForEmailController.text);
    if (!mounted) return;
    setState(() => _isChangingEmail = false);
    final t = Translations.of(context);
    if (ok) {
      ShadToaster.of(context).show(ShadToast(description: Text(t.profile.emailChanged)));
      _newEmailController.clear(); _currentPasswordForEmailController.clear();
    } else {
      _showError(
        localizeApiException(context.read<UserViewModel>().error, t),
      );
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    setState(() => _isChangingPassword = true);
    final ok = await context.read<UserViewModel>().changePassword(currentPassword: _currentPasswordController.text, newPassword: _newPasswordController.text);
    if (!mounted) return;
    setState(() => _isChangingPassword = false);
    final t = Translations.of(context);
    if (ok) {
      ShadToaster.of(context).show(ShadToast(description: Text(t.profile.passwordChanged)));
      _currentPasswordController.clear(); _newPasswordController.clear(); _confirmPasswordController.clear();
    } else {
      _showError(
        localizeApiException(context.read<UserViewModel>().error, t),
      );
    }
  }

  void _showError(String? message) {
    ShadToaster.of(context).show(ShadToast.destructive(description: Text(message ?? Translations.of(context).common.error)));
  }
}
