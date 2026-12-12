import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/catalog.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import 'catalog_selection.dart';

export 'catalog_selection.dart';

class CatalogScreen extends StatefulWidget {
  final bool pickerMode;
  const CatalogScreen({super.key, this.pickerMode = false});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<CatalogViewModel>();
      if (widget.pickerMode) {
        vm.clearSelection();
        vm.setMakeQuery('');
      }
      vm.loadMakes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    return AppScaffold(
      title: widget.pickerMode
          ? t.catalog.selectVehicle
          : t.catalog.vehicleCatalog,
      body: Column(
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
              onChanged: (v) => setState(() => _tab = v),
              scrollable: true,
              tabs: [
                ShadTab(
                  value: 0,
                  content: const SizedBox.shrink(),
                  child: Text(t.catalog.makes),
                ),
                ShadTab(
                  value: 1,
                  content: const SizedBox.shrink(),
                  child: Text(t.catalog.models),
                ),
                ShadTab(
                  value: 2,
                  content: const SizedBox.shrink(),
                  child: Text(t.catalog.configurations),
                ),
                ShadTab(
                  value: 3,
                  content: const SizedBox.shrink(),
                  child: Text(t.catalog.specifications),
                ),
              ],
            ),
          ),
          const VGap(AppSpacing.sm),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: switch (_tab) {
                  0 => _MakesTab(
                    onPick: (make) {
                      final vm = context.read<CatalogViewModel>();
                      vm.clearSelection();
                      vm.loadModels(make);
                      setState(() => _tab = 1);
                    },
                  ),
                  1 => _ModelsTab(
                    onPick: (model) => _showYearSelector(context, model),
                    onBack: () => setState(() => _tab = 0),
                  ),
                  2 => _SpecsTab(
                    pickerMode: widget.pickerMode,
                    onBack: () => setState(() => _tab = 0),
                  ),
                  _ => _VehicleSpecsTab(pickerMode: widget.pickerMode),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showYearSelector(BuildContext context, String model) async {
    final vm = context.read<CatalogViewModel>();
    final t = Translations.of(context);
    final make = vm.selectedMake;
    if (make == null) return;
    final yearsFuture = vm.loadYears(make, model);
    await AppBottomSheet.show<void>(
      context: context,
      title: Text('${t.catalog.selectYear} - $model'),
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * 0.55).clamp(320.0, 560.0),
        child: FutureBuilder<List<int>>(
          future: yearsFuture,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: AppLoader());
            }
            final years = snap.data ?? const <int>[];
            if (years.isEmpty) {
              return EmptyState(
                title: t.catalog.noYearsForModel,
                icon: LucideIcons.calendarX,
              );
            }
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AppBreakpoint.gridColumnsFor(
                  MediaQuery.sizeOf(context).width,
                  max: 4,
                ),
                mainAxisSpacing: AppSpacing.xs,
                crossAxisSpacing: AppSpacing.xs,
                childAspectRatio: 2.2,
              ),
              itemCount: years.length,
              itemBuilder: (context, i) {
                final year = years[i];
                return AppButton(
                  isOutlined: true,
                  width: double.infinity,
                  onPressed: () async {
                    Navigator.pop(context);
                    await Future.wait([
                      vm.loadConfigurations(make, model, year),
                      vm.loadEngines(make, model, year),
                      vm.loadTransmissions(make, model, year),
                    ]);
                    if (mounted) setState(() => _tab = 2);
                  },
                  child: Text('$year'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

void _popVehicleSelection(BuildContext context, CatalogViewModel vm) {
  final make = vm.selectedMake;
  final model = vm.selectedModel;
  final year = vm.selectedYear;
  if (make == null || model == null || year == null) return;
  Navigator.of(context).pop(
    buildCatalogSelection(
      make: make,
      model: model,
      year: year,
      engines: vm.engines,
      transmissions: vm.transmissions,
    ),
  );
}

class _MakesTab extends StatefulWidget {
  final ValueChanged<String> onPick;
  const _MakesTab({required this.onPick});
  @override
  State<_MakesTab> createState() => _MakesTabState();
}

class _MakesTabState extends State<_MakesTab> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final makes = vm.filteredMakes;
    if (_search.text != vm.makeQuery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final v = context.read<CatalogViewModel>().makeQuery;
        if (_search.text != v) {
          _search.value = TextEditingValue(
            text: v,
            selection: TextSelection.collapsed(offset: v.length),
          );
        }
      });
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: AppSearchField(
            controller: _search,
            hint: t.catalog.searchMakes,
            onChanged: vm.setMakeQuery,
          ),
        ),
        Expanded(
          child: vm.isLoading
              ? const Center(child: AppLoader())
              : vm.makes.isEmpty
              ? (vm.error != null
                    ? ErrorState(
                        title: t.common.error,
                        message: localizeApiError(
                          vm.error!.code,
                          t,
                          fallback: t.errors.unknownError,
                        ),
                        onRetry: vm.loadMakes,
                      )
                    : EmptyState(
                        title: t.catalog.noMakesFound,
                        icon: LucideIcons.searchX,
                      ))
              : makes.isEmpty
              ? EmptyState(
                  title: t.catalog.noResults,
                  subtitle: t.catalog.nothingMatches,
                  icon: LucideIcons.searchX,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    0,
                    AppSpacing.gutter,
                    AppSpacing.giant * 2,
                  ),
                  itemCount: makes.length,
                  separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final make = makes[i];
                    return AppCard(
                      onTap: () => widget.onPick(make),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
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
                                icon: HugeIcons.strokeRoundedCar01,
                                size: AppIconSize.md,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: Text(
                              make,
                              style: ShadTheme.of(context).textTheme.small
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight01,
                            size: AppIconSize.sm,
                            color: scheme.mutedForeground,
                          ),
                        ],
                      ),
                    ).animate(delay: (20 * i).ms).fadeIn(duration: 180.ms);
                  },
                ),
        ),
      ],
    );
  }
}

