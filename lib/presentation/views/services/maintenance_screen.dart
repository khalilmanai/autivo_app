import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/car_picker_sheet.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/maintenance.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/garage_viewmodel.dart';
import '../../viewmodels/maintenance_viewmodel.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});
  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String? _selectedCarId;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final garageVM = context.read<GarageViewModel>();
      if (garageVM.cars.isEmpty) garageVM.loadCars();
      if (garageVM.cars.isNotEmpty) _selectCar(garageVM.cars.first.id);
    });
  }

  void _selectCar(String carId) {
    setState(() => _selectedCarId = carId);
    context.read<MaintenanceViewModel>().loadRecords(carId);
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final garageVM = context.watch<GarageViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;

    if (_selectedCarId == null && garageVM.cars.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_selectedCarId == null && mounted && garageVM.cars.isNotEmpty) {
          _selectCar(garageVM.cars.first.id);
        }
      });
    }

    final selectedCar = garageVM.cars
        .where((c) => c.id == _selectedCarId)
        .firstOrNull;

    return AppScaffold(
      title: t.services.maintenanceRecords,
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
                const HGap(4),
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowDown01,
                  size: AppIconSize.sm,
                ),
              ],
            ),
          )
        else if (_selectedCarId != null)
          AppButton(
            isText: true,
            width: AppIconSize.hero,
            height: AppIconSize.hero,
            onPressed: () =>
                context.push('/services/add?carId=$_selectedCarId'),
            child: const HugeIcon(
              icon: HugeIcons.strokeRoundedAdd01,
              size: AppIconSize.md,
            ),
          ),
      ],
      body: _selectedCarId == null
          ? _buildCarSelector(context, garageVM)
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.sm,
                    AppSpacing.gutter,
                    0,
                  ),
                  child: ShadTabs<int>(
                    value: _tab,
                    scrollable: true,
                    onChanged: (v) => setState(() => _tab = v),
                    tabs: [
                      ShadTab(
                        value: 0,
                        content: const SizedBox.shrink(),
                        child: Text(t.services.maintenanceRecords),
                      ),
                      ShadTab(
                        value: 1,
                        content: const SizedBox.shrink(),
                        child: Text(t.garage.upcomingMaintenance),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _tab == 0
                      ? _RecordsTab(carId: _selectedCarId!)
                      : _UpcomingTab(carId: _selectedCarId!),
                ),
              ],
            ),
      floatingActionButton: _selectedCarId != null
          ? AppButton(
              isGradient: true,
              elevation: 6,
              height: 52,
              borderRadius: AppRadius.pill,
              onPressed: () =>
                  context.push('/services/add?carId=$_selectedCarId'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedAdd01,
                    size: AppIconSize.md,
                    color: scheme.primaryForeground,
                  ),
                  const HGap(AppSpacing.xs),
                  Text(
                    t.services.addMaintenance,
                    style: TextStyle(
                      color: scheme.primaryForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          : null,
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

  Widget _buildCarSelector(BuildContext context, GarageViewModel garageVM) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    if (garageVM.isLoading) return const Center(child: AppLoader());
    if (garageVM.cars.isEmpty) {
      return garageVM.error != null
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
            );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      itemCount: garageVM.cars.length,
      separatorBuilder: (_, _) => const VGap(AppSpacing.md),
      itemBuilder: (context, i) {
        final car = garageVM.cars[i];
        return AppCard(
          onTap: () => _selectCar(car.id),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: AppIconSize.hero,
                height: AppIconSize.hero,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedCar01,
                    size: AppIconSize.lg,
                    color: scheme.primary,
                  ),
                ),
              ),
              const HGap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${car.make} ${car.model}',
                      style: ShadTheme.of(
                        context,
                      ).textTheme.small.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${car.year} • ${formatMileage(car.mileage)}',
                      style: ShadTheme.of(
                        context,
                      ).textTheme.muted.copyWith(fontSize: AppTextScale.small),
                    ),
                  ],
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: AppIconSize.sm,
                color: scheme.mutedForeground,
              ),
            ],
          ),
        ).animate(delay: (30 * i).ms).fadeIn().slideY(begin: .03, end: 0);
      },
    );
  }
}

