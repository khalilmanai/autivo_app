import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_date_picker.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/car_picker_sheet.dart';
import '../../../core/widgets/car_silhouette.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/car_part.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/car_part_viewmodel.dart';
import '../../viewmodels/diagnostics_viewmodel.dart';
import '../../viewmodels/garage_viewmodel.dart';

class HealthScreen extends StatefulWidget {
  final String carId;
  const HealthScreen({required this.carId, super.key});
  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  String _carId = '';

  @override
  void initState() {
    super.initState();
    _carId = widget.carId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final garageVM = context.read<GarageViewModel>();
      if (garageVM.cars.isEmpty) garageVM.loadCars();
      if (_carId.isNotEmpty) {
        context.read<CarPartViewModel>().loadParts(_carId);
      } else if (garageVM.cars.isNotEmpty) {
        _selectCar(garageVM.cars.first.id);
      }
      context.read<DiagnosticsViewModel>().checkHealth();
    });
  }

  @override
  void didUpdateWidget(covariant HealthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.carId != widget.carId && widget.carId.isNotEmpty) {
      _carId = widget.carId;
      context.read<CarPartViewModel>().loadParts(_carId);
    }
  }

  void _selectCar(String carId) {
    if (!mounted) return;
    setState(() => _carId = carId);
    context.read<CarPartViewModel>().loadParts(carId);
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final partVM = context.watch<CarPartViewModel>();
    final garageVM = context.watch<GarageViewModel>();
    final tt = ShadTheme.of(context).textTheme;
    final healthScore = calculateHealthScore([
      for (final p in partVM.parts) {'partId': p.partId, 'status': p.status},
    ]);
    final healthColor = getHealthColor(healthScore);

    if (_carId.isEmpty && garageVM.cars.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _carId.isEmpty && garageVM.cars.isNotEmpty) {
          _selectCar(garageVM.cars.first.id);
        }
      });
    }

    if (_carId.isEmpty) {
      return AppScaffold(
        title: t.common.health,
        body: garageVM.isLoading
            ? const Center(child: AppLoader())
            : garageVM.error != null
            ? ErrorState(
                title: t.common.error,
                message: localizeApiError(
                  garageVM.error!.code,
                  t,
                  fallback: t.errors.unknownError,
                ),
                onRetry: garageVM.loadCars,
                retryLabel: t.common.retry,
              )
            : EmptyState(
                title: t.garage.noVehicles,
                subtitle: t.garage.noVehiclesSubtitle,
                icon: LucideIcons.car,
                action: AppPrimaryButton(
                  width: 220,
                  label: t.garage.addCar,
                  onPressed: () => context.push('/garage/add'),
                ),
              ),
      );
    }

    final selectedCar = garageVM.cars.where((c) => c.id == _carId).firstOrNull;

    return AppScaffold(
      title: t.common.health,
      actions: [
        if (garageVM.cars.length > 1)
          AppButton(
            isText: true,
            onPressed: () => _showCarPicker(context, garageVM),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (MediaQuery.sizeOf(context).width * 0.4).clamp(
                      120.0,
                      200.0,
                    ),
                  ),
                  child: Text(
                    selectedCar != null
                        ? '${selectedCar.make} ${selectedCar.model}'
                        : t.garage.vehicles,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppTextScale.base),
                  ),
                ),
                const HGap(AppSpacing.xxs),
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowDown01,
                  size: AppIconSize.sm,
                ),
              ],
            ),
          ),
        AppButton(
          isText: true,
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: _showLegend,
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedHelpCircle,
            size: AppIconSize.md,
          ),
        ),
      ],
      body: partVM.isLoading && partVM.parts.isEmpty
          ? const Center(child: AppLoader())
          : AppRefresh(
              onRefresh: () => partVM.loadParts(_carId),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.gutter),
                children: [
                  _BackendStatusCard().animate().fadeIn(duration: 220.ms),
                  const VGap(AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        Text(
                          t.parts.vehicleHealthMap,
                          style: tt.h4.copyWith(fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center,
                        ),
                        const VGap(AppSpacing.xxs),
                        Text(
                          t.parts.tapZonesHint,
                          style: tt.muted,
                          textAlign: TextAlign.center,
                        ),
                        if (partVM.parts.isNotEmpty) ...[
                          const VGap(AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: ShadProgress(
                                  value: (healthScore / 100).clamp(0, 1),
                                  minHeight: AppSpacing.xs,
                                  color: healthColor,
                                ),
                              ),
                              const HGap(AppSpacing.sm),
                              AppBadge(
                                label:
                                    '${getHealthLabel(healthScore)} $healthScore%',
                              ),
                            ],
                          ),
                        ],
                        const VGap(AppSpacing.lg),
                        LayoutBuilder(
                          builder: (context, c) => Center(
                            child: CarSilhouette(
                              parts: [
                                for (final p in partVM.parts)
                                  {'partId': p.partId, 'status': p.status},
                              ],
                              onPartTap: _openEditor,
                              size: c.maxWidth * 0.78,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 40.ms).fadeIn().slideY(begin: .04, end: 0),
                  const VGap(AppSpacing.xl),
                  if (partVM.parts.isEmpty)
                    partVM.error != null
                        ? ErrorState(
                            title: t.common.error,
                            message: localizeApiError(
                              partVM.error!.code,
                              t,
                              fallback: t.errors.unknownError,
                            ),
                            onRetry: () => partVM.loadParts(_carId),
                          )
                        : EmptyState(
                            title: t.parts.noPartsTracked,
                            subtitle: t.parts.noPartsTrackedSubtitle,
                            icon: LucideIcons.car,
                          )
                  else ...[
                    Text(
                      t.parts.partCategories,
                      style: tt.large.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.sm),
                    ..._groupedParts(context, partVM),
                  ],
                ],
              ),
            ),
    );
  }

  List<Widget> _groupedParts(BuildContext context, CarPartViewModel vm) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final groups = [
      ('engineParts', t.parts.engineParts),
      ('brakeParts', t.parts.brakeParts),
      ('suspensionParts', t.parts.suspensionParts),
      ('tireParts', t.parts.tireParts),
      ('bodyParts', t.parts.bodyParts),
      ('electricalParts', t.parts.electricalParts),
    ];
    final out = <Widget>[];
    for (final (key, label) in groups) {
      final parts = vm.getPartsByGroup(key);
      if (parts.isEmpty) continue;
      out.add(
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            label,
            style: tt.small.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.mutedForeground,
            ),
          ),
        ),
      );
      for (final part in parts) {
        final statusColors = statusColorsFor(ShadTheme.of(context).brightness);
        final color = statusColors[part.status] ?? scheme.primary;
        out.add(
          AppCard(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            onTap: () => _openEditor(part.partId),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const HGap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getPartLabel(part.partId, locale: locale),
                        style: tt.small.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (part.replacedAt != null)
                        Text(
                          '${t.common.updated}: ${formatDate(part.replacedAt!, locale: locale)}',
                          style: tt.muted.copyWith(
                            fontSize: AppTextScale.small,
                          ),
                        ),
                    ],
                  ),
                ),
                AppBadge(
                  outline: true,
                  label: getPartStatusLabel(part.status, locale: locale),
                ),
                const HGap(AppSpacing.xs),
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  size: AppIconSize.sm,
                  color: scheme.mutedForeground,
                ),
              ],
            ),
          ).animate().fadeIn(duration: 200.ms),
        );
      }
    }
    return out;
  }

  void _openEditor(String partId) {
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (ctx) => _PartEditorSheet(carId: _carId, partId: partId),
    );
  }

  void _showLegend() {
    final t = Translations.of(context);
    showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.parts.partStatusLegend,
                style: ShadTheme.of(ctx).textTheme.h4,
              ),
              const VGap(AppSpacing.md),
              const PartStatusLegend(),
              const VGap(AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  void _showCarPicker(BuildContext context, GarageViewModel garageVM) {
    showCarPickerSheet(
      context: context,
      title: Translations.of(context).garage.vehicles,
      vehicles: [
        for (final car in garageVM.cars) (car.id, '${car.make} ${car.model}'),
      ],
      onSelected: _selectCar,
    );
  }
}

