import 'package:flutter/services.dart' show HapticFeedback, TextInputAction;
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
import '../../../core/utils/media_url.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/dashboard_widgets.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userVM = context.read<UserViewModel>();
      // The profile tab fetches from the network only. Offline, AuthViewModel
      // has already restored the cached profile during splash, so seed it
      // first: otherwise the tab renders "could not load record" even though
      // we know exactly who is signed in.
      final sessionUser = context.read<AuthViewModel>().user;
      if (sessionUser != null && userVM.user?.id != sessionUser.id) {
        userVM.updateUser(sessionUser);
      }
      userVM.loadProfile();
    });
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
    final user = userVM.user;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget wrapMotion(Widget child, {int delayMs = 0}) {
      if (reduceMotion) return child;
      return child
          .animate(delay: delayMs.ms)
          .fadeIn(duration: AppMotion.fast)
          .slideY(begin: .03, end: 0, curve: AppMotion.enter);
    }

    return AppScaffold(
      title: t.profile.profile,
      actions: [
        AppButton(
          isText: true,
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: () => context.push('/profile/settings'),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedSettings02,
            size: AppIconSize.md,
          ),
        ),
      ],
      body: userVM.isLoading && user == null
          ? const Center(child: AppLoader())
          : user == null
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
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.giant * 2,
                ),
                children: [
                  wrapMotion(
                    _Header(
                      user: user,
                      onAvatarTap: _showAvatarSheet,
                      onEditTap: _showEditProfileSheet,
                      editLabel: t.common.edit,
                      activeLabel: t.common.active,
                    ),
                  ),
                  const VGap(AppSpacing.xl),
                  SectionHeader(title: t.profile.settings),
                  wrapMotion(
                    GroupedCard(
                      children: [
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedUserEdit01,
                          ),
                          title: t.common.edit,
                          subtitle: user.fullName,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _showEditProfileSheet();
                          },
                        ),
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedSettings02,
                          ),
                          title: t.profile.settings,
                          subtitle: t.profile.preferences,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.push('/profile/settings');
                          },
                        ),
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedSecurityCheck,
                          ),
                          title: t.profile.security,
                          subtitle: t.profile.changePassword,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.push('/profile/security');
                          },
                        ),
                      ],
                    ),
                    delayMs: 40,
                  ),
                  const VGap(AppSpacing.xl),
                  SectionHeader(title: t.profile.contactSupport),
                  wrapMotion(
                    GroupedCard(
                      children: [
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedHelpCircle,
                          ),
                          title: t.profile.contactSupport,
                          subtitle: kSupportEmail,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _contactSupport();
                          },
                        ),
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedInformationCircle,
                          ),
                          title: t.profile.about,
                          subtitle: '${t.profile.version} $kAppVersion',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _showAboutDialog(context);
                          },
                        ),
                      ],
                    ),
                    delayMs: 80,
                  ),
                  const VGap(AppSpacing.xl),
                  wrapMotion(
                    GroupedCard(
                      children: [
                        GroupedRowTile(
                          iconWidget: const HugeIcon(
                            icon: HugeIcons.strokeRoundedLogout02,
                          ),
                          title: t.profile.logout,
                          subtitle: user.email,
                          destructive: true,
                          trailing: const SizedBox.shrink(),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _confirmLogout(context);
                          },
                        ),
                      ],
                    ),
                    delayMs: 120,
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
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
    final t = Translations.of(context);
    return e == null
        ? t.common.error
        : localizeApiError(e.code, t, fallback: t.errors.unknownError);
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
      if (!launched && mounted) _toast(Translations.of(context).common.error);
    } catch (_) {
      if (mounted) _toast(Translations.of(context).common.error);
    }
  }

  void _showAvatarSheet() {
    HapticFeedback.selectionClick();
    final t = Translations.of(context);
    final user = context.read<UserViewModel>().user;
    final hasAvatar = user?.avatar != null && user!.avatar!.isNotEmpty;

    AppBottomSheet.show<void>(
      context: context,
      title: Text(t.profile.avatar),
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPrimaryButton(
              onPressed: () {
                Navigator.pop(ctx);
                _pickAvatar();
              },
              label: t.common.uploadPhoto,
            ),
            if (hasAvatar) ...[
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
    );
  }

  void _showEditProfileSheet() {
    final t = Translations.of(context);
    final user = context.read<UserViewModel>().user;
    if (user == null) return;
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    context.read<UserViewModel>().clearError();

    AppBottomSheet.show<void>(
      context: context,
      title: Text(t.common.edit),
      child: Builder(
        builder: (ctx) {
          final vm = ctx.watch<UserViewModel>();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Form(
              key: _profileFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _firstNameController,
                          label: t.auth.firstName,
                          textInputAction: TextInputAction.next,
                          validator: (v) => Validators.required(
                            v,
                            fieldName: t.auth.firstName,
                          ),
                        ),
                      ),
                      const HGap(AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: _lastNameController,
                          label: t.auth.lastName,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.required(
                            v,
                            fieldName: t.auth.lastName,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const VGap(AppSpacing.lg),
                  AppPrimaryButton(
                    label: t.common.save,
                    isLoading: vm.isLoading,
                    onPressed: () async {
                      if (!_profileFormKey.currentState!.validate()) return;
                      final userVM = context.read<UserViewModel>();
                      final ok = await userVM.updateProfile(
                        firstName: _firstNameController.text.trim(),
                        lastName: _lastNameController.text.trim(),
                      );
                      if (!ctx.mounted) return;
                      if (ok) {
                        Navigator.pop(ctx);
                        _toast(t.common.updated);
                      } else {
                        _toast(_err(userVM));
                      }
                    },
                  ),
                ],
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
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Column(
            children: [
              InfoRow(label: t.profile.version, value: kAppVersion),
              const VGap(AppSpacing.xs),
              InfoRow(label: t.common.status, value: t.common.connected),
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
      builder: (ctx) => ShadDialog.alert(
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

class _Header extends StatelessWidget {
  const _Header({
    required this.user,
    required this.onAvatarTap,
    required this.onEditTap,
    required this.editLabel,
    required this.activeLabel,
  });

  final UserProfile user;
  final VoidCallback onAvatarTap;
  final VoidCallback onEditTap;
  final String editLabel;
  final String activeLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final avatarUrl = resolveMediaUrl(user.avatar);

    return HeroCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onAvatarTap,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primary,
                        scheme.primary.withValues(alpha: .35),
                      ],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.background,
                    ),
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.muted,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: avatarUrl != null
                          ? Image.network(
                              avatarUrl,
                              fit: BoxFit.cover,
                              cacheWidth: 276,
                              gaplessPlayback: true,
                              loadingBuilder: (_, child, progress) =>
                                  progress == null
                                  ? child
                                  : const Center(child: AppLoader()),
                              errorBuilder: (_, _, _) =>
                                  _InitialsAvatar(name: user.fullName),
                            )
                          : _InitialsAvatar(name: user.fullName),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.background, width: 2.5),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCamera01,
                        size: 14,
                        color: scheme.primaryForeground,
                      ),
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const VGap(AppSpacing.xxs),
          Text(
            user.email,
            style: tt.muted,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const VGap(AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.center,
            children: [
              AppBadge(
                outline: true,
                label: user.authProvider.capitalize(),
                compact: true,
              ),
              if (user.isEmailVerified)
                AppBadge(label: activeLabel, compact: true),
            ],
          ),
          const VGap(AppSpacing.lg),
          AppButton(
            isOutlined: true,
            width: double.infinity,
            onPressed: onEditTap,
            label: editLabel,
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.name});
  final String name;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Center(
      child: Text(
        _initials,
        style: tt.h3.copyWith(
          color: scheme.mutedForeground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
