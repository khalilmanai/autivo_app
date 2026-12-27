import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/constants/marketplace_constants.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/tunisian_plate.dart';
import '../../../data/models/marketplace.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/garage_viewmodel.dart';
import '../../viewmodels/marketplace_viewmodel.dart';
import 'marketplace_map.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key, this.listingId});
  final String? listingId;

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<ShadFormState>();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  String? _carId;
  String _governorate = tunisianGovernorates.first.name;
  LatLng _point = tunisianGovernorates.first.center;
  bool _showCarDetails = true;
  bool _showServiceHistory = false;
  bool _acceptOffers = true;
  bool _openForDiscussion = false;
  bool _saving = false;
  bool _loadedExisting = false;

  bool get _isEdit => widget.listingId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final garage = context.read<GarageViewModel>();
      if (garage.cars.isEmpty) {
        await garage.loadCars();
      }
      if (!mounted) return;
      if (_isEdit) {
        final vm = context.read<MarketplaceViewModel>();
        final ok = await vm.loadListing(widget.listingId!);
        if (ok && mounted && !_loadedExisting) {
          final l = vm.selectedListing!;
          _priceController.text = l.price.toStringAsFixed(0);
          _descriptionController.text = l.description;
          _cityController.text = l.location.city;
          _addressController.text = l.location.address ?? '';
          _governorate = l.location.governorate;
          _point = LatLng(l.location.latitude, l.location.longitude);
          _carId = l.carId;
          _showCarDetails = l.showCarDetails;
          _showServiceHistory = l.showServiceHistory;
          _acceptOffers = l.acceptOffers;
          _openForDiscussion = l.openForDiscussion;
          _loadedExisting = true;
          setState(() {});
        }
      } else {
        final cars = context.read<GarageViewModel>().cars;
        if (cars.isNotEmpty) setState(() => _carId = cars.first.id);
      }
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final cars = context.watch<GarageViewModel>().cars;
    final vm = context.watch<MarketplaceViewModel>();
    final canSubmit = !_saving && (_carId != null || _isEdit);

    return AppScaffold(
      title: _isEdit ? t.marketplace.editListing : t.marketplace.listYourCar,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: ShadForm(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: t.marketplace.selectCar),
              const VGap(AppSpacing.sm),
              if (cars.isEmpty && !_isEdit)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.marketplace.createCarFirst,
                        style: tt.p.copyWith(color: scheme.mutedForeground),
                      ),
                      const VGap(AppSpacing.md),
                      AppButton(
                        label: t.marketplace.goToGarage,
                        onPressed: () => context.go('/garage'),
                      ),
                    ],
                  ),
                )
              else
                LabeledSelect<String>(
                  label: t.marketplace.selectCar,
                  placeholder: t.marketplace.selectCarHint,
                  value: _carId,
                  enabled: !_isEdit,
                  items: [
                    for (final car in cars)
                      (car.id, '${car.make} ${car.model} (${car.licensePlate})'),
                  ],
                  onChanged: (v) => setState(() => _carId = v),
                ),
              if (_carId != null) ...[
                const VGap(AppSpacing.xs),
                Builder(
                  builder: (context) {
                    final car = cars.where((c) => c.id == _carId).firstOrNull;
                    if (car == null) return const SizedBox.shrink();
                    return TunisianPlate(
                      plate: car.licensePlate,
                      size: TunisianPlateSize.compact,
                    );
                  },
                ),
              ],
              const VGap(AppSpacing.lg),
              SectionHeader(title: t.marketplace.priceLabel),
              const VGap(AppSpacing.sm),
              AppTextField(
                controller: _priceController,
                label: t.marketplace.askingPrice,
                hint: t.marketplace.priceHint,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveNumber(v, fieldName: t.marketplace.priceLabel),
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _descriptionController,
                label: t.marketplace.description,
                hint: t.marketplace.descriptionHint,
                maxLines: 4,
              ),
              const VGap(AppSpacing.lg),
              SectionHeader(title: t.marketplace.locationDetails),
              const VGap(AppSpacing.sm),
              LabeledSelect<String>(
                label: t.marketplace.governorate,
                value: _governorate,
                items: [for (final g in tunisianGovernorates) (g.name, g.name)],
                onChanged: (name) {
                  final g = findGovernorate(name);
                  setState(() {
                    _governorate = name;
                    if (g != null) _point = g.center;
                  });
                },
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _cityController,
                label: t.marketplace.city,
                hint: t.marketplace.cityHint,
                validator: (v) => Validators.required(v, fieldName: t.marketplace.city),
              ),
              const VGap(AppSpacing.md),
              AppTextField(
                controller: _addressController,
                label: t.marketplace.address,
                hint: t.marketplace.addressHint,
              ),
              const VGap(AppSpacing.md),
              Text(
                t.marketplace.pickOnMap,
                style: tt.small.copyWith(color: scheme.mutedForeground),
              ),
              const VGap(AppSpacing.xs),
              MarketplaceMap(
                point: _point,
                height: 260,
                onPick: (p) => setState(() => _point = p),
              ),
              const VGap(AppSpacing.xs),
              Text(
                '${_point.latitude.toStringAsFixed(5)}, ${_point.longitude.toStringAsFixed(5)}',
                style: tt.small.copyWith(color: scheme.mutedForeground),
              ),
              const VGap(AppSpacing.lg),
              SectionHeader(title: t.marketplace.privacy),
              const VGap(AppSpacing.xs),
              _ToggleRow(
                label: t.marketplace.showCarDetails,
                subtitle: t.marketplace.showCarDetailsSub,
                value: _showCarDetails,
                onChanged: (v) => setState(() => _showCarDetails = v),
              ),
              _ToggleRow(
                label: t.marketplace.showServiceHistory,
                subtitle: t.marketplace.showServiceHistorySub,
                value: _showServiceHistory,
                onChanged: (v) => setState(() => _showServiceHistory = v),
              ),
              _ToggleRow(
                label: t.marketplace.acceptOffers,
                subtitle: t.marketplace.acceptOffersSub,
                value: _acceptOffers,
                onChanged: (v) => setState(() => _acceptOffers = v),
              ),
              _ToggleRow(
                label: t.marketplace.openForDiscussion,
                subtitle: t.marketplace.openForDiscussionSub,
                value: _openForDiscussion,
                onChanged: (v) => setState(() => _openForDiscussion = v),
              ),
              const VGap(AppSpacing.xl),
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    localizeApiException(vm.error, t),
                    style: tt.small.copyWith(color: scheme.destructive),
                  ),
                ),
              AppButton(
                isLoading: _saving,
                onPressed: canSubmit ? _submit : null,
                label: _isEdit ? t.marketplace.updateListing : t.marketplace.publishListing,
                width: double.infinity,
              ),
              const VGap(AppSpacing.giant),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.saveAndValidate() ?? false;
    if (!valid) return;
    final carId = _carId;
    if (carId == null && !_isEdit) {
      AppSnackBar.show(context, t.marketplace.selectCarFirst, error: true);
      return;
    }
    final price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) return;

    setState(() => _saving = true);
    final vm = context.read<MarketplaceViewModel>();
    final location = MarketplaceLocation(
      governorate: _governorate,
      city: _cityController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      latitude: _point.latitude,
      longitude: _point.longitude,
    );

    bool ok;
    String? resultId = widget.listingId;
    if (_isEdit) {
      ok = await vm.updateListing(widget.listingId!, {
        'price': price,
        'description': _descriptionController.text.trim(),
        'location': location.toJson(),
        'showCarDetails': _showCarDetails,
        'showServiceHistory': _showServiceHistory,
        'acceptOffers': _acceptOffers,
        'openForDiscussion': _openForDiscussion,
      });
      resultId = widget.listingId;
    } else {
      final created = await vm.createListing(
        CreateListingRequest(
          carId: carId!,
          price: price,
          description: _descriptionController.text.trim(),
          location: location,
          showCarDetails: _showCarDetails,
          showServiceHistory: _showServiceHistory,
          acceptOffers: _acceptOffers,
          openForDiscussion: _openForDiscussion,
        ),
      );
      ok = created != null;
      resultId = created?.id;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppSnackBar.show(context, t.common.success);
      if (resultId != null) {
        context.go('/marketplace/$resultId');
      } else {
        context.pop();
      }
    } else {
      AppSnackBar.show(context, localizeApiException(vm.error, t), error: true);
    }
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: tt.small.copyWith(fontWeight: FontWeight.w600)),
                const VGap(2),
                Text(
                  subtitle,
                  style: tt.small.copyWith(color: scheme.mutedForeground),
                ),
              ],
            ),
          ),
          const HGap(AppSpacing.sm),
          ShadSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
