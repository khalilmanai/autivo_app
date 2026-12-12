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
            Text(
              t.garage.scanOrEnterVin,
              style: tt.h3.copyWith(fontWeight: FontWeight.w800),
            ).animate().fadeIn(duration: 220.ms).slideY(begin: .04, end: 0),
            const VGap(AppSpacing.xs),
            Text(t.garage.vinDecodeSubtitle, style: tt.muted),
            const VGap(AppSpacing.xl),
            Form(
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
                  const VGap(AppSpacing.md),
                  AppPrimaryButton(
                    label: t.garage.decode,
                    onPressed: vm.isLoading ? null : _decode,
                    isLoading: vm.isLoading,
                  ),
                  ErrorFeedback(error: vm.error),
                ],
              ),
            ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
            if (result != null) ...[
              const VGap(AppSpacing.xl),
              _VinResultCard(
                result: result,
                onUse: () => context.pop<VinDecodeResult>(result),
              ).animate().fadeIn(duration: 260.ms).slideY(begin: .05, end: 0),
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
    final scheme = ShadTheme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedTick02,
                    size: AppIconSize.sm,
                    color: scheme.primary,
                  ),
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
              ),
            ],
          ),
          const VGap(AppSpacing.md),
          const ShadSeparator.horizontal(),
          _row(context, t.garage.vin, result.vin),
          _row(context, t.garage.make, '${result.make} ${result.model}'.trim()),
          _row(context, t.common.year, '${result.year}'),
          _row(
            context,
            t.catalog.fuel,
            result.fuelLabel.isNotEmpty ? result.fuelLabel : result.fuelType,
          ),
          _row(context, t.catalog.transmissions, result.transmission),
          _row(context, t.catalog.bodyClass, result.bodyClass),
          _row(
            context,
            t.catalog.engine,
            [
              result.engineCylinders,
              result.engineHP,
            ].where((s) => s.isNotEmpty).join(' • '),
          ),
          _row(context, t.catalog.drivetrain, result.drivetrain),
          _row(context, t.garage.trim, result.trim),
          _row(context, t.garage.source, result.source),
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

  Widget _row(BuildContext context, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: tt.small.copyWith(color: scheme.mutedForeground),
            ),
          ),
          const HGap(AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: tt.small.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
