import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/dashboard_widgets.dart';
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
      if (!mounted) return;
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
    final vm = context.watch<CatalogViewModel>();
    final hasBreadcrumb =
        vm.selectedMake != null ||
        vm.selectedModel != null ||
        vm.selectedYear != null;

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
          if (hasBreadcrumb) ...[
            const VGap(AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              child: _SelectionBreadcrumbs(
                make: vm.selectedMake,
                model: vm.selectedModel,
                year: vm.selectedYear,
                onTapMake: () => setState(() => _tab = 0),
                onTapModel: () => setState(() => _tab = 1),
                onClear: () {
                  vm.clearSelection();
                  setState(() => _tab = 0);
                },
              ),
            ),
          ],
          const VGap(AppSpacing.xs),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: switch (_tab) {
                  0 => _CatalogMakesView(
                    onPick: (make) {
                      final vm = context.read<CatalogViewModel>();
                      vm.clearSelection();
                      vm.loadModels(make);
                      setState(() => _tab = 1);
                    },
                  ),
                  1 => _CatalogModelsView(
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
                  child: Text(
                    '$year',
                    style: tabularStyle(
                      const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SelectionBreadcrumbs extends StatelessWidget {
  const _SelectionBreadcrumbs({
    required this.make,
    required this.model,
    required this.year,
    required this.onTapMake,
    required this.onTapModel,
    required this.onClear,
  });

  final String? make;
  final String? model;
  final int? year;
  final VoidCallback onTapMake;
  final VoidCallback onTapModel;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final t = Translations.of(context);
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (make != null)
                GestureDetector(
                  onTap: onTapMake,
                  child: AppBadge(label: make!, compact: true),
                ),
              if (model != null) ...[
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  size: 12,
                  color: scheme.mutedForeground,
                ),
                GestureDetector(
                  onTap: onTapModel,
                  child: AppBadge(label: model!, compact: true),
                ),
              ],
              if (year != null) ...[
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  size: 12,
                  color: scheme.mutedForeground,
                ),
                AppBadge(label: '$year', outline: true, compact: true),
              ],
            ],
          ),
        ),
        AppButton(
          isText: true,
          height: 32,
          onPressed: onClear,
          child: Text(
            t.catalog.clearSearch,
            style: TextStyle(fontSize: AppTextScale.small, color: scheme.primary),
          ),
        ),
      ],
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

class _CatalogMakesView extends StatelessWidget {
  const _CatalogMakesView({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    return _CatalogListTab(
      items: vm.filteredMakes,
      allEmpty: vm.makes.isEmpty,
      isLoading: vm.isLoading,
      error: vm.error,
      query: vm.makeQuery,
      searchHint: t.catalog.searchMakes,
      emptyTitle: t.catalog.noMakesFound,
      icon: HugeIcons.strokeRoundedCar01,
      onQueryChanged: vm.setMakeQuery,
      onRetry: vm.loadMakes,
      onPick: onPick,
    );
  }
}

class _CatalogModelsView extends StatelessWidget {
  const _CatalogModelsView({required this.onPick, required this.onBack});
  final ValueChanged<String> onPick;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<CatalogViewModel>();
    final make = vm.selectedMake;
    if (make == null) {
      return EmptyState(
        title: t.catalog.selectMake,
        icon: LucideIcons.arrowLeft,
        action: AppButton(
          isOutlined: true,
          onPressed: onBack,
          label: t.catalog.makes,
        ),
      );
    }
    return _CatalogListTab(
      items: vm.filteredModels,
      allEmpty: vm.models.isEmpty,
      isLoading: vm.isLoading,
      error: vm.error,
      query: vm.modelQuery,
      searchHint: t.catalog.searchModels,
      emptyTitle: t.catalog.noModelsFound,
      icon: HugeIcons.strokeRoundedCar02,
      onQueryChanged: vm.setModelQuery,
      onRetry: () => vm.loadModels(make),
      onPick: onPick,
    );
  }
}

class _CatalogListTab extends StatefulWidget {
  const _CatalogListTab({
    required this.items,
    required this.allEmpty,
    required this.isLoading,
    required this.error,
    required this.query,
    required this.searchHint,
    required this.emptyTitle,
    required this.icon,
    required this.onQueryChanged,
    required this.onRetry,
    required this.onPick,
  });

  final List<String> items;
  final bool allEmpty;
  final bool isLoading;
  final ApiException? error;
  final String query;
  final String searchHint;
  final String emptyTitle;
  final dynamic icon;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onRetry;
  final ValueChanged<String> onPick;

  @override
  State<_CatalogListTab> createState() => _CatalogListTabState();
}

