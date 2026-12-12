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
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/car.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/garage_viewmodel.dart';

/// Tab 1: the user's vehicle list plus a summary hero.
class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _sort = 'make';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GarageViewModel>().loadCars();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<GarageViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final filtered = _filteredCars(vm.cars);

    return AppScaffold(
      title: t.garage.garage,
      actions: [
        AppButton(
          isText: true,
          width: 40,
          height: 40,
          onPressed: () => context.push('/garage/add'),
          child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01, size: 20),
        ),
      ],
      body: Builder(
        builder: (context) {
          if (vm.isLoading && vm.cars.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.gutter),
              child: ListSkeleton(itemCount: 3, hasImage: true),
            );
          }

          if (vm.error != null && vm.cars.isEmpty) {
            return ErrorState(
              title: t.common.error,
              message: localizeApiError(
                vm.error!.code,
                t,
                fallback: t.errors.unknownError,
              ),
              onRetry: vm.loadCars,
            );
          }

          if (vm.cars.isEmpty) {
            return EmptyState(
              icon: LucideIcons.car,
              title: t.garage.noVehicles,
              subtitle: t.garage.noVehiclesSubtitle,
              action: AppPrimaryButton(
                width: 220,
                label: t.garage.addCar,
                onPressed: () => context.push('/garage/add'),
              ),
            ).animate().fadeIn(duration: 280.ms).slideY(begin: .04, end: 0);
          }

          return AppRefresh(
            onRefresh: vm.loadCars,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.sm,
                      AppSpacing.gutter,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCard(cars: vm.cars)
                            .animate()
                            .fadeIn(duration: 260.ms)
                            .slideY(begin: .05, end: 0),
                        const VGap(AppSpacing.md),
                        AppSearchField(
                          controller: _searchController,
                          hint: '${t.common.search}...',
                          onChanged: (v) => setState(() => _query = v),
                        ).animate().fadeIn(delay: 60.ms, duration: 240.ms),
                        const VGap(AppSpacing.md),
                        _sortRow(context, t, scheme),
                        const VGap(AppSpacing.md),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: LucideIcons.searchX,
                      title: t.catalog.noResults,
                      subtitle: t.catalog.nothingMatches,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      0,
                      AppSpacing.gutter,
                      120,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const VGap(AppSpacing.md),
                      itemBuilder: (context, index) {
                        final car = filtered[index];
                        return _CarCard(car: car)
                            .animate(delay: (40 * index).ms)
                            .fadeIn(duration: 260.ms)
                            .slideY(begin: .06, end: 0);
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sortRow(
    BuildContext context,
    Translations t,
    ShadColorScheme scheme,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            t.common.sort,
            style: ShadTheme.of(
              context,
            ).textTheme.muted.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        LabeledSelect<String>(
          value: _sort,
          items: [
            ('make', t.garage.make),
            ('year', t.common.year),
            ('mileage', t.common.mileage),
          ],
          onChanged: (value) => setState(() => _sort = value),
        ),
      ],
    );
  }

  List<Car> _filteredCars(List<Car> cars) {
    final q = _query.trim().toLowerCase();
    final list = cars.where((car) {
      if (q.isEmpty) return true;
      return '${car.make} ${car.model} ${car.licensePlate}'
          .toLowerCase()
          .contains(q);
    }).toList();
    list.sort((a, b) {
      switch (_sort) {
        case 'year':
          return b.year.compareTo(a.year);
        case 'mileage':
          return b.mileage.compareTo(a.mileage);
        default:
          return '${a.make} ${a.model}'.compareTo('${b.make} ${b.model}');
      }
    });
    return list;
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.cars});
  final List<Car> cars;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final maintenanceDue = cars.where((c) => c.isMaintenanceDue).length;
    final totalMileage = cars.fold<int>(0, (sum, c) => sum + c.mileage);
    final avgMileage = cars.isEmpty ? 0 : (totalMileage / cars.length).round();

    return HeroCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppIconSize.hero,
                height: AppIconSize.hero,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedCar01,
                    size: AppIconSize.lg,
                  ),
                ),
              ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.garage.sectionVehicles,
                      style: tt.h4.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      t.garage.dashboardSubtitle,
                      style: tt.muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (maintenanceDue > 0)
                AppBadge(
                  label: '$maintenanceDue ${t.common.dueSoon}',
                  color: StatusColors.maintenance,
                ),
            ],
          ),
          const VGap(AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: t.garage.vehicles,
                  value: '${cars.length}',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedCar01),
                ),
              ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: MetricTile(
                  label: t.common.mileage,
                  value: formatMileage(avgMileage, compact: true),
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedDashboardSpeed01,
                  ),
                ),
              ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: MetricTile(
                  label: t.common.dueSoon,
                  value: '$maintenanceDue',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03),
                  accent: maintenanceDue > 0 ? StatusColors.maintenance : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  const _CarCard({required this.car});
  final Car car;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final statusColor =
        statusColorsFor(ShadTheme.of(context).brightness)[car.status] ??
        scheme.mutedForeground;

    return AppCard(
      onTap: () => context.push('/garage/car/${car.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.card),
            ),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: car.image != null && car.image!.isNotEmpty
                      ? Image.network(
                          car.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _imageFallback(scheme),
                        )
                      : _imageFallback(scheme),
                ),
                Positioned(
                  left: AppSpacing.sm,
                  top: AppSpacing.sm,
                  child: AppBadge(
                    label: getStatusLabel(car.status, locale: locale),
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${car.make} ${car.model}',
                        style: tt.large.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const VGap(4),
                Text(
                  '${car.year} • ${getFuelTypeLabel(car.fuelType, locale: locale)} • ${getTransmissionLabel(car.transmission, locale: locale)}',
                  style: tt.muted,
                ),
                const VGap(AppSpacing.sm),
                Row(
                  children: [
                    _meta(
                      scheme,
                      tt,
                      HugeIcons.strokeRoundedDashboardSpeed01,
                      formatMileage(car.mileage, compact: true),
                    ),
                    const Spacer(),
                    if (car.isMaintenanceDue)
                      AppBadge(
                        label: t.common.dueSoon,
                        color: StatusColors.maintenance,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _meta(
    ShadColorScheme scheme,
    ShadTextTheme tt,
    dynamic icon,
    String text,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: icon,
          size: AppIconSize.sm,
          color: scheme.mutedForeground,
        ),
        const HGap(AppSpacing.xxs),
        Text(text, style: tt.small.copyWith(color: scheme.mutedForeground)),
      ],
    );
  }

  Widget _imageFallback(ShadColorScheme scheme) {
    return ColoredBox(
      color: scheme.muted,
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedCar01,
          size: 40,
          color: scheme.mutedForeground,
        ),
      ),
    );
  }
}
