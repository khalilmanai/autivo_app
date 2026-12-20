import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_date_picker.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/car_picker_sheet.dart';
import '../../../core/widgets/car_silhouette.dart';
import '../../../core/widgets/dashboard_widgets.dart';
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
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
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

    Widget wrapMotion(Widget child, {int delayMs = 0}) {
      if (reduceMotion) return child;
      return child
          .animate(delay: delayMs.ms)
          .fadeIn(duration: AppMotion.fast)
          .slideY(begin: .03, end: 0, curve: AppMotion.enter);
    }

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
                    maxWidth: (MediaQuery.sizeOf(context).width * 0.36).clamp(
                      110.0,
                      180.0,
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.giant * 2,
                ),
                children: [
                  wrapMotion(
                    HeroCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      glowColor: healthColor,
                      child: Row(
                        children: [
                          CircularScoreGauge(
                            score: healthScore,
                            color: healthColor,
                            size: 84,
                            strokeWidth: 7,
                          ),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    AppBadge(
                                      label: getHealthLabel(healthScore),
                                      color: healthColor,
                                      compact: true,
                                    ),
                                    const Spacer(),
                                    const _BackendStatusPill(),
                                  ],
                                ),
                                const VGap(AppSpacing.xs),
                                Text(
                                  t.parts.vehicleHealthMap,
                                  style: tt.h4.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const VGap(AppSpacing.xxs),
                                Text(
                                  t.parts.tapZonesHint,
                                  style: tt.muted,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const VGap(AppSpacing.md),
                  wrapMotion(
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      showShadow: true,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.muted.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: scheme.border.withValues(alpha: 0.55),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (context, c) => Center(
                                child: RepaintBoundary(
                                  child: CarSilhouette(
                                    parts: [
                                      for (final p in partVM.parts)
                                        {'partId': p.partId, 'status': p.status},
                                    ],
                                    onPartTap: _openEditor,
                                    size: (c.maxWidth * 0.78).clamp(200.0, 340.0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    delayMs: 40,
                  ),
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
                    SectionHeader(title: t.parts.partCategories),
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
    final statusColors = statusColorsFor(ShadTheme.of(context).brightness);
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
      out.add(
        GroupedCard(
          children: [
            for (final part in parts)
              Builder(
                builder: (context) {
                  final color = statusColors[part.status] ?? scheme.primary;
                  return GroupedRowTile(
                    title: getPartLabel(part.partId, locale: locale),
                    subtitle: part.replacedAt != null
                        ? '${t.common.updated}: ${formatDate(part.replacedAt!, locale: locale)}'
                        : null,
                    iconWidget: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    iconColor: color,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppBadge(
                          label: getPartStatusLabel(
                            part.status,
                            locale: locale,
                          ),
                          color: color,
                          compact: true,
                        ),
                        const HGap(AppSpacing.xs),
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedArrowRight01,
                          size: AppIconSize.sm,
                          color: scheme.mutedForeground,
                        ),
                      ],
                    ),
                    onTap: () => _openEditor(part.partId),
                  );
                },
              ),
          ],
        ),
      );
      out.add(const VGap(AppSpacing.sm));
    }
    return out;
  }

  void _openEditor(String partId) {
    AppBottomSheet.show<void>(
      context: context,
      title: Text(
        getPartLabel(
          partId,
          locale: Localizations.localeOf(context).languageCode,
        ),
      ),
      child: _PartEditorSheet(carId: _carId, partId: partId),
    );
  }

  void _showLegend() {
    final t = Translations.of(context);
    AppBottomSheet.show<void>(
      context: context,
      title: Text(t.parts.partStatusLegend),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PartStatusLegend(),
          VGap(AppSpacing.sm),
        ],
      ),
    );
  }

  void _showCarPicker(BuildContext context, GarageViewModel garageVM) {
    showCarPickerSheet(
      context: context,
      title: Translations.of(context).garage.vehicles,
      selectedId: _carId,
      vehicles: [
        for (final car in garageVM.cars) (car.id, '${car.make} ${car.model}'),
      ],
      onSelected: _selectCar,
    );
  }
}

class _BackendStatusPill extends StatelessWidget {
  const _BackendStatusPill();

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<DiagnosticsViewModel>();
    final ok = vm.error == null && vm.status != null;
    final color = ok ? StatusColors.active : StatusColors.damaged;
    return GestureDetector(
      onTap: vm.isLoading ? null : vm.checkHealth,
      child: AppBadge(
        label: ok ? t.common.connected : t.common.offline,
        color: color,
        compact: true,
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
    final locale = Localizations.localeOf(context).languageCode;
    final statusColors = statusColorsFor(ShadTheme.of(context).brightness);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                Builder(
                  builder: (context) {
                    final selected = _selectedStatus == s;
                    final tone = statusColors[s] ?? scheme.primary;
                    return AppButton(
                      isOutlined: true,
                      height: 36,
                      onPressed: () => setState(() => _selectedStatus = s),
                      color: selected ? tone.withValues(alpha: .14) : null,
                      border: selected
                          ? Border.all(color: tone, width: 1.5)
                          : null,
                      child: Text(
                        getPartStatusLabel(s, locale: locale),
                        style: TextStyle(
                          color: selected ? tone : scheme.foreground,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    );
                  },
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
                      ? formatDate(_replacedAt!, locale: locale)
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