class _ModelsTab extends StatefulWidget {
  final ValueChanged<String> onPick;
  final VoidCallback onBack;
  const _ModelsTab({required this.onPick, required this.onBack});
  @override
  State<_ModelsTab> createState() => _ModelsTabState();
}

class _ModelsTabState extends State<_ModelsTab> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final make = vm.selectedMake;
    if (make == null) {
      return EmptyState(
        title: t.catalog.selectMake,
        icon: LucideIcons.arrowLeft,
      );
    }
    final models = vm.filteredModels;
    if (_search.text != vm.modelQuery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final v = context.read<CatalogViewModel>().modelQuery;
        if (_search.text != v) {
          _search.value = TextEditingValue(
            text: v,
            selection: TextSelection.collapsed(offset: v.length),
          );
        }
      });
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            0,
            AppSpacing.gutter,
            8,
          ),
          child: Row(
            children: [
              AppBadge(label: make),
              const HGap(AppSpacing.xs),
              Expanded(
                child: Text(
                  t.catalog.models,
                  style: ShadTheme.of(
                    context,
                  ).textTheme.small.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              AppButton(
                isText: true,
                onPressed: () {
                  vm.clearSelection();
                  widget.onBack();
                },
                child: Text(t.catalog.clearSearch),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: AppSearchField(
            controller: _search,
            hint: t.catalog.searchModels,
            onChanged: vm.setModelQuery,
          ),
        ),
        const VGap(AppSpacing.sm),
        Expanded(
          child: vm.isLoading
              ? const Center(child: AppLoader())
              : vm.models.isEmpty
              ? (vm.error != null
                    ? ErrorState(
                        title: t.common.error,
                        message: localizeApiError(
                          vm.error!.code,
                          t,
                          fallback: t.errors.unknownError,
                        ),
                        onRetry: () => vm.loadModels(make),
                      )
                    : EmptyState(
                        title: t.catalog.noModelsFound,
                        icon: LucideIcons.searchX,
                      ))
              : models.isEmpty
              ? EmptyState(
                  title: t.catalog.noResults,
                  subtitle: t.catalog.nothingMatches,
                  icon: LucideIcons.searchX,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    0,
                    AppSpacing.gutter,
                    AppSpacing.giant * 2,
                  ),
                  itemCount: models.length,
                  separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final model = models[i];
                    return AppCard(
                      onTap: () => widget.onPick(model),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: scheme.secondary.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(AppRadius.badge),
                            ),
                            child: Center(
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedCar02,
                                size: AppIconSize.md,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: Text(
                              model,
                              style: ShadTheme.of(context).textTheme.small
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight01,
                            size: AppIconSize.sm,
                            color: scheme.mutedForeground,
                          ),
                        ],
                      ),
                    ).animate(delay: (20 * i).ms).fadeIn(duration: 180.ms);
                  },
                ),
        ),
      ],
    );
  }
}