class _BackendStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<DiagnosticsViewModel>();
    final ok = vm.error == null && vm.status != null;
    final color = ok ? StatusColors.active : StatusColors.damaged;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedCloud,
            size: AppIconSize.md,
            color: color,
          ),
          const HGap(AppSpacing.sm),
          Expanded(
            child: Text(
              ok ? t.common.connected : t.common.offline,
              style: ShadTheme.of(
                context,
              ).textTheme.small.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (vm.isLoading)
            const SizedBox(width: 20, height: 20, child: AppLoader(size: 20))
          else
            AppButton(
              isText: true,
              onPressed: () => vm.checkHealth(),
              child: Text(t.common.retry),
            ),
        ],
      ),
    );
  }
}

class _PartEditorSheet extends StatefulWidget {
  final String carId;
  final String partId;
  const _PartEditorSheet({required this.carId, required this.partId});
  @override
  State<_PartEditorSheet> createState() => _PartEditorSheetState();
}

class _PartEditorSheetState extends State<_PartEditorSheet> {
  String _selectedStatus = 'original';
  DateTime? _replacedAt;
  final _mileageController = TextEditingController();
  final _notesController = TextEditingController();
  static const _partStatuses = [
    'original',
    'replaced',
    'serviced',
    'worn',
    'damaged',
  ];

