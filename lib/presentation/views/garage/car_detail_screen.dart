import 'package:flutter/services.dart';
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
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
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
import '../services/maintenance_screen.dart' show MaintenanceScreen;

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

    return AppScaffold(
      title: '${car.make} ${car.model}',
      leading: _back(context),
      actions: [
        _headerAction(
          context,
          icon: HugeIcons.strokeRoundedHealth,
          tooltip: t.common.health,
          onPressed: () => context.push('/health?carId=${car.id}'),
        ),
        _headerAction(
          context,
          icon: HugeIcons.strokeRoundedMoreVertical,
          tooltip: t.common.edit,
          onPressed: () => _showActions(context, car),
        ),
      ],
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _header(
              context,
              car,
              scheme,
            ).animate().fadeIn(duration: 260.ms).slideY(begin: .04, end: 0),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                0,
              ),
              child: ShadTabs<int>(
                value: _tab,
                onChanged: (v) => setState(() => _tab = v),
                tabs: [
                  ShadTab(
                    value: 0,
                    content: const SizedBox.shrink(),
                    child: Text(t.common.overview),
                  ),
                  ShadTab(
                    value: 1,
                    content: const SizedBox.shrink(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            t.services.services,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (car.isMaintenanceDue) ...[
                          const HGap(6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: StatusColors.maintenance,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ShadTab(
                    value: 2,
                    content: const SizedBox.shrink(),
                    child: Text(t.common.details),
                  ),
                ],
              ),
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
                        partVM.parts.map((p) => {'status': p.status}).toList(),
                      ),
                    ),
                    1 => ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      child: SizedBox(
                        height: (MediaQuery.sizeOf(context).height * 0.64)
                            .clamp(440.0, 680.0),
                        child: const MaintenanceScreen(),
                      ),
                    ),
                    _ => _DetailsTab(car: car),
                  },
                ),
              ),
            ),
          ),
        ],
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

  Widget _header(BuildContext context, Car car, ShadColorScheme scheme) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final statusColor =
        statusColorsFor(ShadTheme.of(context).brightness)[car.status] ??
        scheme.mutedForeground;
    final hasImage = car.image != null && car.image!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        0,
      ),
      child: HeroCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.hero),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: hasImage
                        ? Image.network(
                            car.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _fallback(scheme, car),
                          )
                        : _fallback(scheme, car),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.35, 1.0],
                            colors: [
                              const Color(0x33000000),
                              const Color(0x00000000),
                              const Color(0xE00C0C0E),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    top: AppSpacing.md,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppBadge(
                          label: getStatusLabel(car.status, locale: locale),
                          color: statusColor,
                        ),
                        GestureDetector(
                          onTap: () => _pickAndUploadImage(car),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x99121214),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: const Color(0x33FFFFFF),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const HugeIcon(
                                  icon: HugeIcons.strokeRoundedCamera01,
                                  size: 14,
                                  color: Color(0xFFFFFFFF),
                                ),
                                const HGap(AppSpacing.xxs),
                                Text(
                                  t.common.uploadPhoto,
                                  style: tt.small.copyWith(
                                    color: const Color(0xFFFFFFFF),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    bottom: AppSpacing.md,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${car.make} ${car.model}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tt.h3.copyWith(
                                  color: const Color(0xFFFFFFFF),
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                ),
                              ),
                              const VGap(4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x2EFFFFFF),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      car.year.toString(),
                                      style: tt.small.copyWith(
                                        color: const Color(0xFFFFFFFF),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const HGap(AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      car.licensePlate.isNotEmpty
                                          ? car.licensePlate
                                          : car.vin,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.small.copyWith(
                                        color: const Color(0xE0FFFFFF),
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (car.isMaintenanceDue) ...[
                          const HGap(AppSpacing.sm),
                          AppBadge(
                            label: t.common.dueSoon,
                            color: StatusColors.maintenance,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      isOutlined: true,
                      height: 46,
                      onPressed: () => _showEditSheet(car),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedEdit02,
                            size: AppIconSize.sm,
                          ),
                          const HGap(AppSpacing.xs),
                          Flexible(
                            child: Text(
                              t.common.edit,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const HGap(AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      height: 46,
                      onPressed: () => context.push('/health?carId=${car.id}'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedHealth,
                            size: AppIconSize.sm,
                          ),
                          const HGap(AppSpacing.xs),
                          Flexible(
                            child: Text(
                              t.common.health,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallback(ShadColorScheme scheme, Car car) {
    return GestureDetector(
      onTap: () => _pickAndUploadImage(car),
      child: ColoredBox(
        color: scheme.muted,
        child: Center(
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedCar01,
            size: AppSpacing.giant,
            color: scheme.mutedForeground.withValues(alpha: 0.65),
          ),
        ),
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
    final locale = Localizations.localeOf(context).languageCode;
    final progress = car.serviceProgress.clamp(0.0, 1.0);
    final progressColor = car.isMaintenanceDue
        ? StatusColors.maintenance
        : scheme.primary;
    final parsedColor = _parseHexColor(car.color);
    final colorLabel = car.colorName.isNotEmpty ? car.colorName : car.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: t.common.mileage,
                value: formatMileage(car.mileage),
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedDashboardSpeed01,
                ),
              ),
            ),
            const HGap(AppSpacing.md),
            Expanded(
              child: MetricTile(
                label: t.common.health,
                value: '$healthScore%',
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedFavourite),
                accent: getHealthColor(healthScore),
              ),
            ),
          ],
        ),
        const VGap(AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: progressColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedDashboardSpeed01,
                        size: 18,
                        color: progressColor,
                      ),
                    ),
                  ),
                  const HGap(AppSpacing.sm),
                  Expanded(
                    child: Text(
                      t.services.schedule,
                      style: tt.large.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (car.isMaintenanceDue)
                    AppBadge(
                      label: t.common.dueSoon,
                      color: StatusColors.maintenance,
                    )
                  else
                    AppBadge(
                      label: '${(progress * 100).round()}%',
                      color: scheme.primary,
                    ),
                ],
              ),
              const VGap(AppSpacing.md),
              ProgressMeter(
                value: progress,
                label: formatMileage(car.serviceInterval),
                color: progressColor,
              ),
            ],
          ),
        ),
        const VGap(AppSpacing.xl),
        SectionHeader(title: t.common.specs),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SpecGridItem(
                      label: t.catalog.engine,
                      value: car.engine,
                    ),
                  ),
                  const HGap(AppSpacing.md),
                  Expanded(
                    child: _SpecGridItem(
                      label: t.common.transmission,
                      value: getTransmissionLabel(
                        car.transmission,
                        locale: locale,
                      ),
                    ),
                  ),
                ],
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _SpecGridItem(
                      label: t.catalog.fuel,
                      value: getFuelTypeLabel(car.fuelType, locale: locale),
                    ),
                  ),
                  const HGap(AppSpacing.md),
                  Expanded(
                    child: _SpecGridItem(
                      label: t.common.year,
                      value: car.year.toString(),
                    ),
                  ),
                ],
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _SpecGridItem(
                label: t.common.colorName,
                value: colorLabel,
                leading: parsedColor != null
                    ? _ColorSwatchDot(color: parsedColor, size: 16)
                    : null,
              ),
            ],
          ),
        ),
        const VGap(AppSpacing.xl),
        SectionHeader(title: t.common.vinRegistration),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              _CopyableCodeRow(
                label: t.garage.vin,
                value: car.vin.isNotEmpty ? car.vin : t.common.notAvailable,
                isCopyable: car.vin.isNotEmpty,
                letterSpacing: 0.7,
              ),
              const ShadSeparator.horizontal(
                margin: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              _CopyableCodeRow(
                label: t.garage.licensePlate,
                value: car.licensePlate,
                isCopyable: car.licensePlate.isNotEmpty,
                isPlateStyle: true,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 220.ms);
  }
}

