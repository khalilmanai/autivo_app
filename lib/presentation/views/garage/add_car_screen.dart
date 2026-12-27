import 'dart:io';

import 'package:flutter/services.dart' show TextInputAction;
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
import '../../../core/widgets/error_feedback.dart';
import '../../../core/widgets/tunisian_plate.dart';
import '../../../data/models/car.dart' show CreateCarRequest;
import '../../../data/models/vin_decode.dart' show VinDecodeResult;
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/garage_viewmodel.dart';
import '../catalog/catalog_selection.dart';
import 'catalog_prefill.dart';

class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  /// One [Form] per wizard step.
  ///
  /// A single shared [Form] was a real bug: swapping [_currentStep] put the
  /// new step's fields at the *same* position in the tree, so Flutter reused
  /// the previous step's [FormField] state. The field then displayed the new
  /// controller's text while still validating the old value, which made Save
  /// impossible (step 2 always failed validation on a perfectly valid
  /// mileage). Distinct keys force a fresh form â€” and a fresh field state â€”
  /// whenever the step changes.
  final _basicFormKey = GlobalKey<FormState>();
  final _detailsFormKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _mileageController = TextEditingController();
  final _colorController = TextEditingController();
  final _colorNameController = TextEditingController();
  final _vinController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _engineController = TextEditingController();
  final _serviceIntervalController = TextEditingController();

  String _selectedFuelType = 'gasoline';
  String _selectedTransmission = 'manual';
  bool _fuelTypeTouched = false;
  bool _transmissionTouched = false;
  int _currentStep = 0;
  final String _selectedStatus = 'active';
  String? _imagePath;

  @override
  void dispose() {
    _scrollController.dispose();
    for (final c in [
      _makeController,
      _modelController,
      _yearController,
      _mileageController,
      _colorController,
      _colorNameController,
      _vinController,
      _licensePlateController,
      _engineController,
      _serviceIntervalController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final garageVM = context.watch<GarageViewModel>();
    final scheme = ShadTheme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;

    return AppScaffold(
      title: t.garage.addCar,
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
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Form(
            key: _currentStep == 0 ? _basicFormKey : _detailsFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _stepIndicator(t, scheme),
                const VGap(AppSpacing.lg),
                if (_currentStep == 0)
                  _buildBasicInformation(context, t, scheme, locale)
                else
                  _buildTechnicalDetails(context, t, locale),
                const VGap(AppSpacing.xl),
                if (_currentStep == 0)
                  AppPrimaryButton(
                    label: t.common.next,
                    icon: LucideIcons.arrowRight,
                    onPressed: _showTechnicalDetails,
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          isOutlined: true,
                          onPressed: _showBasicInformation,
                          child: Text(t.common.back),
                        ),
                      ),
                      const HGap(AppSpacing.md),
                      Expanded(
                        child: AppPrimaryButton(
                          label: t.common.save,
                          icon: LucideIcons.check,
                          onPressed: garageVM.isLoading ? null : _submit,
                          isLoading: garageVM.isLoading,
                        ),
                      ),
                    ],
                  ),
                ErrorFeedback(error: garageVM.error),
                const VGap(AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepIndicator(Translations t, ShadColorScheme scheme) {
    final title = _currentStep == 0
        ? t.common.basicInformation
        : t.common.technicalDetails;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: ShadTheme.of(
                    context,
                  ).textTheme.large.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${_currentStep + 1} / 2',
                style: ShadTheme.of(
                  context,
                ).textTheme.muted.copyWith(color: scheme.mutedForeground),
              ),
            ],
          ),
          const VGap(AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
                const HGap(AppSpacing.xs),
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    height: 5,
                    decoration: BoxDecoration(
                      color: _currentStep == 1 ? scheme.primary : scheme.border,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformation(
    BuildContext context,
    Translations t,
    ShadColorScheme scheme,
    String locale,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildImagePicker(
          context,
          scheme,
        ).animate().fadeIn(duration: 240.ms).slideY(begin: .04, end: 0),
        const VGap(AppSpacing.lg),
        _section(t.common.basicInformation),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _responsivePair(
                context,
                first: AppTextField(
                  controller: _makeController,
                  label: t.garage.make,
                  hint: 'Toyota',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, fieldName: t.garage.make),
                ),
                second: AppTextField(
                  controller: _modelController,
                  label: t.garage.model,
                  hint: 'Camry',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, fieldName: t.garage.model),
                ),
              ),
              const VGap(AppSpacing.sm),
              AppButton(
                isOutlined: true,
                height: AppIconSize.hero,
                onPressed: _browseCatalog,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedBookOpen01,
                      size: AppIconSize.sm,
                    ),
                    const HGap(AppSpacing.xs),
                    Text(t.garage.browseCatalog),
                  ],
                ),
              ),
              const VGap(AppSpacing.md),
              _responsivePair(
                context,
                first: AppTextField(
                  controller: _yearController,
                  label: t.common.year,
                  hint: '2024',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: Validators.year,
                ),
                second: LabeledSelect<String>(
                  label: t.garage.fuelType,
                  value: _selectedFuelType,
                  items: [
                    for (final v in FuelTypes.values)
                      (v, getFuelTypeLabel(v, locale: locale)),
                  ],
                  onChanged: (v) => setState(() {
                    _selectedFuelType = v;
                    _fuelTypeTouched = true;
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTechnicalDetails(
    BuildContext context,
    Translations t,
    String locale,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(t.common.technicalDetails),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _responsivePair(
                context,
                first: LabeledSelect<String>(
                  label: t.common.transmission,
                  value: _selectedTransmission,
                  items: [
                    for (final v in const ['manual', 'automatic', 'cvt', 'dct'])
                      (v, getTransmissionLabel(v, locale: locale)),
                  ],
                  onChanged: (v) => setState(() {
                    _selectedTransmission = v;
                    _transmissionTouched = true;
                  }),
                ),
                second: AppTextField(
                  controller: _mileageController,
                  label: t.common.mileage,
                  hint: '0',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: Validators.mileage,
                ),
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _engineController,
                label: t.catalog.engine,
                hint: '2.0L Turbo',
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    Validators.required(v, fieldName: t.catalog.engine),
              ),
              const VGap(AppSpacing.md),
              _responsivePair(
                context,
                first: AppTextField(
                  controller: _colorNameController,
                  label: t.common.colorName,
                  hint: t.garage.colorNameHint,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, fieldName: t.common.colorName),
                ),
                second: AppTextField(
                  controller: _colorController,
                  label: t.common.colorCode,
                  hint: '#1A2B3C',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, fieldName: t.common.colorCode),
                ),
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _vinController,
                label: t.garage.vin,
                hint: t.garage.vinHint,
                textInputAction: TextInputAction.next,
                validator: Validators.vin,
                suffixIcon: AppButton(
                  isText: true,
                  width: AppSpacing.huge,
                  height: AppSpacing.huge,
                  onPressed: _scanVin,
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedQrCode,
                    size: AppIconSize.sm,
                  ),
                ),
              ),
              const VGap(AppSpacing.md),
              TunisianPlateField(
                controller: _licensePlateController,
                label: t.garage.licensePlate,
                hint: '241 تونس 1234',
                validator: Validators.licensePlate,
                onChanged: (_) => setState(() {}),
              ),
              const VGap(AppSpacing.xs),
              Text(
                t.marketplace.plateFormatHint,
                style: ShadTheme.of(context).textTheme.muted.copyWith(
                  color: ShadTheme.of(context).colorScheme.mutedForeground,
                  fontSize: AppTextScale.caption,
                ),
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _serviceIntervalController,
                label: t.garage.serviceInterval,
                hint: '10000',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.positiveNumber(
                  v,
                  fieldName: t.garage.serviceInterval,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showTechnicalDetails() {
    if (!(_basicFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _currentStep = 1);
    _scrollToTop();
  }

  void _showBasicInformation() {
    FocusScope.of(context).unfocus();
    setState(() => _currentStep = 0);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  Widget _section(String title) => SectionHeader(title: title);

  Widget _responsivePair(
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

  Widget _buildImagePicker(BuildContext context, ShadColorScheme scheme) {
    final tt = ShadTheme.of(context).textTheme;
    final availableWidth =
        MediaQuery.sizeOf(context).width - (AppSpacing.gutter * 2);
    final pickerHeight = (availableWidth * 9 / 16).clamp(180.0, 240.0);
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: pickerHeight,
        decoration: BoxDecoration(
          color: scheme.muted.withValues(alpha: .35),
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: scheme.border),
        ),
        child: _imagePath != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                    child: Image.file(
                      File(_imagePath!),
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: AppButton(
                      isOutlined: true,
                      width: AppIconSize.hero,
                      height: AppIconSize.hero,
                      onPressed: _pickImage,
                      borderRadius: AppRadius.button,
                      child: const HugeIcon(
                        icon: HugeIcons.strokeRoundedCamera01,
                        size: AppIconSize.sm,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: AppSpacing.giant,
                    height: AppSpacing.giant,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCamera01,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const VGap(AppSpacing.sm),
                  Text(
                    Translations.of(context).common.addVehiclePhoto,
                    style: tt.small.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _imagePath = image.path);
  }

  Future<void> _scanVin() async {
    final result = await context.push<Object?>('/garage/vin-decode');
    if (!mounted || result == null) return;
    if (result is VinDecodeResult) {
      _applyVinDecode(result);
      return;
    }
    if (result is String &&
        result.isNotEmpty &&
        _vinController.text.trim().isEmpty) {
      _vinController.text = result;
    }
  }

  void _applyVinDecode(VinDecodeResult result) {
    setState(() {
      void fill(TextEditingController c, String v) {
        if (c.text.trim().isEmpty && v.trim().isNotEmpty) c.text = v.trim();
      }

      fill(_vinController, result.vin);
      fill(_makeController, result.make);
      fill(_modelController, result.model);
      if (_yearController.text.trim().isEmpty && result.year > 0) {
        _yearController.text = result.year.toString();
      }
      final engine = [
        result.engineCylinders,
        result.engineHP,
        result.engineDisplacementL.isNotEmpty
            ? '${result.engineDisplacementL}L'
            : '',
      ].where((s) => s.isNotEmpty).join(' â€¢ ');
      fill(_engineController, engine);
      final fuel = normalizeFuelType(
        result.fuelType.isNotEmpty ? result.fuelType : result.fuelLabel,
      );
      if (!_fuelTypeTouched && fuel != null) _selectedFuelType = fuel;
      final trans = normalizeTransmission(result.transmission);
      if (!_transmissionTouched && trans != null) _selectedTransmission = trans;
    });
  }

  Future<void> _browseCatalog() async {
    final selection = await context.push<CatalogVehicleSelection>(
      '/catalog/picker',
    );
    if (!mounted || selection == null) return;
    final prefill = computeCarPrefill(
      selection: selection,
      currentMake: _makeController.text,
      currentModel: _modelController.text,
      currentYear: _yearController.text,
      currentEngine: _engineController.text,
      currentFuelType: _selectedFuelType,
      currentTransmission: _selectedTransmission,
      fuelTypeLocked: _fuelTypeTouched,
      transmissionLocked: _transmissionTouched,
    );
    setState(() {
      void fill(TextEditingController c, String? v) {
        if (v != null) c.text = v;
      }

      fill(_makeController, prefill.make);
      fill(_modelController, prefill.model);
      fill(_yearController, prefill.year);
      fill(_engineController, prefill.engine);
      if (prefill.fuelType != null) _selectedFuelType = prefill.fuelType!;
      if (prefill.transmission != null) {
        _selectedTransmission = prefill.transmission!;
      }
    });
  }

  Future<void> _submit() async {
    if (!(_detailsFormKey.currentState?.validate() ?? false)) return;
    final vm = context.read<GarageViewModel>();
    if (vm.isLoading) return;
    final request = CreateCarRequest(
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      year: int.tryParse(_yearController.text.trim()) ?? DateTime.now().year,
      fuelType: _selectedFuelType,
      transmission: _selectedTransmission,
      mileage: int.tryParse(_mileageController.text.trim()) ?? 0,
      color: _colorController.text.trim(),
      colorName: _colorNameController.text.trim(),
      vin: _vinController.text.trim().toUpperCase(),
      licensePlate: formatTunisianPlate(_licensePlateController.text),
      engine: _engineController.text.trim(),
      status: _selectedStatus,
      serviceInterval:
          int.tryParse(_serviceIntervalController.text.trim()) ?? 10000,
    );
    final car = await vm.createCar(request);
    if (!mounted) return;
    if (car != null) {
      final imagePath = _imagePath;
      if (imagePath != null) {
        final imageUploaded = await vm.uploadCarImage(car.id, XFile(imagePath));
        if (!mounted) return;
        if (!imageUploaded) {
          ShadToaster.of(context).show(
            ShadToast.destructive(
              description: Text(
                localizeApiException(vm.error, Translations.of(context)),
              ),
            ),
          );
        }
      }
      context.pop();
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
}