class _SpecsTab extends StatelessWidget {
  final bool pickerMode;
  final VoidCallback onBack;
  const _SpecsTab({required this.pickerMode, required this.onBack});
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    if (vm.selectedMake == null || vm.selectedModel == null) {
      return EmptyState(
        title: t.catalog.selectModelFirst,
        icon: LucideIcons.settings2,
      );
    }
    final canUse = pickerMode && vm.selectedYear != null;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vm.selectedMake} ${vm.selectedModel}',
                    style: tt.h4.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${t.catalog.yearLabel} ${vm.selectedYear ?? '--'}',
                    style: tt.muted,
                  ),
                ],
              ),
            ),
            AppButton(
              isText: true,
              onPressed: () {
                vm.clearSelection();
                onBack();
              },
              child: Text(t.catalog.startOver),
            ),
          ],
        ),
        if (canUse) ...[
          const VGap(AppSpacing.sm),
          AppPrimaryButton(
            label: t.catalog.useThisVehicle,
            onPressed: () => _popVehicleSelection(context, vm),
          ),
        ],
        const VGap(AppSpacing.md),
        Text(
          t.catalog.configurations,
          style: tt.large.copyWith(fontWeight: FontWeight.w700),
        ),
        const VGap(AppSpacing.sm),
        if (vm.isLoading)
          const Center(child: AppLoader())
        else if (vm.configurations.isEmpty)
          EmptyState(
            title: t.catalog.noConfigurations,
            icon: LucideIcons.settings,
          )
        else ...[
          for (final c in vm.configurations)
            AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${c.yearFrom} - ${c.yearTo}',
                          style: tt.small.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      AppBadge(outline: true, label: c.market),
                    ],
                  ),
                  const VGap(AppSpacing.xs),
                  Text(
                    '${t.catalog.engines}: ${c.engines.map((e) => e.name).join(', ')}',
                    style: tt.muted,
                  ),
                  const VGap(AppSpacing.xxs),
                  Text(
                    '${t.catalog.transmissions}: ${c.transmissions.map((e) => e.name).join(', ')}',
                    style: tt.muted,
                  ),
                ],
              ),
            ),
        ],
        const VGap(AppSpacing.md),
        Text(
          t.catalog.engines,
          style: tt.large.copyWith(fontWeight: FontWeight.w700),
        ),
        const VGap(AppSpacing.sm),
        if (!vm.isLoading && vm.engines.isEmpty)
          EmptyState(title: t.catalog.noEngines, icon: LucideIcons.cpu)
        else ...[
          for (final e in vm.engines)
            AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                '${e.name} • ${e.displacementCc}cc • ${e.cylinders} cyl • ${e.powerHp} HP • ${e.fuelType}',
                style: tt.small,
              ),
            ),
        ],
        const VGap(AppSpacing.md),
        Text(
          t.catalog.transmissions,
          style: tt.large.copyWith(fontWeight: FontWeight.w700),
        ),
        const VGap(AppSpacing.sm),
        if (!vm.isLoading && vm.transmissions.isEmpty)
          EmptyState(
            title: t.catalog.noTransmissions,
            icon: LucideIcons.settings,
          )
        else ...[
          for (final tr in vm.transmissions)
            AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                '${tr.name} • ${tr.type} • ${tr.gears} ${t.catalog.gearsUnit}',
                style: tt.small,
              ),
            ),
        ],
      ],
    );
  }
}