class _SpecGridItem extends StatelessWidget {
  const _SpecGridItem({required this.label, required this.value, this.leading});

  final String label;
  final String value;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tt.small.copyWith(
            color: scheme.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
        const VGap(AppSpacing.xxs),
        Row(
          children: [
            if (leading != null) ...[leading!, const HGap(AppSpacing.xs)],
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.large.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CopyableCodeRow extends StatelessWidget {
  const _CopyableCodeRow({
    required this.label,
    required this.value,
    this.isCopyable = false,
    this.isPlateStyle = false,
    this.letterSpacing,
  });

  final String label;
  final String value;
  final bool isCopyable;
  final bool isPlateStyle;
  final double? letterSpacing;

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final display = value.isEmpty ? '-' : value;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: tt.small.copyWith(
                  color: scheme.mutedForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const VGap(AppSpacing.xs),
              if (isPlateStyle && value.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.muted.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: scheme.border),
                  ),
                  child: Text(
                    display,
                    style: tt.large.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                )
              else
                Text(
                  display,
                  style: tt.large.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: letterSpacing,
                  ),
                ),
            ],
          ),
        ),
        if (isCopyable)
          AppButton(
            isOutlined: true,
            width: 38,
            height: 38,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (!context.mounted) return;
              ShadToaster.of(context).show(
                ShadToast(
                  description: Text(Translations.of(context).common.success),
                ),
              );
            },
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedCopy01,
              size: 16,
              color: scheme.primary,
            ),
          ),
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
