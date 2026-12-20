import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_date_picker.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/dashboard_widgets.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../data/models/maintenance.dart'
    show Maintenance, UpdateMaintenanceRequest, maintenanceTypesValues;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/maintenance_viewmodel.dart';

class MaintenanceDetailScreen extends StatefulWidget {
  const MaintenanceDetailScreen({
    required this.maintenanceId,
    required this.carId,
    super.key,
  });
  final String maintenanceId;
  final String carId;
  @override
  State<MaintenanceDetailScreen> createState() =>
      _MaintenanceDetailScreenState();
}

class _MaintenanceDetailScreenState extends State<MaintenanceDetailScreen> {
  Maintenance? _record;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _loadFailed = false;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _costController = TextEditingController();
  final _mileageController = TextEditingController();
  final _garageController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _nextServiceController = TextEditingController();
  String _selectedType = 'maintenance';
  DateTime? _selectedDate;
  List<String> _selectedParts = [];

  static const _availableParts = <String>[
    'engine',
    'battery',
    'alternator',
    'radiator',
    'air-filter',
    'oil-filter',
    'belts',
    'transmission',
    'front-left-brake',
    'front-right-brake',
    'rear-left-brake',
    'rear-right-brake',
    'front-left-suspension',
    'front-right-suspension',
    'rear-left-suspension',
    'rear-right-suspension',
    'front-left-tire',
    'front-right-tire',
    'rear-left-tire',
    'rear-right-tire',
    'exhaust',
    'fuel-system',
    'cooling',
    'steering',
    'headlights',
    'tail-lights',
    'body-front',
    'body-rear',
    'interior',
    'electrical',
  ];

  @override
  void initState() {
    super.initState();
    context.read<MaintenanceViewModel>().bindCar(widget.carId);
    _loadRecord();
  }

