import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/media_url.dart';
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
import '../../../core/widgets/tunisian_plate.dart';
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
    final filtered = _filteredCars(vm.cars);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= AppBreakpoint.compact ? 2 : 1;

    return AppScaffold(
      title: t.garage.garage,
      actions: [
        AppButton(
          isText: true,
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: () => context.push('/garage/add'),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedAdd01,
            size: AppIconSize.md,
          ),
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
            final empty = EmptyState(
              icon: LucideIcons.car,
              title: t.garage.noVehicles,
              subtitle: t.garage.noVehiclesSubtitle,
              action: AppPrimaryButton(
                width: 220,
                label: t.garage.addCar,
                onPressed: () => context.push('/garage/add'),
              ),
            );
            return reduceMotion
                ? empty
                : empty.animate().fadeIn(duration: 280.ms).slideY(begin: .04, end: 0);
          }

          return AppRefresh(
            onRefresh: vm.loadCars,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.md,
                      AppSpacing.gutter,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _GarageOverview(
                          cars: vm.cars,
                          reduceMotion: reduceMotion,
                        ),
                        const VGap(AppSpacing.md),
                        AppSearchField(
                          controller: _searchController,
                          hint: '${t.common.search}...',
                          onChanged: (v) => setState(() => _query = v),
                        ),
                        const VGap(AppSpacing.sm),
                        _sortRow(context, t),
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
                else if (columns == 1)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      0,
                      AppSpacing.gutter,
                      AppSpacing.giant * 2,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const VGap(AppSpacing.md),
                      itemBuilder: (context, index) => _buildCarItem(
                        filtered[index],
                        index,
                        reduceMotion,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      0,
                      AppSpacing.gutter,
                      AppSpacing.giant * 2,
                    ),
                    sliver: SliverList.separated(
                      itemCount: (filtered.length / 2).ceil(),
                      separatorBuilder: (_, _) => const VGap(AppSpacing.md),
                      itemBuilder: (context, rowIndex) {
                        final left = rowIndex * 2;
                        final right = left + 1;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildCarItem(
                                filtered[left],
                                left,
                                reduceMotion,
                              ),
                            ),
                            const HGap(AppSpacing.md),
                            Expanded(
                              child: right < filtered.length
                                  ? _buildCarItem(
                                      filtered[right],
                                      right,
                                      reduceMotion,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        );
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

  Widget _buildCarItem(Car car, int index, bool reduceMotion) {
    final card = _CarCard(car: car);
    if (reduceMotion) return card;
    final delay = (index.clamp(0, 6) * 28).ms;
    return card
        .animate(delay: delay)
        .fadeIn(duration: AppMotion.fast)
        .slideY(begin: .04, end: 0, curve: AppMotion.enter);
  }

  Widget _sortRow(BuildContext context, Translations t) {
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

class _GarageOverview extends StatelessWidget {
  const _GarageOverview({required this.cars, required this.reduceMotion});
  final List<Car> cars;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final maintenanceDue = cars.where((c) => c.isMaintenanceDue).length;
    final totalMileage = cars.fold<int>(0, (sum, c) => sum + c.mileage);

    final hero = HeroCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.garage.sectionVehicles.toUpperCase(),
                      style: tt.muted.copyWith(
                        fontSize: AppTextScale.muted,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: scheme.primary,
                      ),
                    ),
                    const VGap(AppSpacing.xxs),
                    Text(
                      t.garage.dashboardSubtitle,
                      style: tt.small.copyWith(color: scheme.mutedForeground),
                    ),
                  ],
                ),
              ),
              if (maintenanceDue > 0)
                AppBadge(
                  label: '$maintenanceDue ${t.common.dueSoon}',
                  color: StatusColors.maintenance,
                  compact: true,
                ),
            ],
          ),
          const VGap(AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: t.garage.vehicles,
                  value: '${cars.length}',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedCar01),
                  accent: scheme.primary,
                ),
              ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: MetricTile(
                  label: t.common.mileage,
                  value: formatMileage(totalMileage, compact: true),
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedDashboardSpeed01),
                  accent: maintenanceDue > 0
                      ? StatusColors.maintenance
                      : StatusColors.active,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (reduceMotion) return hero;
    return hero
        .animate()
        .fadeIn(duration: AppMotion.fast)
        .slideY(begin: .03, end: 0, curve: AppMotion.enter);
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
    final photoUrl = resolveMediaUrl(car.image);

    return AppCard(
      onTap: () => context.push('/garage/car/${car.id}'),
      padding: const EdgeInsets.all(AppSpacing.md),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (photoUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 168,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => IconBadge(
                        size: 56,
                        color: scheme.primary,
                        iconWidget: HugeIcon(
                          icon: HugeIcons.strokeRoundedCar01,
                          size: AppIconSize.lg,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                )
              else
                IconBadge(
                  size: 52,
                  color: scheme.primary,
                  iconWidget: HugeIcon(
                    icon: HugeIcons.strokeRoundedCar01,
                    size: AppIconSize.lg,
                    color: scheme.primary,
                  ),
                ),
              const HGap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${car.make} ${car.model}',
                      style: tt.large.copyWith(fontWeight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const VGap(2),
                    Text(
                      '${car.year} • ${getFuelTypeLabel(car.fuelType, locale: locale)} • ${getTransmissionLabel(car.transmission, locale: locale)}',
                      style: tt.small.copyWith(color: scheme.mutedForeground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const VGap(AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: scheme.muted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: scheme.border.withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.garage.licensePlate,
                        style: tt.muted.copyWith(fontSize: AppTextScale.caption),
                      ),
                      const VGap(2),
                      if (car.licensePlate.isEmpty)
                        Text(
                          '—',
                          style: tt.small.copyWith(fontWeight: FontWeight.w700),
                        )
                      else
                        TunisianPlate(
                          plate: car.licensePlate,
                          size: TunisianPlateSize.compact,
                        ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: scheme.border.withValues(alpha: 0.7),
                ),
                const HGap(AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        t.common.mileage,
                        style: tt.muted.copyWith(fontSize: AppTextScale.caption),
                      ),
                      const VGap(2),
                      Text(
                        formatMileage(car.mileage, compact: true),
                        style: tabularStyle(
                          tt.small.copyWith(fontWeight: FontWeight.w700),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VGap(AppSpacing.sm),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const HGap(AppSpacing.xs),
              Expanded(
                child: Text(
                  getStatusLabel(car.status, locale: locale),
                  style: tt.small.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (car.isMaintenanceDue)
                AppBadge(
                  label: t.common.dueSoon,
                  color: StatusColors.maintenance,
                  compact: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
