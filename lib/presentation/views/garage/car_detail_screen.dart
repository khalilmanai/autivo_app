import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/car.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/car_part_viewmodel.dart';
import '../../viewmodels/garage_viewmodel.dart';
import '../../viewmodels/maintenance_viewmodel.dart';

class CarDetailScreen extends StatefulWidget {
  final String carId;
  const CarDetailScreen({required this.carId, super.key});

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GarageViewModel>().getCar(widget.carId);
      context.read<CarPartViewModel>().loadParts(widget.carId);
      context.read<MaintenanceViewModel>().loadRecords(widget.carId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final garageVM = context.watch<GarageViewModel>();
    final partVM = context.watch<CarPartViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final cars = garageVM.cars;
    final match = cars.indexWhere((c) => c.id == widget.carId);
    final selected = garageVM.selectedCar;
    final car = match >= 0
        ? cars[match]
        : (selected?.id == widget.carId ? selected : null);

    if (car == null) {
      return AppScaffold(
        title: t.garage.garage,
        leading: _back(context),
        body: garageVM.error != null
            ? ErrorState(
                title: t.common.error,
                message: localizeApiError(
                  garageVM.error!.code,
                  t,
                  fallback: t.errors.unknownError,
                ),
                onRetry: () =>
                    context.read<GarageViewModel>().getCar(widget.carId),
              )
            : const Center(child: AppLoader()),
      );
    }

    Future<void> refresh() async {
      await Future.wait([
        context.read<GarageViewModel>().getCar(widget.carId),
        context.read<CarPartViewModel>().loadParts(widget.carId),
        context.read<MaintenanceViewModel>().loadRecords(widget.carId),
      ]);
    }

    return AppScaffold(
      leading: _back(context),
      actions: [
        _headerAction(
          context,
          icon: HugeIcons.strokeRoundedEdit02,
          tooltip: t.common.edit,
          onPressed: () => _showEditSheet(car),
        ),
        _headerAction(
          context,
          icon: HugeIcons.strokeRoundedMoreVertical,
          tooltip: t.common.details,
          onPressed: () => _showActions(context, car),
        ),
      ],
      body: AppRefresh(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _vehicleSummary(
                context,
                car,
                scheme,
              ).animate().fadeIn(duration: 260.ms).slideY(begin: .04, end: 0),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  0,
                ),
                child: _quickActions(context, car),
              ).animate(delay: 40.ms).fadeIn(duration: 220.ms),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: _tabSelector(context, t),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                120,
              ),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: KeyedSubtree(
                    key: ValueKey(_tab),
                    child: switch (_tab) {
                      0 => _OverviewTab(
                        car: car,
                        healthScore: calculateHealthScore(
                          partVM.parts
                              .map((p) => {'status': p.status})
                              .toList(),
                        ),
                      ),
                      1 => _ServicesTab(carId: car.id),
                      _ => _DetailsTab(car: car),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabSelector(BuildContext context, Translations t) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final labels = [t.common.overview, t.services.services, t.common.details];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: scheme.muted.withValues(alpha: .55),
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            _tabOption(context, index, labels[index], scheme, tt),
        ],
      ),
    );
  }

  Widget _tabOption(
    BuildContext context,
    int index,
    String label,
    ShadColorScheme scheme,
    ShadTextTheme tt,
  ) {
    final selected = _tab == index;
    return Expanded(
      child: AnimatedContainer(
        duration: AppMotion.fast,
        decoration: BoxDecoration(
          color: selected ? scheme.card : const Color(0x00000000),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? scheme.border : const Color(0x00000000),
          ),
        ),
        child: Semantics(
          button: true,
          selected: selected,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              key: ValueKey('car-detail-tab-$index'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _tab = index);
              },
              child: SizedBox(
                height: 40,
                width: double.infinity,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      label,
                      style: tt.small.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.foreground
                            : scheme.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _back(BuildContext context) {
    return AppButton(
      isText: true,
      width: AppIconSize.hero,
      height: AppIconSize.hero,
      onPressed: () => context.pop(),
      child: const HugeIcon(
        icon: HugeIcons.strokeRoundedArrowLeft01,
        size: AppIconSize.md,
      ),
    );
  }

  Widget _headerAction(
    BuildContext context, {
    required dynamic icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        label: tooltip,
        button: true,
        child: AppButton(
          isOutlined: true,
          isText: true,
          color: scheme.card,
          border: Border.all(color: scheme.border),
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: onPressed,
          child: HugeIcon(icon: icon, size: AppIconSize.md),
        ),
      ),
    );
  }

  Widget _quickActions(BuildContext context, Car car) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    Widget item({
      required dynamic icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: AppCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxs,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: icon,
                  size: AppIconSize.md,
                  color: scheme.primary,
                ),
                const VGap(AppSpacing.xs),
                Text(
                  label,
                  style: tt.small.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        item(
          icon: HugeIcons.strokeRoundedHealth,
          label: t.common.health,
          onTap: () => context.push('/health?carId=${car.id}'),
        ),
        item(
          icon: HugeIcons.strokeRoundedWrench01,
          label: t.services.services,
          onTap: () => setState(() => _tab = 1),
        ),
      ],
    );
  }

  Widget _vehicleSummary(
    BuildContext context,
    Car car,
    ShadColorScheme scheme,
  ) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final statusColor =
        statusColorsFor(ShadTheme.of(context).brightness)[car.status] ??
        scheme.mutedForeground;
    final photoUrl = resolveMediaUrl(car.image);
    final plate = car.licensePlate.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < AppBreakpoint.compact;
          final photoHeight = (constraints.maxWidth * (compact ? .68 : .46))
              .clamp(190.0, 320.0);

          return AppCard(
            padding: EdgeInsets.zero,
            radius: AppRadius.card,
            showShadow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  key: const ValueKey('car-detail-photo-hero'),
                  height: photoHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (photoUrl == null)
                        _photoPlaceholder(context, showLabel: true)
                      else
                        Image.network(
                          photoUrl,
                          key: const ValueKey('car-detail-photo-image'),
                          fit: BoxFit.cover,
                          cacheWidth: 960,
                          gaplessPlayback: true,
                          semanticLabel: '${car.make} ${car.model}',
                          loadingBuilder: (context, child, progress) =>
                              progress == null
                              ? child
                              : _photoPlaceholder(context, showLabel: false),
                          errorBuilder: (context, error, stackTrace) =>
                              _photoPlaceholder(context, showLabel: true),
                        ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.28, 1],
                            colors: [Color(0x00000000), Color(0xD9000000)],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: AppSpacing.sm,
                        end: AppSpacing.sm,
                        child: Semantics(
                          button: true,
                          label: t.common.uploadPhoto,
                          child: AppButton(
                            key: const ValueKey('car-detail-photo-action'),
                            isText: true,
                            color: scheme.background.withValues(alpha: .92),
                            border: Border.all(
                              color: scheme.border.withValues(alpha: .7),
                            ),
                            width: AppIconSize.hero,
                            height: AppIconSize.hero,
                            onPressed: () => _pickAndUploadImage(car),
                            child: const HugeIcon(
                              icon: HugeIcons.strokeRoundedCamera01,
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: AppSpacing.md,
                        end: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${car.make} ${car.model}',
                              style: tt.h3.copyWith(
                                color: const Color(0xFFFFFFFF),
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const VGap(AppSpacing.xxs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${car.year}  •  ${getFuelTypeLabel(car.fuelType, locale: locale)}  •  ${getTransmissionLabel(car.transmission, locale: locale)}',
                                  style: tt.small.copyWith(
                                    color: const Color(
                                      0xFFFFFFFF,
                                    ).withValues(alpha: .88),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (plate.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xs,
                                      vertical: AppSpacing.xxs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFFFFFFF,
                                      ).withValues(alpha: .16),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.xs,
                                      ),
                                      border: Border.all(
                                        color: const Color(
                                          0xFFFFFFFF,
                                        ).withValues(alpha: .24),
                                      ),
                                    ),
                                    child: Text(
                                      plate,
                                      style: tt.small.copyWith(
                                        color: const Color(0xFFFFFFFF),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(
                    compact ? AppSpacing.sm : AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          AppBadge(
                            label: getStatusLabel(car.status, locale: locale),
                            color: statusColor,
                          ),
                          if (car.isMaintenanceDue)
                            AppBadge(
                              label: t.common.dueSoon,
                              color: StatusColors.maintenance,
                            ),
                        ],
                      ),
                      const ShadSeparator.horizontal(
                        margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      ),
                      LayoutBuilder(
                        builder: (context, statConstraints) {
                          final columns = statConstraints.maxWidth < 420
                              ? 2
                              : 3;
                          final gap = AppSpacing.xs;
                          final statWidth =
                              (statConstraints.maxWidth - gap * (columns - 1)) /
                              columns;

                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              SizedBox(
                                width: statWidth,
                                child: _summaryStat(
                                  context,
                                  label: t.common.mileage,
                                  value: formatMileage(
                                    car.mileage,
                                    compact: true,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: statWidth,
                                child: _summaryStat(
                                  context,
                                  label: t.catalog.engine,
                                  value: car.engine.isNotEmpty
                                      ? car.engine
                                      : '—',
                                ),
                              ),
                              SizedBox(
                                width: statWidth,
                                child: _summaryStat(
                                  context,
                                  label: t.garage.fuelType,
                                  value: getFuelTypeLabel(
                                    car.fuelType,
                                    locale: locale,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _photoPlaceholder(BuildContext context, {required bool showLabel}) {
    final scheme = ShadTheme.of(context).colorScheme;
    final t = Translations.of(context);

    return ColoredBox(
      color: scheme.muted.withValues(alpha: .65),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedCar01,
              size: 64,
              color: scheme.primary.withValues(alpha: .72),
            ),
            if (showLabel) ...[
              const VGap(AppSpacing.xs),
              Text(
                t.common.addVehiclePhoto,
                style: ShadTheme.of(context).textTheme.small.copyWith(
                  color: scheme.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summaryStat(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.muted.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: scheme.border.withValues(alpha: .65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tt.small.copyWith(
              fontSize: 10,
              color: scheme.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const VGap(AppSpacing.xxs),
          Text(
            value,
            style: tabularStyle(
              tt.small.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.foreground,
              ),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Future<void> _showActions(BuildContext context, Car car) async {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    await showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.mutedForeground.withValues(alpha: .35),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Text('${car.make} ${car.model}', style: tt.h4),
              const VGap(2),
              Text(
                '${car.year}  •  ${car.licensePlate.isNotEmpty ? car.licensePlate : car.vin}',
                style: tt.small.copyWith(color: scheme.mutedForeground),
              ),
              const VGap(AppSpacing.md),
              _action(ctx, HugeIcons.strokeRoundedEdit02, t.common.edit, () {
                Navigator.pop(ctx);
                _showEditSheet(car);
              }),
              const VGap(AppSpacing.xxs),
              _action(
                ctx,
                HugeIcons.strokeRoundedCamera01,
                t.common.uploadPhoto,
                () {
                  Navigator.pop(ctx);
                  _pickAndUploadImage(car);
                },
              ),
              if (car.image != null && car.image!.isNotEmpty) ...[
                const VGap(AppSpacing.xxs),
                _action(
                  ctx,
                  HugeIcons.strokeRoundedImage01,
                  t.common.removePhoto,
                  () {
                    Navigator.pop(ctx);
                    _removeImage(car);
                  },
                ),
              ],
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              ),
              _action(
                ctx,
                HugeIcons.strokeRoundedDelete02,
                t.common.delete,
                () {
                  Navigator.pop(ctx);
                  _confirmDelete(car);
                },
                color: scheme.destructive,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _action(
    BuildContext context,
    dynamic icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    final scheme = ShadTheme.of(context).colorScheme;
    final c = color ?? scheme.foreground;
    final badgeBg = (color ?? scheme.primary).withValues(alpha: 0.1);
    return AppButton(
      isText: true,
      onPressed: onTap,
      width: double.infinity,
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: HugeIcon(icon: icon, size: 18, color: c),
              ),
            ),
            const HGap(12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: c, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(Car car) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    final vm = context.read<GarageViewModel>();
    final ok = await vm.uploadCarImage(car.id, image);
    if (!mounted) return;
    final t = Translations.of(context);
    ShadToaster.of(context).show(
      ShadToast(
        description: Text(
          ok ? t.common.success : localizeApiException(vm.error, t),
        ),
      ),
    );
    if (ok) await vm.getCar(car.id);
  }

  Future<void> _removeImage(Car car) async {
    final vm = context.read<GarageViewModel>();
    final ok = await vm.deleteCarImage(car.id);
    if (!mounted) return;
    final t = Translations.of(context);
    ShadToaster.of(context).show(
      ShadToast(
        description: Text(
          ok ? t.common.success : localizeApiException(vm.error, t),
        ),
      ),
    );
    if (ok) await vm.getCar(car.id);
  }

  Future<void> _showEditSheet(Car car) async {
    await showShadSheet<void>(
      context: context,
      side: ShadSheetSide.bottom,
      builder: (context) => _EditCarSheet(car: car),
    );
  }

  void _confirmDelete(Car car) {
    final t = Translations.of(context);
    showShadDialog<void>(
      context: context,
      builder: (ctx) => ShadDialog(
        title: Text(t.common.delete),
        description: Text(
          t.common.deleteCarConfirm.replaceAll(
            '{name}',
            '${car.make} ${car.model}',
          ),
        ),
        actions: [
          AppButton(
            isOutlined: true,
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.common.cancel),
          ),
          AppButton(
            isDestructive: true,
            onPressed: () async {
              final navigator = Navigator.of(context);
              final vm = context.read<GarageViewModel>();
              Navigator.pop(ctx);
              final success = await vm.deleteCar(car.id);
              if (!mounted) return;
              if (success) {
                navigator.pop();
              } else {
                ShadToaster.of(context).show(
                  ShadToast.destructive(
                    description: Text(localizeApiException(vm.error, t)),
                  ),
                );
              }
            },
            child: Text(t.common.delete),
          ),
        ],
      ),
    );
  }
}

class _EditCarSheet extends StatefulWidget {
  const _EditCarSheet({required this.car});
  final Car car;
  @override
  State<_EditCarSheet> createState() => _EditCarSheetState();
}

class _EditCarSheetState extends State<_EditCarSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _mileage;
  late final TextEditingController _color;
  late final TextEditingController _colorName;
  late final TextEditingController _vin;
  late final TextEditingController _plate;
  late final TextEditingController _engine;
  late final TextEditingController _interval;
  late String _fuelType;
  late String _transmission;
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _make = TextEditingController(text: c.make);
    _model = TextEditingController(text: c.model);
    _year = TextEditingController(text: c.year.toString());
    _mileage = TextEditingController(text: c.mileage.toString());
    _color = TextEditingController(text: c.color);
    _colorName = TextEditingController(text: c.colorName);
    _vin = TextEditingController(text: c.vin);
    _plate = TextEditingController(text: c.licensePlate);
    _engine = TextEditingController(text: c.engine);
    _interval = TextEditingController(text: c.serviceInterval.toString());
    _fuelType = c.fuelType;
    _transmission = c.transmission;
    _status = c.status;
  }

  @override
  void dispose() {
    for (final c in [
      _make,
      _model,
      _year,
      _mileage,
      _color,
      _colorName,
      _vin,
      _plate,
      _engine,
      _interval,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          bottom + AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.mutedForeground.withValues(alpha: .35),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedEdit02,
                          size: AppIconSize.md,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const HGap(AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.common.edit, style: tt.h4),
                          Text(
                            '${widget.car.make} ${widget.car.model}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.small.copyWith(
                              color: scheme.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppButton(
                      isText: true,
                      width: AppIconSize.hero,
                      height: AppIconSize.hero,
                      onPressed: () => Navigator.of(context).pop(),
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedCancel01,
                        size: AppIconSize.md,
                      ),
                    ),
                  ],
                ),
                const VGap(AppSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(title: t.common.basicInformation),
                      const VGap(AppSpacing.sm),
                      _editPair(
                        context,
                        first: AppTextField(
                          controller: _make,
                          label: t.garage.make,
                          validator: (v) =>
                              Validators.required(v, fieldName: t.garage.make),
                        ),
                        second: AppTextField(
                          controller: _model,
                          label: t.garage.model,
                          validator: (v) =>
                              Validators.required(v, fieldName: t.garage.model),
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      _editPair(
                        context,
                        first: AppTextField(
                          controller: _year,
                          label: t.common.year,
                          keyboardType: TextInputType.number,
                          validator: Validators.year,
                        ),
                        second: AppTextField(
                          controller: _mileage,
                          label: t.common.mileage,
                          keyboardType: TextInputType.number,
                          validator: Validators.mileage,
                        ),
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(title: t.common.technicalDetails),
                      const VGap(AppSpacing.sm),
                      AppTextField(
                        controller: _engine,
                        label: t.catalog.engine,
                      ),
                      const VGap(AppSpacing.md),
                      _editPair(
                        context,
                        first: _select(
                          label: t.garage.fuelType,
                          value: _fuelType,
                          items: FuelTypes.values,
                          display: (v) => getFuelTypeLabel(v, locale: locale),
                          onChanged: (v) => setState(() => _fuelType = v),
                        ),
                        second: _select(
                          label: t.common.transmission,
                          value: _transmission,
                          items: const ['manual', 'automatic', 'cvt', 'dct'],
                          display: (v) =>
                              getTransmissionLabel(v, locale: locale),
                          onChanged: (v) => setState(() => _transmission = v),
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      _editPair(
                        context,
                        first: AppTextField(
                          controller: _colorName,
                          label: t.common.colorName,
                        ),
                        second: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _color,
                                label: t.common.colorCode,
                              ),
                            ),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _color,
                              builder: (_, val, _) {
                                final parsed = _parseHexColor(val.text);
                                if (parsed == null) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    left: AppSpacing.xs,
                                    bottom: 10,
                                  ),
                                  child: _ColorSwatchDot(
                                    color: parsed,
                                    size: 26,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      _editPair(
                        context,
                        first: AppTextField(
                          controller: _interval,
                          label: t.garage.serviceInterval,
                          keyboardType: TextInputType.number,
                          validator: (v) => Validators.positiveNumber(
                            v,
                            fieldName: t.garage.serviceInterval,
                          ),
                        ),
                        second: _select(
                          label: t.common.status,
                          value: _status,
                          items: const ['active', 'maintenance', 'inactive'],
                          display: (v) => getStatusLabel(v, locale: locale),
                          onChanged: (v) => setState(() => _status = v),
                        ),
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(title: t.common.vinRegistration),
                      const VGap(AppSpacing.sm),
                      AppTextField(
                        controller: _vin,
                        label: t.garage.vin,
                        validator: Validators.vin,
                      ),
                      const VGap(AppSpacing.md),
                      AppTextField(
                        controller: _plate,
                        label: t.garage.licensePlate,
                        validator: (v) => Validators.required(
                          v,
                          fieldName: t.garage.licensePlate,
                        ),
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.xl),
                AppButton(
                  width: double.infinity,
                  height: 48,
                  isLoading: _saving,
                  onPressed: _saving ? null : _save,
                  child: Text(t.common.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _select({
    required String label,
    required String value,
    required List<String> items,
    required String Function(String) display,
    required ValueChanged<String> onChanged,
  }) => LabeledSelect<String>(
    label: label,
    value: value,
    items: [for (final item in items) (item, display(item))],
    onChanged: onChanged,
  );

  Widget _editPair(
    BuildContext context, {
    required Widget first,
    required Widget second,
  }) {
    final width = MediaQuery.sizeOf(context).width - (AppSpacing.gutter * 2);
    if (width >= 440) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const HGap(AppSpacing.md),
          Expanded(child: second),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [first, const VGap(AppSpacing.md), second],
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final vm = context.read<GarageViewModel>();
    final request = UpdateCarRequest(
      make: _make.text.trim(),
      model: _model.text.trim(),
      year: int.tryParse(_year.text.trim()),
      mileage: int.tryParse(_mileage.text.trim()),
      color: _color.text.trim(),
      colorName: _colorName.text.trim(),
      vin: _vin.text.trim().toUpperCase(),
      licensePlate: _plate.text.trim(),
      engine: _engine.text.trim(),
      serviceInterval: int.tryParse(_interval.text.trim()),
      fuelType: _fuelType,
      transmission: _transmission,
      status: _status,
    );
    final ok = await vm.updateCar(widget.car.id, request);
    if (!mounted) return;
    setState(() => _saving = false);
    final t = Translations.of(context);
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text(localizeApiException(vm.error, t)),
        ),
      );
    }
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.car, required this.healthScore});
  final Car car;
  final int healthScore;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final healthColor = healthScore >= 75
        ? StatusColors.active
        : healthScore >= 45
        ? StatusColors.maintenance
        : scheme.destructive;
    final healthLabel = healthScore >= 75
        ? t.garage.excellent
        : healthScore >= 45
        ? t.garage.fair
        : t.garage.poor;

    final locale = Localizations.localeOf(context).languageCode;
    final interval = car.serviceInterval > 0 ? car.serviceInterval : 10000;
    final intervalProgress = (car.mileage % interval) / interval;
    final remainingKm = interval - (car.mileage % interval);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          glowColor: healthColor,
          child: Row(
            children: [
              CircularScoreGauge(
                score: healthScore,
                color: healthColor,
                size: 76,
                strokeWidth: 7,
              ),
              const HGap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.common.health,
                      style: tt.small.copyWith(
                        color: scheme.mutedForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const VGap(AppSpacing.xxs),
                    Text(
                      healthLabel,
                      style: tt.h4.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const VGap(AppSpacing.xxs),
                    Text(
                      car.isMaintenanceDue
                          ? t.common.dueSoon
                          : t.garage.dashboardSubtitle,
                      style: tt.small.copyWith(
                        color: car.isMaintenanceDue
                            ? StatusColors.maintenance
                            : scheme.mutedForeground,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: AppMotion.fast).slideY(begin: .03, end: 0),
        const VGap(AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProgressMeter(
                label: t.garage.serviceInterval,
                value: car.isMaintenanceDue ? 1.0 : intervalProgress,
                color: car.isMaintenanceDue
                    ? StatusColors.maintenance
                    : scheme.primary,
              ),
              const VGap(AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.services.nextServiceDue,
                    style: tt.muted,
                  ),
                  Text(
                    formatMileage(remainingKm, compact: true),
                    style: tabularStyle(
                      tt.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: car.isMaintenanceDue
                            ? StatusColors.maintenance
                            : scheme.foreground,
                      ),
                    ),
                  ),
                ],
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              InfoRow(
                label: t.common.transmission,
                value: getTransmissionLabel(car.transmission, locale: locale),
              ),
              InfoRow(
                label: t.garage.fuelType,
                value: getFuelTypeLabel(car.fuelType, locale: locale),
              ),
            ],
          ),
        ).animate(delay: 40.ms).fadeIn(duration: AppMotion.fast),
      ],
    );
  }
}

class _ServicesTab extends StatelessWidget {
  const _ServicesTab({required this.carId});
  final String carId;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MaintenanceViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final records = vm.records.where((r) => r.carId == carId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = records.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionHeader(title: t.services.services)),
            AppButton(
              isOutlined: true,
              height: 38,
              onPressed: () => context.push('/services/add?carId=$carId'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const HugeIcon(icon: HugeIcons.strokeRoundedAdd01, size: 16),
                  const HGap(6),
                  Text(t.common.add),
                ],
              ),
            ),
          ],
        ),
        const VGap(AppSpacing.sm),
        if (vm.isLoading && records.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: AppLoader()),
          )
        else if (records.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.muted,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedWrench01,
                      size: 24,
                      color: scheme.mutedForeground,
                    ),
                  ),
                ),
                const VGap(AppSpacing.sm),
                Text(
                  t.services.noUpcomingMaintenance,
                  style: tt.small.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const VGap(AppSpacing.md),
                AppPrimaryButton(
                  label: t.services.addMaintenance,
                  onPressed: () => context.push('/services/add?carId=$carId'),
                ),
              ],
            ),
          )
        else ...[
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        context.push('/services/${recent[i].id}?carId=$carId'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedWrench01,
                                size: 18,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const HGap(AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recent[i].title.isNotEmpty
                                      ? recent[i].title
                                      : recent[i].type,
                                  style: tt.small.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const VGap(2),
                                Text(
                                  formatDate(
                                    recent[i].date,
                                    locale: Localizations.localeOf(
                                      context,
                                    ).languageCode,
                                  ),
                                  style: tt.muted.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const HGap(AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatCurrency(recent[i].cost),
                                style: tt.small.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (recent[i].mileage != null)
                                Text(
                                  formatMileage(
                                    recent[i].mileage!,
                                    compact: true,
                                  ),
                                  style: tt.muted.copyWith(fontSize: 11),
                                ),
                            ],
                          ),
                          const HGap(4),
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight01,
                            size: 16,
                            color: scheme.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i != recent.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.md + 38 + AppSpacing.sm,
                      ),
                      child: ShadSeparator.horizontal(margin: EdgeInsets.zero),
                    ),
                ],
              ],
            ),
          ),
          if (records.length > recent.length) ...[
            const VGap(AppSpacing.sm),
            AppButton(
              isText: true,
              onPressed: () => context.go('/services'),
              child: Text(
                t.common.details,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({required this.car});
  final Car car;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final confidence = _parseConfidence(car.identification.confidence);
    final confidenceText = _formatConfidence(car.identification.confidence);
    final confidenceColor = confidence != null
        ? getHealthColor(confidence.round())
        : scheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: t.common.basicInformation),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              _DetailRow(t.common.year, car.year.toString()),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.garage.licensePlate,
                car.licensePlate.isEmpty ? '—' : car.licensePlate,
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(t.garage.vin, car.vin.isEmpty ? '—' : car.vin),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.catalog.engine,
                car.engine.isEmpty ? '—' : car.engine,
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.common.color,
                car.colorName.isNotEmpty
                    ? car.colorName
                    : (car.color.isNotEmpty ? car.color : '—'),
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.common.transmission,
                getTransmissionLabel(car.transmission, locale: locale),
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.garage.fuelType,
                getFuelTypeLabel(car.fuelType, locale: locale),
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.garage.serviceInterval,
                formatMileage(car.serviceInterval, compact: true),
              ),
            ],
          ),
        ),
        const VGap(AppSpacing.lg),
        SectionHeader(title: t.common.systemMetadata),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.common.method,
                    style: tt.small.copyWith(
                      color: scheme.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AppBadge(
                    label: car.identification.method.toUpperCase(),
                    color: scheme.primary,
                  ),
                ],
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.garage.confidence,
                    style: tt.small.copyWith(
                      color: scheme.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AppBadge(label: confidenceText, color: confidenceColor),
                ],
              ),
              if (confidence != null) ...[
                const VGap(AppSpacing.sm),
                ProgressMeter(
                  value: (confidence / 100).clamp(0.0, 1.0),
                  label: confidenceText,
                  color: confidenceColor,
                ),
              ],
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.common.created,
                formatDateTime(car.createdAt, locale: locale),
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _DetailRow(
                t.common.lastUpdated,
                formatDateTime(car.updatedAt, locale: locale),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 220.ms);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: tt.small.copyWith(
              color: scheme.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const HGap(AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: tt.small.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  const _ColorSwatchDot({required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.border, width: 1.5),
      ),
    );
  }
}

Color? _parseHexColor(String raw) {
  final cleaned = raw.trim().replaceAll('#', '');
  if (cleaned.length != 6 && cleaned.length != 8) return null;
  final value = int.tryParse(cleaned, radix: 16);
  if (value == null) return null;
  return cleaned.length == 6 ? Color(0xFF000000 | value) : Color(value);
}

double? _parseConfidence(String raw) {
  final cleaned = raw.replaceAll('%', '').trim();
  final parsed = double.tryParse(cleaned);
  if (parsed == null) return null;
  return parsed > 0 && parsed <= 1 ? parsed * 100 : parsed;
}

String _formatConfidence(String raw) {
  final percent = _parseConfidence(raw);
  if (percent == null) return raw;
  return '${percent.toStringAsFixed(0)}%';
}