  @override
  void initState() {
    super.initState();
    final partVM = context.read<CarPartViewModel>();
    final matches = partVM.parts.where((p) => p.partId == widget.partId);
    if (matches.isNotEmpty) {
      final p = matches.first;
      _selectedStatus = p.status;
      _replacedAt = p.replacedAt;
      _mileageController.text = p.mileageAtReplacement?.toString() ?? '';
      _notesController.text = p.notes ?? '';
    }
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final partVM = context.watch<CarPartViewModel>();
    final isTracked = partVM.parts.any((p) => p.partId == widget.partId);
    final scheme = ShadTheme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              getPartLabel(
                widget.partId,
                locale: Localizations.localeOf(context).languageCode,
              ),
              style: ShadTheme.of(context).textTheme.h4,
            ),
            const VGap(AppSpacing.md),
            Text(
              t.parts.partStatus,
              style: ShadTheme.of(
                context,
              ).textTheme.small.copyWith(fontWeight: FontWeight.w600),
            ),
            const VGap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final s in _partStatuses)
                  AppButton(
                    isOutlined: true,
                    onPressed: () => setState(() => _selectedStatus = s),
                    color: _selectedStatus == s
                        ? scheme.primary.withValues(alpha: .12)
                        : null,
                    child: Text(
                      getPartStatusLabel(
                        s,
                        locale: Localizations.localeOf(context).languageCode,
                      ),
                    ),
                  ),
              ],
            ),
            const VGap(AppSpacing.md),
            AppButton(
              isOutlined: true,
              width: double.infinity,
              onPressed: () async {
                final now = DateTime.now();
                final picked = await showAppDatePicker(
                  context: context,
                  initialDate: _replacedAt ?? now,
                  firstDate: DateTime(2000),
                  lastDate: now,
                );
                if (picked != null) setState(() => _replacedAt = picked);
              },
              child: Row(
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar03,
                    size: AppIconSize.sm,
                  ),
                  const HGap(AppSpacing.xs),
                  Text(
                    _replacedAt != null
                        ? formatDate(
                            _replacedAt!,
                            locale: Localizations.localeOf(
                              context,
                            ).languageCode,
                          )
                        : t.common.selectDate,
                  ),
                ],
              ),
            ),
            const VGap(AppSpacing.md),
            AppTextField(
              controller: _mileageController,
              label: t.parts.mileageAtMaintenance,
              keyboardType: TextInputType.number,
            ),
            const VGap(AppSpacing.md),
            AppTextField(
              controller: _notesController,
              label: t.common.notes,
              hint: t.parts.conditionDetailsHint,
              maxLines: 3,
              minLines: 2,
            ),
            const VGap(AppSpacing.lg),
            AppPrimaryButton(
              label: t.common.save,
              onPressed: partVM.isLoading ? null : _save,
              isLoading: partVM.isLoading,
            ),
            if (isTracked) ...[
              const VGap(AppSpacing.sm),
              AppDestructiveButton(
                label: t.common.delete,
                onPressed: partVM.isLoading ? null : _confirmDelete,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final vm = context.read<CarPartViewModel>();
    if (vm.isLoading || widget.carId.isEmpty) return;
    final notes = _notesController.text.trim();
    final request = UpsertCarPartRequest(
      status: _selectedStatus,
      replacedAt: _replacedAt,
      mileageAtReplacement: int.tryParse(_mileageController.text.trim()),
      notes: notes.isEmpty ? null : notes,
    );
    final ok = await vm.upsertPart(widget.partId, request);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text(
            localizeApiException(vm.error, Translations.of(context)),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    if (widget.carId.isEmpty) return;
    final t = Translations.of(context);
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (ctx) => ShadDialog(
        title: Text(t.common.delete),
        description: Text(
          '${t.common.delete}: ${getPartLabel(widget.partId, locale: Localizations.localeOf(context).languageCode)}',
        ),
        actions: [
          AppButton(
            isOutlined: true,
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.common.cancel),
          ),
          AppButton(
            isDestructive: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.common.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final vm = context.read<CarPartViewModel>();
    final ok = await vm.deletePart(widget.partId);
    if (!mounted) return;
    Navigator.of(context).pop();
    ShadToaster.of(context).show(
      ShadToast(
        description: Text(
          ok ? t.common.success : localizeApiException(vm.error, t),
        ),
      ),
    );
  }
}