class _VehicleSpecsTab extends StatefulWidget {
  final bool pickerMode;
  const _VehicleSpecsTab({required this.pickerMode});
  @override
  State<_VehicleSpecsTab> createState() => _VehicleSpecsTabState();
}

class _VehicleSpecsTabState extends State<_VehicleSpecsTab> {
  List<VehicleSpec> _specs = const [];
  bool _loading = false;
  String? _error;
  String? _key;
  String? _selectionKey(CatalogViewModel vm) {
    final m = vm.selectedMake, mo = vm.selectedModel, y = vm.selectedYear;
    if (m == null || mo == null || y == null) return null;
    return '$m|$mo|$y';
  }

  Future<void> _load(CatalogViewModel vm) async {
    final m = vm.selectedMake, mo = vm.selectedModel, y = vm.selectedYear;
    if (m == null || mo == null || y == null) return;
    setState(() => _loading = true);
    await vm.loadSpecs(make: m, model: mo, year: y);
    if (!mounted) return;
    final err = vm.error;
    setState(() {
      _loading = false;
      _key = '$m|$mo|$y';
      _specs = err == null ? vm.specs : const [];
      _error = err == null
          ? null
          : localizeApiError(
              err.code,
              Translations.of(context),
              fallback: Translations.of(context).errors.unknownError,
            );
    });
    vm.clearError();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    final key = _selectionKey(vm);
    if (key == null) {
      return EmptyState(
        title: t.catalog.selectModelFirst,
        icon: LucideIcons.fileText,
      );
    }
    if (!_loading && _key != key) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(context.read<CatalogViewModel>());
      });
    }
    final canUse = widget.pickerMode && vm.selectedYear != null;
    return AppRefresh(
      onRefresh: () => _load(vm),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          Text(
            '${vm.selectedMake} ${vm.selectedModel} ${vm.selectedYear}',
            style: ShadTheme.of(
              context,
            ).textTheme.h4.copyWith(fontWeight: FontWeight.w800),
          ),
          if (canUse) ...[
            const VGap(AppSpacing.sm),
            AppPrimaryButton(
              label: t.catalog.useThisVehicle,
              onPressed: () => _popVehicleSelection(context, vm),
            ),
          ],
          const VGap(AppSpacing.md),
          if (_loading)
            const Center(child: AppLoader())
          else if (_error != null)
            ErrorState(
              title: t.common.error,
              message: _error,
              onRetry: () => _load(vm),
            )
          else if (_specs.isEmpty)
            EmptyState(
              title: t.catalog.noYearsForModel,
              subtitle: t.catalog.nothingMatches,
              icon: LucideIcons.database,
            )
          else ...[
            for (final s in _specs)
              AppCard(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        s.trim,
                        s.body,
                      ].where((p) => p.trim().isNotEmpty).join(' • '),
                      style: ShadTheme.of(
                        context,
                      ).textTheme.small.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.xs),
                    Text('${t.catalog.fuel}: ${s.fuelType}'),
                    Text('${t.catalog.drivetrain}: ${s.driveType}'),
                    Text('${t.common.transmission}: ${s.transmission}'),
                    Text(
                      '${t.common.engine}: ${s.engineCc ?? '--'} cc / ${s.engineCylinders ?? '--'} cyl',
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
