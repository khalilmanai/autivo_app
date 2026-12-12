import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/index.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart' show StringExtensions;
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/user.dart' show UserProfile;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<UserViewModel>().loadProfile(),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final userVM = context.watch<UserViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return AppScaffold(
      title: t.profile.profile,
      actions: [
        AppButton(
          isText: true,
          width: 40,
          height: 40,
          onPressed: () => context.push('/profile/settings'),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedSettings02,
            size: 20,
          ),
        ),
      ],
      body: userVM.isLoading && userVM.user == null
          ? const Center(child: AppLoader())
          : userVM.user == null
          ? EmptyState(
              title: t.common.couldNotLoadRecord,
              icon: LucideIcons.userX,
              action: AppButton(
                onPressed: () => userVM.loadProfile(),
                label: t.common.retry,
              ),
            )
          : AppRefresh(
              onRefresh: () => userVM.loadProfile(),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.gutter),
                children: [
                  _header(context, userVM.user!, scheme, tt, t)
                      .animate()
                      .fadeIn(duration: 260.ms)
                      .slideY(begin: .04, end: 0),
                  const VGap(AppSpacing.xl),
                  Text(
                    t.profile.settings,
                    style: tt.large.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const VGap(AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _menu(
                          context,
                          HugeIcons.strokeRoundedUserEdit01,
                          t.profile.profile,
                          '${userVM.user!.firstName} ${userVM.user!.lastName}'
                              .trim(),
                          _showEditProfileSheet,
                        ),
                        const ShadSeparator.horizontal(),
                        _menu(
                          context,
                          HugeIcons.strokeRoundedSettings02,
                          t.profile.settings,
                          t.profile.preferences,
                          () => context.push('/profile/settings'),
                        ),
                        const ShadSeparator.horizontal(),
                        _menu(
                          context,
                          HugeIcons.strokeRoundedSecurityCheck,
                          t.profile.security,
                          t.profile.changePassword,
                          () => context.push('/profile/security'),
                        ),
                      ],
                    ),
                  ).animate(delay: 60.ms).fadeIn().slideY(begin: .04, end: 0),
                  const VGap(AppSpacing.xl),
                  Text(
                    t.profile.contactSupport,
                    style: tt.large.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const VGap(AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _menu(
                          context,
                          HugeIcons.strokeRoundedHelpCircle,
                          t.profile.contactSupport,
                          kSupportEmail,
                          _contactSupport,
                        ),
                        const ShadSeparator.horizontal(),
                        _menu(
                          context,
                          HugeIcons.strokeRoundedInformationCircle,
                          t.profile.about,
                          t.profile.version,
                          () => _showAboutDialog(context),
                        ),
                      ],
                    ),
                  ).animate(delay: 100.ms).fadeIn(),
                  const VGap(AppSpacing.xl),
                  AppDestructiveButton(
                    label: t.profile.logout,
                    onPressed: () => _confirmLogout(context),
                  ).animate(delay: 140.ms).fadeIn(),
                  const VGap(AppSpacing.xl),
                ],
              ),
            ),
    );
  }

  Widget _header(
    BuildContext context,
    UserProfile user,
    ShadColorScheme scheme,
    ShadTextTheme tt,
    Translations t,
  ) {
    return HeroCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showAvatarSheet,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.muted,
                    border: Border.all(color: scheme.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: user.avatar != null && user.avatar!.isNotEmpty
                      ? Image.network(
                          user.avatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Center(
                            child: Text(_initials(user.fullName), style: tt.h3),
                          ),
                        )
                      : Center(
                          child: Text(_initials(user.fullName), style: tt.h3),
                        ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.background, width: 2),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedCamera01,
                      size: 14,
                      color: scheme.primaryForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const VGap(AppSpacing.md),
          Text(
            user.fullName,
            style: tt.h3.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const VGap(4),
          Text(user.email, style: tt.muted, textAlign: TextAlign.center),
          const VGap(AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              AppBadge(outline: true, label: user.authProvider.capitalize()),
              if (user.isEmailVerified) AppBadge(label: t.common.active),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menu(
    BuildContext context,
    dynamic icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return AppButton(
      isText: true,
      onPressed: onTap,
      width: double.infinity,
      height: 72,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: HugeIcon(icon: icon, size: 20, color: scheme.primary),
              ),
            ),
            const HGap(AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: tt.small.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: tt.muted.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 16,
              color: scheme.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    final userVM = context.read<UserViewModel>();
    final ok = await userVM.uploadAvatar(image);
    if (!mounted) return;
    _toast(ok ? Translations.of(context).common.updated : _err(userVM));
  }

  Future<void> _removeAvatar() async {
    final userVM = context.read<UserViewModel>();
    final ok = await userVM.deleteAvatar();
    if (!mounted) return;
    _toast(ok ? Translations.of(context).common.updated : _err(userVM));
  }

  String _err(UserViewModel vm) {
    final e = vm.error;
    return e == null
        ? Translations.of(context).common.error
        : localizeApiError(
            e.code,
            Translations.of(context),
            fallback: Translations.of(context).errors.unknownError,
          );
  }

  void _toast(String msg) {
    if (mounted) {
      ShadToaster.of(context).show(ShadToast(description: Text(msg)));
    }
  }

  Future<void> _contactSupport() async {
    final uri = Uri(scheme: 'mailto', path: kSupportEmail);
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        _toast(Translations.of(context).common.error);
      }
    } catch (_) {
      if (mounted) _toast(Translations.of(context).common.error);
    }
  }

  void _showAvatarSheet() {
    final t = Translations.of(context);
    final user = context.read<UserViewModel>().user;
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.profile.avatar, style: ShadTheme.of(ctx).textTheme.h4),
              const VGap(AppSpacing.md),
              AppPrimaryButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _pickAvatar();
                },
                label: t.common.uploadPhoto,
              ),
              if (user?.avatar != null && user!.avatar!.isNotEmpty) ...[
                const VGap(AppSpacing.sm),
                AppButton(
                  isOutlined: true,
                  isDestructive: true,
                  onPressed: () {
                    Navigator.pop(ctx);
                    _removeAvatar();
                  },
                  label: t.common.removePhoto,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileSheet() {
    final t = Translations.of(context);
    final user = context.read<UserViewModel>().user;
    if (user == null) return;
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    context.read<UserViewModel>().clearError();
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final vm = ctx.watch<UserViewModel>();
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
              ),
              child: Form(
                key: _profileFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(t.common.edit, style: ShadTheme.of(ctx).textTheme.h4),
                    const VGap(AppSpacing.md),
                    AppTextField(
                      controller: _firstNameController,
                      label: t.auth.firstName,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, fieldName: t.auth.firstName),
                    ),
                    const VGap(AppSpacing.md),
                    AppTextField(
                      controller: _lastNameController,
                      label: t.auth.lastName,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          Validators.required(v, fieldName: t.auth.lastName),
                    ),
                    const VGap(AppSpacing.lg),
                    AppPrimaryButton(
                      label: t.common.save,
                      isLoading: vm.isLoading,
                      onPressed: () async {
                        if (!_profileFormKey.currentState!.validate()) return;
                        final ok = await context
                            .read<UserViewModel>()
                            .updateProfile(
                              firstName: _firstNameController.text.trim(),
                              lastName: _lastNameController.text.trim(),
                            );
                        if (!ctx.mounted) return;
                        if (ok) {
                          Navigator.pop(ctx);
                          _toast(t.common.updated);
                        } else {
                          if (mounted) {
                            _toast(_err(context.read<UserViewModel>()));
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final t = Translations.of(context);
    showShadDialog<void>(
      context: context,
      builder: (ctx) => ShadDialog(
        title: Text(t.common.appTitle),
        description: Text(t.profile.appDescription),
        actions: [
          AppButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.common.close),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${t.profile.version}: $kAppVersion'),
              const VGap(4),
              Text('${t.common.status}: ${t.common.connected}'),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final t = Translations.of(context);
    final pageContext = context;
    showShadDialog<void>(
      context: context,
      builder: (ctx) => ShadDialog(
        title: Text(t.profile.logout),
        actions: [
          AppButton(
            isOutlined: true,
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.common.cancel),
          ),
          AppButton(
            isDestructive: true,
            onPressed: () async {
              final authVM = ctx.read<AuthViewModel>();
              Navigator.of(ctx).pop();
              await authVM.logout();
              if (!pageContext.mounted) return;
              pageContext.go('/login');
            },
            child: Text(t.profile.logout),
          ),
        ],
      ),
    );
  }
}
