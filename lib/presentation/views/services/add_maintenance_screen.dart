import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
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
import '../../../core/widgets/error_feedback.dart';
import '../../../data/models/maintenance.dart'
    show CreateMaintenanceRequest, maintenanceTypesValues;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/maintenance_viewmodel.dart';

class AddMaintenanceScreen extends StatefulWidget {
  final String carId;
  const AddMaintenanceScreen({required this.carId, super.key});
  @override
  State<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends State<AddMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _costController = TextEditingController();
  final _mileageController = TextEditingController();
  final _garageController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _nextServiceController = TextEditingController();

  String _selectedType = maintenanceTypesValues.first;
  DateTime _selectedDate = DateTime.now();
  final List<String> _selectedParts = [];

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MaintenanceViewModel>().bindCar(widget.carId);
    });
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

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.watch<MaintenanceViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;

    return AppScaffold(
      title: t.services.addMaintenance,
      maxContentWidth: AppBreakpoint.formMaxWidth,
      leading: AppButton(
        isText: true,
        width: AppIconSize.hero,
        height: AppIconSize.hero,
        onPressed: () => context.pop(),
        child: const HugeIcon(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          size: AppIconSize.md,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.giant,
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: t.services.maintenanceType),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LabeledSelect<String>(
                        label: t.services.maintenanceType,
                        value: _selectedType,
                        items: [
                          for (final type in maintenanceTypesValues)
                            (
                              type,
                              getMaintenanceTypeLabel(type, locale: locale),
                            ),
                        ],
                        onChanged: (v) => setState(() => _selectedType = v),
                      ),
                      const VGap(AppSpacing.md),
                      AppTextField(
                        controller: _categoryController,
                        label: t.common.category,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.sm,
                            end: AppSpacing.xs,
                          ),
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedTag01,
                            size: AppIconSize.sm,
                            color: scheme.mutedForeground,
                          ),
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      AppTextField(
                        controller: _titleController,
                        label: t.common.title,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            Validators.required(v, fieldName: t.common.title),
                      ),
                      const VGap(AppSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _costController,
                              label: t.common.cost,
                              hint: t.common.cost,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.next,
                              validator: (v) => Validators.positiveNumber(
                                v,
                                fieldName: t.common.cost,
                              ),
                            ),
                          ),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: AppTextField(
                              controller: _mileageController,
                              label: t.common.mileage,
                              hint: t.common.mileage,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: Validators.mileage,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.xl),
                SectionHeader(title: t.services.schedule),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _garageController,
                        label: t.garage.garage,
                        hint: t.garage.garage,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.sm,
                            end: AppSpacing.xs,
                          ),
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedStore01,
                            size: AppIconSize.sm,
                            color: scheme.mutedForeground,
                          ),
                        ),
                      ),
                      const VGap(AppSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _dateField(context)),
                          const HGap(AppSpacing.md),
                          Expanded(
                            child: AppTextField(
                              controller: _nextServiceController,
                              label: t.services.nextServiceKm,
                              hint: t.services.nextServiceMileage,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: (v) => Validators.positiveNumber(
                                v,
                                fieldName: t.services.nextServiceMileage,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.xl),
                SectionHeader(title: t.common.details),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _partsSelector(context),
                      const VGap(AppSpacing.md),
                      AppTextField(
                        controller: _notesController,
                        label: t.common.notes,
                        hint: t.parts.conditionDetailsHint,
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
                const VGap(AppSpacing.xl),
                AppPrimaryButton(
                  label: t.common.save,
                  onPressed: vm.isLoading ? null : _submit,
                  isLoading: vm.isLoading,
                ),
                ErrorFeedback(error: vm.error),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.common.date,
          style: tt.small.copyWith(fontWeight: FontWeight.w600),
        ),
        const VGap(AppSpacing.xs),
        AppButton(
          isOutlined: true,
          width: double.infinity,
          height: AppSpacing.compactInputHeight,
          onPressed: () async {
            final now = DateTime.now();
            final picked = await showAppDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: now,
            );
            if (picked != null) setState(() => _selectedDate = picked);
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HugeIcon(
                icon: HugeIcons.strokeRoundedCalendar03,
                size: AppIconSize.sm,
              ),
              const HGap(AppSpacing.xs),
              Flexible(
                child: Text(
                  formatDate(
                    _selectedDate,
                    locale: Localizations.localeOf(context).toString(),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _partsSelector(BuildContext context) {
    final t = Translations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final remaining = _availableParts
        .where((p) => !_selectedParts.contains(p))
        .toList();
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
            children: [
              for (final id in _selectedParts)
                AppButton(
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
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final vm = context.read<MaintenanceViewModel>();
    if (vm.isLoading) return;
    if (widget.carId.isEmpty) {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text(Translations.of(context).catalog.selectVehicle),
        ),
      );
      return;
    }
    vm.bindCar(widget.carId);
    String? trimmed(TextEditingController c) {
      final v = c.text.trim();
      return v.isEmpty ? null : v;
    }

    final request = CreateMaintenanceRequest(
      type: _selectedType,
      title: _titleController.text.trim(),
      cost: double.tryParse(_costController.text.trim()) ?? 0,
      mileage: int.tryParse(_mileageController.text.trim()),
      date: _selectedDate,
      garage: trimmed(_garageController),
      category: trimmed(_categoryController),
      notes: trimmed(_notesController),
      parts: List<String>.from(_selectedParts),
      nextServiceMileage: int.tryParse(_nextServiceController.text.trim()),
    );
    final ok = await vm.createRecord(request);
    if (!mounted) return;
    final t = Translations.of(context);
    if (ok) {
      ShadToaster.of(
        context,
      ).show(ShadToast(description: Text(t.common.success)));
      context.pop();
    } else {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text(localizeApiException(vm.error, t)),
        ),
      );
    }
  }
}