class _RecordsTab extends StatelessWidget {
  final String carId;
  const _RecordsTab({required this.carId});
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MaintenanceViewModel>();
    if (vm.isLoading && (vm.records.isEmpty || vm.carId != carId)) {
      return const Center(child: AppLoader());
    }
    if (vm.records.isEmpty) {
      return vm.error != null
          ? ErrorState(
              title: t.common.error,
              message: localizeApiError(
                vm.error!.code,
                t,
                fallback: t.errors.unknownError,
              ),
              onRetry: () => vm.loadRecords(carId),
              retryLabel: t.common.retry,
            )
          : EmptyState(
              title: t.services.maintenanceRecords,
              icon: LucideIcons.wrench,
              action: AppPrimaryButton(
                width: 240,
                label: t.services.addMaintenance,
                onPressed: () => context.push('/services/add?carId=$carId'),
              ),
            );
    }
    final showError = vm.error != null;
    return AppRefresh(
      onRefresh: () => vm.loadRecords(carId),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.giant * 2,
        ),
        itemCount: vm.records.length + 1 + (showError ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == 0) return _SummaryHeader(carId: carId);
          if (showError && i == 1) {
            return _StaleErrorBanner(
              error: vm.error!,
              onRetry: () => vm.loadRecords(carId),
            );
          }
          final index = i - 1 - (showError ? 1 : 0);
          final r = vm.records[index];
          return _MaintenanceCard(
            record: r,
            carId: carId,
          ).animate(delay: (20 * index).ms).fadeIn(duration: 200.ms);
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final String carId;
  const _SummaryHeader({required this.carId});
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final records = context.watch<MaintenanceViewModel>().records;
    final car = context
        .watch<GarageViewModel>()
        .cars
        .where((c) => c.id == carId)
        .firstOrNull;
    final mileage = car?.mileage ?? 0;
    final totalSpend = records.fold<double>(0, (s, r) => s + r.cost);
    final scheduled = _scheduledRecords(records);
    final overdue = scheduled
        .where((r) => r.nextServiceMileage! - mileage < 0)
        .length;
    final upcoming = scheduled.length - overdue;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppBadge(label: '${t.garage.upcomingMaintenance}: $upcoming'),
                AppBadge(
                  destructive: true,
                  label: '${t.services.overdue}: $overdue',
                ),
              ],
            ),
            const VGap(AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    label: t.common.cost,
                    value: formatCurrency(
                      totalSpend,
                      locale: Localizations.localeOf(context).languageCode,
                    ),
                    icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoney01),
                    accent: scheme.primary,
                  ),
                ),
                const HGap(AppSpacing.md),
                Expanded(
                  child: MetricTile(
                    label: t.services.maintenanceRecords,
                    value: '${records.length}',
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedInvoice01,
                    ),
                    accent: scheme.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceCard extends StatelessWidget {
  final Maintenance record;
  final String carId;
  const _MaintenanceCard({required this.record, required this.carId});

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: () => context.push('/services/${record.id}?carId=$carId'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: _typeIcon(record.type),
                    size: AppIconSize.md,
                    color: scheme.primary,
                  ),
                ),
              ),
              const HGap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      style: tt.small.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.xxs),
                    Text(
                      '${formatDate(record.date, locale: Localizations.localeOf(context).toString())} • ${formatCurrency(record.cost)}',
                      style: tt.muted.copyWith(fontSize: AppTextScale.small),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: getMaintenanceTypeLabel(record.type, locale: locale),
                outline: true,
              ),
              AppButton(
                isText: true,
                width: 36,
                height: 36,
                onPressed: () => _confirmDelete(context),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedDelete02,
                  size: AppIconSize.sm,
                  color: scheme.destructive,
                ),
              ),
            ],
          ),
          if ((record.garage ?? '').isNotEmpty ||
              (record.category ?? '').isNotEmpty) ...[
            const VGap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              children: [
                if ((record.garage ?? '').isNotEmpty)
                  _info(
                    context,
                    HugeIcons.strokeRoundedLocation01,
                    record.garage!,
                  ),
                if ((record.category ?? '').isNotEmpty)
                  _info(
                    context,
                    HugeIcons.strokeRoundedTag01,
                    record.category!,
                  ),
              ],
            ),
          ],
          if (record.nextServiceMileage != null) ...[
            const VGap(AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.muted.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  const HugeIcon(icon: HugeIcons.strokeRoundedRoad01, size: 14),
                  const HGap(8),
                  Expanded(
                    child: Text(
                      '${t.services.nextServiceDue}: ${formatMileage(record.nextServiceMileage!, compact: true)}',
                      style: tt.muted.copyWith(fontSize: AppTextScale.small),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _info(BuildContext context, dynamic icon, String text) {
    final tt = ShadTheme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: icon,
          size: AppIconSize.sm,
          color: ShadTheme.of(context).colorScheme.mutedForeground,
        ),
        const HGap(4),
        Text(text, style: tt.muted.copyWith(fontSize: AppTextScale.small)),
      ],
    );
  }

  dynamic _typeIcon(String type) {
    switch (type) {
      case 'maintenance':
        return HugeIcons.strokeRoundedWrench01;
      case 'repair':
        return HugeIcons.strokeRoundedTools;
      case 'paint':
        return HugeIcons.strokeRoundedPaintBoard;
      case 'accident':
        return HugeIcons.strokeRoundedCarAlert;
      case 'fuel':
        return HugeIcons.strokeRoundedFuel;
      case 'document':
        return HugeIcons.strokeRoundedFile01;
      case 'inspection':
        return HugeIcons.strokeRoundedSearch01;
      case 'modification':
        return HugeIcons.strokeRoundedSettings02;
      case 'tires':
        return HugeIcons.strokeRoundedTire;
      case 'battery':
        return HugeIcons.strokeRoundedBattery;
      case 'electrical':
        return HugeIcons.strokeRoundedFlash;
      default:
        return HugeIcons.strokeRoundedWrench01;
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final t = Translations.of(context);
    final pageContext = context;
    final confirmed = await showShadDialog<bool>(
      context: context,
      builder: (ctx) => ShadDialog(
        title: Text(t.common.delete),
        description: Text('${t.common.delete}: ${record.title}'),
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
    if (confirmed != true || !pageContext.mounted) return;
    final vm = pageContext.read<MaintenanceViewModel>();
    final ok = await vm.deleteRecord(record.id);
    if (!pageContext.mounted) return;
    ShadToaster.of(pageContext).show(
      ShadToast(
        description: Text(
          ok ? t.common.success : localizeApiException(vm.error, t),
        ),
      ),
    );
  }
}

class _UpcomingTab extends StatelessWidget {
  final String carId;
  const _UpcomingTab({required this.carId});
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MaintenanceViewModel>();
    final car = context
        .watch<GarageViewModel>()
        .cars
        .where((c) => c.id == carId)
        .firstOrNull;
    final mileage = car?.mileage ?? 0;
    if (vm.isLoading && (vm.records.isEmpty || vm.carId != carId)) {
      return const Center(child: AppLoader());
    }
    final upcoming = _scheduledRecords(vm.records);
    if (upcoming.isEmpty) {
      return vm.error != null
          ? ErrorState(
              title: t.common.error,
              message: localizeApiException(vm.error, t),
              onRetry: () => vm.loadRecords(carId),
              retryLabel: t.common.retry,
            )
          : EmptyState(
              title: t.services.noUpcomingMaintenance,
              icon: LucideIcons.calendarClock,
            );
    }
    final showError = vm.error != null;
    return AppRefresh(
      onRefresh: () => vm.loadRecords(carId),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.giant * 2,
        ),
        itemCount: upcoming.length + (showError ? 1 : 0),
        separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
        itemBuilder: (context, i) {
          if (showError && i == 0) {
            return _StaleErrorBanner(
              error: vm.error!,
              onRetry: () => vm.loadRecords(carId),
            );
          }
          final index = i - (showError ? 1 : 0);
          final r = upcoming[index];
          final due = r.nextServiceMileage! - mileage;
          final overdue = due < 0;
          final scheme = ShadTheme.of(context).colorScheme;
          final tt = ShadTheme.of(context).textTheme;
          return AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (overdue ? scheme.destructive : scheme.primary)
                        .withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(AppRadius.badge),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: overdue
                          ? HugeIcons.strokeRoundedAlert02
                          : HugeIcons.strokeRoundedCalendar03,
                      size: AppIconSize.md,
                      color: overdue ? scheme.destructive : scheme.primary,
                    ),
                  ),
                ),
                const HGap(AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        style: tt.small.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${t.services.nextServiceDue}: ${formatMileage(r.nextServiceMileage!, compact: true)}',
                        style: tt.muted.copyWith(fontSize: AppTextScale.small),
                      ),
                    ],
                  ),
                ),
                AppBadge(
                  label: overdue
                      ? t.services.overdue
                      : '${formatCompactNumber(due)} ${t.services.kmLeft}',
                  color: overdue ? StatusColors.damaged : StatusColors.active,
                ),
              ],
            ),
          ).animate(delay: (20 * index).ms).fadeIn();
        },
      ),
    );
  }
}

/// Keeps only the most recent record per service and returns the schedules
/// ordered by the mileage they are due at.
List<Maintenance> _scheduledRecords(List<Maintenance> records) {
  final latest = <String, Maintenance>{};
  for (final r in records) {
    if (r.nextServiceMileage == null) continue;
    final key = '${r.type}:${r.title.trim().toLowerCase()}';
    final existing = latest[key];
    if (existing == null || r.date.isAfter(existing.date)) {
      latest[key] = r;
    }
  }
  return latest.values.toList()
    ..sort((a, b) => a.nextServiceMileage!.compareTo(b.nextServiceMileage!));
}

class _StaleErrorBanner extends StatelessWidget {
  const _StaleErrorBanner({required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.destructive.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: scheme.destructive.withValues(alpha: .25)),
      ),
      child: Row(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedAlert02,
            size: AppIconSize.sm,
            color: scheme.destructive,
          ),
          const HGap(AppSpacing.xs),
          Expanded(
            child: Text(
              localizeApiException(error, t),
              style: tt.small.copyWith(color: scheme.destructive),
            ),
          ),
          AppButton(
            isText: true,
            onPressed: onRetry,
            child: Text(t.common.retry),
          ),
        ],
      ),
    );
  }
}