class _CatalogListTabState extends State<_CatalogListTab> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = widget.query;
  }

  @override
  void didUpdateWidget(covariant _CatalogListTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_search.text != widget.query) {
      _search.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: AppSearchField(
            controller: _search,
            hint: widget.searchHint,
            onChanged: widget.onQueryChanged,
          ),
        ),
        Expanded(
          child: widget.isLoading
              ? const Center(child: AppLoader())
              : widget.allEmpty
              ? (widget.error != null
                    ? ErrorState(
                        title: t.common.error,
                        message: localizeApiError(
                          widget.error!.code,
                          t,
                          fallback: t.errors.unknownError,
                        ),
                        onRetry: widget.onRetry,
                      )
                    : EmptyState(
                        title: widget.emptyTitle,
                        icon: LucideIcons.searchX,
                      ))
              : widget.items.isEmpty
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
                  itemCount: widget.items.length,
                  separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final item = widget.items[i];
                    final card = AppCard(
                      onTap: () => widget.onPick(item),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          IconBadge(
                            size: 40,
                            color: scheme.primary,
                            iconWidget: HugeIcon(
                              icon: widget.icon,
                              size: AppIconSize.md,
                              color: scheme.primary,
                            ),
                          ),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: Text(
                              item,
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
                    );
                    if (reduceMotion) return card;
                    return card
                        .animate(delay: (i.clamp(0, 6) * 20).ms)
                        .fadeIn(duration: AppMotion.fast);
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
    final locale = Localizations.localeOf(context).languageCode;
    if (vm.selectedMake == null || vm.selectedModel == null) {
      return EmptyState(
        title: t.catalog.selectModelFirst,
        icon: LucideIcons.settings2,
      );
    }
    final canUse = pickerMode && vm.selectedYear != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.giant * 2,
      ),
      children: [
        HeroCard(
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
                          '${vm.selectedMake} ${vm.selectedModel}',
                          style: tt.h4.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const VGap(2),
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
                const VGap(AppSpacing.md),
                AppPrimaryButton(
                  label: t.catalog.useThisVehicle,
                  onPressed: () => _popVehicleSelection(context, vm),
                ),
              ],
            ],
          ),
        ),
        const VGap(AppSpacing.xl),
        SectionHeader(title: t.catalog.configurations),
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
                          '${c.yearFrom} – ${c.yearTo}',
                          style: tabularStyle(
                            tt.small.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                      AppBadge(outline: true, label: c.market, compact: true),
                    ],
                  ),
                  const VGap(AppSpacing.sm),
                  InfoRow(
                    label: t.catalog.engines,
                    value: c.engines.map((e) => e.name).join(', '),
                  ),
                  InfoRow(
                    label: t.catalog.transmissions,
                    value: c.transmissions.map((e) => e.name).join(', '),
                  ),
                ],
              ),
            ),
        ],
        const VGap(AppSpacing.lg),
        SectionHeader(title: t.catalog.engines),
        if (!vm.isLoading && vm.engines.isEmpty)
          EmptyState(title: t.catalog.noEngines, icon: LucideIcons.cpu)
        else ...[
          for (final e in vm.engines)
            AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.name,
                    style: tt.small.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const VGap(AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      AppBadge(
                        label: '${e.displacementCc} cc',
                        outline: true,
                        compact: true,
                      ),
                      AppBadge(
                        label: '${e.cylinders} cyl',
                        outline: true,
                        compact: true,
                      ),
                      AppBadge(
                        label: '${e.powerHp} HP',
                        compact: true,
                      ),
                      AppBadge(
                        label: getFuelTypeLabel(e.fuelType, locale: locale),
                        color: StatusColors.active,
                        compact: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
        const VGap(AppSpacing.lg),
        SectionHeader(title: t.catalog.transmissions),
        if (!vm.isLoading && vm.transmissions.isEmpty)
          EmptyState(
            title: t.catalog.noTransmissions,
            icon: LucideIcons.settings,
          )
        else ...[
          for (final tr in vm.transmissions)
            AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.name,
                          style: tt.small.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const VGap(2),
                        Text(
                          getTransmissionLabel(tr.type, locale: locale),
                          style: tt.muted,
                        ),
                      ],
                    ),
                  ),
                  AppBadge(
                    label: '${tr.gears} ${t.catalog.gearsUnit}',
                    compact: true,
                  ),
                ],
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
    final locale = Localizations.localeOf(context).languageCode;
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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.sm,
          AppSpacing.gutter,
          AppSpacing.giant * 2,
        ),
        children: [
          HeroCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${vm.selectedMake} ${vm.selectedModel} ${vm.selectedYear}',
                  style: ShadTheme.of(
                    context,
                  ).textTheme.h4.copyWith(fontWeight: FontWeight.w800),
                ),
                if (canUse) ...[
                  const VGap(AppSpacing.md),
                  AppPrimaryButton(
                    label: t.catalog.useThisVehicle,
                    onPressed: () => _popVehicleSelection(context, vm),
                  ),
                ],
              ],
            ),
          ),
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
                      ).textTheme.large.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.sm),
                    const ShadSeparator.horizontal(),
                    const VGap(AppSpacing.sm),
                    InfoRow(
                      label: t.catalog.fuel,
                      value: getFuelTypeLabel(s.fuelType, locale: locale),
                    ),
                    InfoRow(
                      label: t.catalog.drivetrain,
                      value: _drivetrainLabel(s.driveType, t),
                    ),
                    InfoRow(
                      label: t.common.transmission,
                      value: getTransmissionLabel(
                        s.transmission,
                        locale: locale,
                      ),
                    ),
                    InfoRow(
                      label: t.common.engine,
                      value:
                          '${s.engineCc ?? '--'} cc / ${s.engineCylinders ?? '--'} cyl',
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

String _drivetrainLabel(String value, Translations translations) {
  final normalized = value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  return switch (normalized) {
    'fwd' || 'frontwheeldrive' => translations.catalog.frontWheelDrive,
    'rwd' || 'rearwheeldrive' => translations.catalog.rearWheelDrive,
    'awd' || 'allwheeldrive' => translations.catalog.allWheelDrive,
    '4wd' || '4x4' || 'fourwheeldrive' => translations.catalog.fourWheelDrive,
    '2wd' || 'twowheeldrive' => translations.catalog.twoWheelDrive,
    _ => value,
  };
}