  Future<void> _loadRecord() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadFailed = false;
      });
    }
    final result = await context.read<MaintenanceViewModel>().getMaintenance(
      widget.carId,
      widget.maintenanceId,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _record = result.data;
        _populateForm();
      } else {
        _loadFailed = true;
      }
    });
  }

  void _populateForm() {
    final r = _record;
    if (r == null) return;
    _titleController.text = r.title;
    _costController.text = r.cost.toString();
    _mileageController.text = r.mileage?.toString() ?? '';
    _garageController.text = r.garage ?? '';
    _categoryController.text = r.category ?? '';
    _notesController.text = r.notes ?? '';
    _nextServiceController.text = r.nextServiceMileage?.toString() ?? '';
    _selectedType = r.type;
    _selectedDate = r.date;
    _selectedParts = List<String>.from(r.parts);
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _costController,
      _mileageController,
      _garageController,
      _categoryController,
      _notesController,
      _nextServiceController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _close() {
    if (_isEditing) {
      setState(() => _isEditing = false);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    return AppScaffold(
      title: _isEditing ? t.common.edit : t.common.details,
      leading: AppButton(
        isText: true,
        width: AppIconSize.hero,
        height: AppIconSize.hero,
        onPressed: _close,
        child: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          size: AppIconSize.md,
        ),
      ),
      actions: [
        if (!_isEditing && _record != null)
          AppButton(
            isText: true,
            width: AppIconSize.hero,
            height: AppIconSize.hero,
            onPressed: () => setState(() => _isEditing = true),
            child: const HugeIcon(
              icon: HugeIcons.strokeRoundedEdit02,
              size: AppIconSize.md,
            ),
          ),
      ],
      body: _isLoading
          ? const Center(child: AppLoader())
          : (_loadFailed || _record == null)
          ? ErrorState(
              title: t.common.somethingWentWrong,
              message: t.common.couldNotLoadRecord,
              onRetry: _loadRecord,
              retryLabel: t.common.retry,
            )
          : AnimatedSwitcher(
              duration: 220.ms,
              child: _isEditing ? _buildEdit(t) : _buildDetail(t),
            ),
    );
  }

  Widget _buildDetail(Translations t) {
    final r = _record!;
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    return ListView(
      key: const ValueKey('detail'),
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        HeroCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppBadge(
                    label: getMaintenanceTypeLabel(r.type, locale: locale),
                  ),
                  const Spacer(),
                  Text(
                    formatDate(r.date, locale: locale),
                    style: tt.muted.copyWith(fontSize: AppTextScale.small),
                  ),
                ],
              ),
              const VGap(AppSpacing.md),
              Text(r.title, style: tt.h3.copyWith(fontWeight: FontWeight.w800)),
              if ((r.garage ?? '').isNotEmpty) ...[
                const VGap(AppSpacing.xxs),
                Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedLocation01,
                      size: AppIconSize.sm,
                      color: scheme.mutedForeground,
                    ),
                    const HGap(AppSpacing.xxs),
                    Text(r.garage!, style: tt.muted),
                  ],
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: AppMotion.fast).slideY(begin: .03, end: 0),
        const VGap(AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: t.common.cost,
                value: formatCurrency(r.cost, locale: locale),
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoney01),
              ),
            ),
            const HGap(AppSpacing.md),
            Expanded(
              child: MetricTile(
                label: t.common.mileage,
                value: r.mileage != null
                    ? formatMileage(r.mileage!)
                    : t.common.notAvailable,
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedRoad01),
              ),
            ),
          ],
        ).animate(delay: 40.ms).fadeIn(),
        if (r.parts.isNotEmpty) ...[
          const VGap(AppSpacing.lg),
          Text(
            t.services.partsReplaced,
            style: tt.large.copyWith(fontWeight: FontWeight.w700),
          ),
          const VGap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final p in r.parts)
                AppBadge(outline: true, label: getPartLabel(p, locale: locale)),
            ],
          ),
        ],
        if ((r.category ?? '').isNotEmpty) ...[
          const VGap(AppSpacing.lg),
          _infoCard(
            context,
            t.common.category,
            r.category!,
            HugeIcons.strokeRoundedTag01,
          ),
        ],
        if ((r.notes ?? '').isNotEmpty) ...[
          const VGap(AppSpacing.md),
          _infoCard(
            context,
            t.common.notes,
            r.notes!,
            HugeIcons.strokeRoundedNote01,
          ),
        ],
        if (r.nextServiceMileage != null) ...[
          const VGap(AppSpacing.md),
          _infoCard(
            context,
            t.services.nextServiceDue,
            formatMileage(r.nextServiceMileage!),
            HugeIcons.strokeRoundedCalendar03,
          ),
        ],
      ],
    );
  }

  Widget _infoCard(
    BuildContext context,
    String label,
    String value,
    dynamic icon,
  ) {
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HugeIcon(icon: icon, size: AppIconSize.sm, color: scheme.primary),
          const HGap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: tt.muted.copyWith(fontSize: AppTextScale.small),
                ),
                const VGap(AppSpacing.xxs),
                Text(
                  value,
                  style: tt.small.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEdit(Translations t) {
    final vm = context.watch<MaintenanceViewModel>();
    final locale = Localizations.localeOf(context).languageCode;
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: ListView(
        key: const ValueKey('edit'),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          LabeledSelect<String>(
            label: t.services.maintenanceType,
            value: _selectedType,
            items: [
              for (final type in maintenanceTypesValues)
                (type, getMaintenanceTypeLabel(type, locale: locale)),
            ],
            onChanged: (v) => setState(() => _selectedType = v),
          ),
          const VGap(AppSpacing.md),
          AppTextField(
            controller: _titleController,
            label: t.common.title,
            validator: (v) => Validators.required(v, fieldName: t.common.title),
          ),
          const VGap(AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _costController,
                  label: t.common.cost,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) =>
                      Validators.positiveNumber(v, fieldName: t.common.cost),
                ),
              ),
              const HGap(AppSpacing.md),
              Expanded(
                child: AppTextField(
                  controller: _mileageController,
                  label: t.common.mileage,
                  keyboardType: TextInputType.number,
                  validator: Validators.mileage,
                ),
              ),
            ],
          ),
          const VGap(AppSpacing.md),
          AppTextField(
            controller: _garageController,
            label: t.garage.garage,
            prefixIcon: const Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                right: AppSpacing.xs,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedStore01,
                size: AppIconSize.sm,
              ),
            ),
          ),
          const VGap(AppSpacing.md),
          AppTextField(
            controller: _categoryController,
            label: t.common.category,
            prefixIcon: const Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                right: AppSpacing.xs,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedTag01,
                size: AppIconSize.sm,
              ),
            ),
          ),
          const VGap(AppSpacing.md),
          Text(
            t.common.date,
            style: tt.small.copyWith(fontWeight: FontWeight.w600),
          ),
          const VGap(AppSpacing.xs),
          AppButton(
            isOutlined: true,
            width: double.infinity,
            height: AppIconSize.hero,
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showAppDatePicker(
                context: context,
                initialDate: _selectedDate ?? now,
                firstDate: DateTime(2000),
                lastDate: now,
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
            child: Row(
              children: [
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedCalendar03,
                  size: AppIconSize.sm,
                ),
                const HGap(AppSpacing.xs),
                Text(
                  _selectedDate != null
                      ? formatDate(_selectedDate!, locale: locale)
                      : t.common.selectDate,
                ),
              ],
            ),
          ),
          const VGap(AppSpacing.md),
          AppTextField(
            controller: _nextServiceController,
            label: t.services.nextServiceKm,
            keyboardType: TextInputType.number,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? null : Validators.mileage(v),
          ),
          const VGap(AppSpacing.md),
          _partsSelector(context, locale),
          const VGap(AppSpacing.md),
          AppTextField(
            controller: _notesController,
            label: t.common.notes,
            maxLines: 4,
          ),
          if (vm.error != null) ...[
            const VGap(AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: scheme.destructive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(
                  color: scheme.destructive.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.circleAlert,
                    size: AppIconSize.sm,
                    color: scheme.destructive,
                  ),
                  const HGap(AppSpacing.xs),
                  Expanded(
                    child: Text(
                      localizeApiException(vm.error, t),
                      style: tt.small.copyWith(color: scheme.destructive),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const VGap(AppSpacing.lg),
          AppPrimaryButton(
            label: t.common.save,
            onPressed: vm.isLoading ? null : _save,
            isLoading: vm.isLoading,
          ),
          const VGap(AppSpacing.sm),
          AppButton(
            isOutlined: true,
            width: double.infinity,
            onPressed: vm.isLoading
                ? null
                : () => setState(() => _isEditing = false),
            child: Text(t.common.cancel),
          ),
        ],
      ),
    );
  }

  Widget _partsSelector(BuildContext context, String locale) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final remaining = _availableParts
        .where((p) => !_selectedParts.contains(p))
        .toList();
    final selectedChips = _selectedParts.map((id) {
      return AppButton(
        isOutlined: true,
        height: 34,
        onPressed: () => setState(() => _selectedParts.remove(id)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              getPartLabel(id, locale: locale),
              style: TextStyle(
                fontSize: AppTextScale.small,
                color: scheme.primary,
              ),
            ),
            const HGap(AppSpacing.xxs),
            const HugeIcon(
              icon: HugeIcons.strokeRoundedCancel01,
              size: AppIconSize.sm,
            ),
          ],
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.services.partsReplaced,
          style: tt.small.copyWith(fontWeight: FontWeight.w600),
        ),
        const VGap(AppSpacing.xs),
        LabeledSelect<String>(
          value: null,
          placeholder: remaining.isEmpty
              ? t.services.allPartsAdded
              : t.services.addPartsReplaced,
          enabled: remaining.isNotEmpty,
          items: [
            for (final id in remaining) (id, getPartLabel(id, locale: locale)),
          ],
          onChanged: (id) => setState(() => _selectedParts.add(id)),
        ),
        if (_selectedParts.isNotEmpty) ...[
          const VGap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: selectedChips,
          ),
        ],
      ],
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final vm = context.read<MaintenanceViewModel>();
    if (vm.isLoading) return;
    final request = UpdateMaintenanceRequest(
      type: _selectedType,
      title: _titleController.text.trim(),
      cost: double.tryParse(_costController.text.trim()),
      mileage: int.tryParse(_mileageController.text.trim()),
      date: _selectedDate,
      garage: _emptyToNull(_garageController),
      category: _emptyToNull(_categoryController),
      notes: _emptyToNull(_notesController),
      parts: _selectedParts.isEmpty ? null : List<String>.from(_selectedParts),
      nextServiceMileage: int.tryParse(_nextServiceController.text.trim()),
    );
    final ok = await vm.updateRecord(widget.maintenanceId, request);
    if (!mounted) return;
    final t = Translations.of(context);
    if (ok) {
      setState(() => _isEditing = false);
      _loadRecord();
      ShadToaster.of(
        context,
      ).show(ShadToast(description: Text(t.common.updated)));
    } else {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text(localizeApiException(vm.error, t)),
        ),
      );
    }
  }

  static String? _emptyToNull(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }
}
