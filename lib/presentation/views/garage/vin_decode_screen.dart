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
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/error_feedback.dart';
import '../../../data/models/vin_decode.dart' show VinDecodeResult;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/garage_viewmodel.dart' show GarageViewModel;

class VinDecodeScreen extends StatefulWidget {
  const VinDecodeScreen({super.key});

  @override
  State<VinDecodeScreen> createState() => _VinDecodeScreenState();
}

class _VinDecodeScreenState extends State<VinDecodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GarageViewModel>().clearVinResult();
    });
  }

  @override
  void dispose() {
    _vinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<GarageViewModel>();
    final result = vm.vinDecodeResult;
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;

    return AppScaffold(
      title: t.garage.vinDecode,
      leading: AppButton(
        isText: true,
        width: AppIconSize.hero,
        height: AppIconSize.hero,
        onPressed: () => context.pop(),
        child: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          size: AppIconSize.md,
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          children: [
            HeroCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  IconBadge(
                    size: 48,
                    color: scheme.primary,
                    iconWidget: HugeIcon(
                      icon: HugeIcons.strokeRoundedQrCode,
                      size: AppIconSize.lg,
                      color: scheme.primary,
                    ),
                  ),
                  const HGap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.garage.scanOrEnterVin,
                          style: tt.large.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const VGap(AppSpacing.xxs),
                        Text(t.garage.vinDecodeSubtitle, style: tt.muted),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: AppMotion.fast).slideY(begin: .03, end: 0),
            const VGap(AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _vinController,
                      label: t.garage.vin,
                      hint: '1HGCM82633A123456',
                      textInputAction: TextInputAction.done,
                      validator: Validators.vin,
                      onFieldSubmitted: (_) => _decode(),
                      suffixIcon: AppButton(
                        isText: true,
                        width: 36,
                        height: 36,
                        onPressed: _scanVin,
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedQrCode,
                          size: AppIconSize.sm,
                        ),
                      ),
                    ),
                    const VGap(AppSpacing.xs),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _vinController,
                      builder: (context, val, _) {
                        final len = val.text.trim().length;
                        final validLen = len == 17;
                        return Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: AppBadge(
                            label: '$len / 17',
                            compact: true,
                            color: validLen
                                ? StatusColors.active
                                : scheme.mutedForeground,
                          ),
                        );
                      },
                    ),
                    const VGap(AppSpacing.md),
                    AppPrimaryButton(
                      label: t.garage.decode,
                      onPressed: vm.isLoading ? null : _decode,
                      isLoading: vm.isLoading,
                    ),
                    ErrorFeedback(error: vm.error),
                  ],
                ),
              ),
            ).animate(delay: 40.ms).fadeIn(duration: AppMotion.fast),
            if (result != null) ...[
              const VGap(AppSpacing.xl),
              _VinResultCard(
                result: result,
                onUse: () => context.pop<VinDecodeResult>(result),
              ).animate().fadeIn(duration: AppMotion.fast).slideY(begin: .04, end: 0),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _decode() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final vm = context.read<GarageViewModel>();
    if (vm.isLoading) return;
    await vm.decodeVin(_vinController.text.trim().toUpperCase());
  }

  Future<void> _scanVin() async {
    if (!mounted) return;
    ShadToaster.of(context).show(
      ShadToast(
        description: Text(Translations.of(context).garage.vinScanUnavailable),
      ),
    );
  }
}

class _VinResultCard extends StatelessWidget {
  const _VinResultCard({required this.result, required this.onUse});
  final VinDecodeResult result;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final engineText = [
      result.engineCylinders,
      result.engineHP,
    ].where((s) => s.isNotEmpty).join(' • ');
    final fuelText =
        result.fuelLabel.isNotEmpty ? result.fuelLabel : result.fuelType;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                size: 40,
                color: StatusColors.active,
                iconWidget: HugeIcon(
                  icon: HugeIcons.strokeRoundedTick02,
                  size: AppIconSize.md,
                  color: StatusColors.active,
                ),
              ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: Text(
                  t.garage.decodedResult,
                  style: tt.large.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              AppBadge(
                label: result.confidence.isNotEmpty
                    ? result.confidence
                    : t.common.success,
                color: StatusColors.active,
              ),
            ],
          ),
          const VGap(AppSpacing.md),
          const ShadSeparator.horizontal(),
          const VGap(AppSpacing.sm),
          if (result.vin.isNotEmpty) InfoRow(label: t.garage.vin, value: result.vin),
          if ('${result.make} ${result.model}'.trim().isNotEmpty)
            InfoRow(
              label: t.garage.make,
              value: '${result.make} ${result.model}'.trim(),
            ),
          if (result.year > 0) InfoRow(label: t.common.year, value: '${result.year}'),
          if (fuelText.isNotEmpty) InfoRow(label: t.catalog.fuel, value: fuelText),
          if (result.transmission.isNotEmpty)
            InfoRow(label: t.catalog.transmissions, value: result.transmission),
          if (result.bodyClass.isNotEmpty)
            InfoRow(label: t.catalog.bodyClass, value: result.bodyClass),
          if (engineText.isNotEmpty)
            InfoRow(label: t.catalog.engine, value: engineText),
          if (result.drivetrain.isNotEmpty)
            InfoRow(label: t.catalog.drivetrain, value: result.drivetrain),
          if (result.trim.isNotEmpty) InfoRow(label: t.garage.trim, value: result.trim),
          if (result.source.isNotEmpty)
            InfoRow(label: t.garage.source, value: result.source),
          if (result.missingFields.isNotEmpty) ...[
            const VGap(AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: StatusColors.maintenance.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(AppRadius.badge),
                border: Border.all(
                  color: StatusColors.maintenance.withValues(alpha: .25),
                ),
              ),
              child: Text(
                t.garage.missingFields.replaceAll(
                  '{fields}',
                  result.missingFields.join(', '),
                ),
                style: tt.small,
              ),
            ),
          ],
          const VGap(AppSpacing.lg),
          AppPrimaryButton(label: t.garage.addToGarage, onPressed: onUse),
        ],
      ),
    );
  }
}
