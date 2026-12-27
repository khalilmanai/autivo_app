import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../core/widgets/tunisian_plate.dart';
import '../../../data/models/marketplace.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/marketplace_viewmodel.dart';
import 'marketplace_map.dart';

class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({required this.listingId, super.key});
  final String listingId;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final vm = context.read<MarketplaceViewModel>();
    await vm.loadListing(widget.listingId);
    final listing = vm.selectedListing;
    if (listing != null && mounted) {
      final myId = context.read<AuthViewModel>().user?.id;
      if (myId != null && listing.ownerId == myId) {
        await vm.loadOffers(widget.listingId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MarketplaceViewModel>();
    final listing = vm.selectedListing;
    final myId = context.watch<AuthViewModel>().user?.id;
    final isOwner = listing != null && myId != null && listing.ownerId == myId;

    return AppScaffold(
      title: t.marketplace.marketplace,
      actions: [
        if (isOwner)
          AppButton(
            isText: true,
            width: AppIconSize.hero,
            height: AppIconSize.hero,
            onPressed: () => context.push('/marketplace/${listing.id}/edit'),
            child: const HugeIcon(
              icon: HugeIcons.strokeRoundedEdit02,
              size: AppIconSize.md,
            ),
          ),
      ],
      body: Builder(
        builder: (context) {
          if (vm.isLoading && listing?.id != widget.listingId) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.gutter),
              child: ListSkeleton(itemCount: 3, hasImage: true),
            );
          }
          if (vm.error != null && listing?.id != widget.listingId) {
            return ErrorState(
              title: t.common.error,
              message: localizeApiException(vm.error, t),
              onRetry: _load,
            );
          }
          if (listing == null) {
            return EmptyState(
              icon: LucideIcons.store,
              title: t.marketplace.noListings,
              subtitle: t.errors.notFound,
            );
          }

          return AppRefresh(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              children: [
                _HeroCard(listing: listing),
                const VGap(AppSpacing.md),
                _PriceLocationCard(listing: listing),
                const VGap(AppSpacing.md),
                _DescriptionCard(listing: listing),
                const VGap(AppSpacing.md),
                _VehicleDetailsCard(listing: listing),
                const VGap(AppSpacing.md),
                _ServiceHistoryCard(listing: listing),
                const VGap(AppSpacing.md),
                _MapCard(listing: listing),
                const VGap(AppSpacing.md),
                if (isOwner) _OwnerOffersCard(listing: listing),
                if (!isOwner) _BuyerActionsCard(listing: listing),
                if (isOwner) ...[
                  const VGap(AppSpacing.md),
                  _OwnerManageCard(listing: listing),
                ],
                const VGap(AppSpacing.giant),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tt = theme.textTheme;
    final photoUrl = resolveMediaUrl(listing.car.image);
    final statusColor = switch (listing.status) {
      'sold' => scheme.primary,
      'closed' => scheme.mutedForeground,
      _ => statusColorsFor(theme.brightness)['active'] ?? scheme.primary,
    };
    final statusLabel = switch (listing.status) {
      'sold' => t.marketplace.sold,
      'closed' => t.marketplace.closed,
      _ => t.marketplace.active,
    };

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: photoUrl != null
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _fallback(scheme),
                    )
                  : _fallback(scheme),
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
                        '${listing.car.make} ${listing.car.model}',
                        style: tt.h3.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    AppBadge(label: statusLabel, color: statusColor),
                  ],
                ),
                const VGap(AppSpacing.xs),
                Text(
                  '${listing.car.year} • ${getFuelTypeLabel(listing.car.fuelType)} • ${getTransmissionLabel(listing.car.transmission)}',
                  style: tt.small.copyWith(color: scheme.mutedForeground),
                ),
                const VGap(AppSpacing.sm),
                TunisianPlate(plate: listing.car.licensePlate),
                const VGap(AppSpacing.sm),
                Text(
                  t.marketplace.listedBy,
                  style: tt.small.copyWith(color: scheme.mutedForeground),
                ),
                Text(
                  listing.owner.fullName,
                  style: tt.p.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback(ShadColorScheme scheme) {
    return ColoredBox(
      color: scheme.muted,
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedCar01,
          size: 56,
          color: scheme.mutedForeground,
        ),
      ),
    );
  }
}

class _PriceLocationCard extends StatelessWidget {
  const _PriceLocationCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.marketplace.priceLabel, style: tt.small.copyWith(color: scheme.mutedForeground)),
          const VGap(2),
          Text(
            formatCurrency(listing.price, currencyCode: listing.currency),
            style: tt.h2.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
          ),
          const VGap(AppSpacing.md),
          Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedLocation01, size: AppIconSize.sm, color: scheme.mutedForeground),
              const HGap(AppSpacing.xs),
              Expanded(
                child: Text(
                  [
                    listing.location.city,
                    listing.location.governorate,
                    if (listing.location.address?.isNotEmpty == true) listing.location.address!,
                  ].join(', '),
                  style: tt.small,
                ),
              ),
            ],
          ),
          const VGap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (listing.acceptOffers)
                AppBadge(label: t.marketplace.negotiable, color: scheme.primary, compact: true),
              if (listing.openForDiscussion)
                AppBadge(label: t.marketplace.discussionOpen, color: scheme.mutedForeground, compact: true, outline: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    if (listing.description.trim().isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: t.marketplace.description),
          const VGap(AppSpacing.sm),
          Text(listing.description, style: tt.p.copyWith(color: scheme.foreground)),
        ],
      ),
    );
  }
}

class _VehicleDetailsCard extends StatelessWidget {
  const _VehicleDetailsCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final car = listing.car;
    final hasDetails = car.hasFullDetails;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: t.marketplace.vehicleDetails),
          const VGap(AppSpacing.sm),
          if (!hasDetails)
            Text(
              t.marketplace.sellerDetailsHidden,
              style: tt.small.copyWith(color: scheme.mutedForeground),
            )
          else ...[
            _Row(label: t.garage.make, value: car.make),
            _Row(label: t.garage.model, value: car.model),
            _Row(label: t.common.year, value: '${car.year}'),
            _Row(label: t.catalog.engine, value: car.engine ?? '—'),
            _Row(label: t.common.mileage, value: car.mileage != null ? formatMileage(car.mileage!) : '—'),
            _Row(label: t.common.colorName, value: car.colorName ?? '—'),
            _Row(label: t.garage.vin, value: (car.vin?.isNotEmpty == true) ? car.vin! : '—'),
            _Row(label: t.common.transmission, value: getTransmissionLabel(car.transmission)),
            _Row(label: t.garage.fuelType, value: getFuelTypeLabel(car.fuelType)),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: tt.small.copyWith(color: scheme.mutedForeground))),
          const HGap(AppSpacing.sm),
          Flexible(
            child: Text(value, style: tt.small.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _ServiceHistoryCard extends StatelessWidget {
  const _ServiceHistoryCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final history = listing.maintenance;
    final ownerView = history != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: t.marketplace.serviceHistory),
          const VGap(AppSpacing.sm),
          if (!ownerView)
            Text(
              listing.showServiceHistory ? t.marketplace.noServiceHistory : t.marketplace.hiddenHistory,
              style: tt.small.copyWith(color: scheme.mutedForeground),
            )
          else if (history.isEmpty)
            Text(t.marketplace.noServiceHistory, style: tt.small.copyWith(color: scheme.mutedForeground))
          else
            for (final m in history.take(8)) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.title, style: tt.small.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          [m.type, if (m.date.isNotEmpty) m.date].join(' • '),
                          style: tt.small.copyWith(color: scheme.mutedForeground),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatCurrency(m.cost),
                    style: tt.small.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const VGap(AppSpacing.xs),
            ],
        ],
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
            child: SectionHeader(title: t.marketplace.mapLocation),
          ),
          MarketplaceMap(
            point: LatLng(listing.location.latitude, listing.location.longitude),
            height: 220,
            zoom: 13,
          ),
        ],
      ),
    );
  }
}

class _OwnerOffersCard extends StatelessWidget {
  const _OwnerOffersCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MarketplaceViewModel>();
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;
    final offers = vm.offers;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: t.marketplace.offers),
          const VGap(AppSpacing.sm),
          if (vm.isLoading && offers.isEmpty)
            const Center(child: AppLoader())
          else if (offers.isEmpty)
            Text(t.marketplace.noOffers, style: tt.small.copyWith(color: scheme.mutedForeground))
          else
            for (final offer in offers) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.border),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            offer.buyer?.fullName ?? t.marketplace.buyer,
                            style: tt.small.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          formatCurrency(offer.price),
                          style: tt.p.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
                        ),
                      ],
                    ),
                    if (offer.message.isNotEmpty) ...[
                      const VGap(4),
                      Text(offer.message, style: tt.small.copyWith(color: scheme.mutedForeground)),
                    ],
                    const VGap(AppSpacing.xs),
                    Row(
                      children: [
                        _OfferStatusBadge(status: offer.status),
                        const Spacer(),
                        if (offer.status == 'pending') ...[
                          AppButton(
                            isOutlined: true,
                            label: t.marketplace.reject,
                            onPressed: () => _decide(context, offer.id, 'rejected'),
                          ),
                          const HGap(AppSpacing.xs),
                          AppButton(
                            label: t.marketplace.accept,
                            onPressed: () => _decide(context, offer.id, 'accepted'),
                          ),
                        ],
                        if (offer.status == 'accepted' && listing.openForDiscussion)
                          AppButton(
                            label: t.marketplace.openDiscussion,
                            onPressed: () => _openChat(context, buyerId: offer.buyerId),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const VGap(AppSpacing.sm),
            ],
        ],
      ),
    );
  }

  Future<void> _decide(BuildContext context, String offerId, String status) async {
    final vm = context.read<MarketplaceViewModel>();
    await vm.decideOffer(offerId, status, listingId: listing.id);
  }

  Future<void> _openChat(BuildContext context, {String? buyerId}) async {
    final vm = context.read<MarketplaceViewModel>();
    final conv = await vm.openConversation(listing.id, buyerId: buyerId);
    if (conv != null && context.mounted) {
      context.push('/marketplace/conversations/${conv.id}');
    }
  }
}

class _OfferStatusBadge extends StatelessWidget {
  const _OfferStatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = ShadTheme.of(context);
    final statusColors = statusColorsFor(theme.brightness);
    final (label, color) = switch (status) {
      'accepted' => (t.marketplace.accepted, statusColors['accepted'] ?? theme.colorScheme.primary),
      'rejected' => (t.marketplace.rejected, theme.colorScheme.destructive),
      _ => (t.marketplace.pending, statusColors['pending'] ?? theme.colorScheme.primary),
    };
    return AppBadge(label: label, color: color, compact: true);
  }
}

class _BuyerActionsCard extends StatelessWidget {
  const _BuyerActionsCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MarketplaceViewModel>();
    final myOffer = listing.myOffer;
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (myOffer != null) ...[
            Text(t.marketplace.yourOffer, style: tt.small.copyWith(fontWeight: FontWeight.w700)),
            const VGap(AppSpacing.xs),
            Row(
              children: [
                Text(formatCurrency(myOffer.price), style: tt.p.copyWith(fontWeight: FontWeight.w800)),
                const HGap(AppSpacing.sm),
                _OfferStatusBadge(status: myOffer.status),
              ],
            ),
            const VGap(AppSpacing.md),
          ],
          if (myOffer?.status == 'accepted') ...[
            Text(
              t.marketplace.yourOfferAccepted,
              style: tt.small.copyWith(color: scheme.mutedForeground),
            ),
            const VGap(AppSpacing.sm),
          ],
          if (listing.acceptOffers &&
              listing.isActive &&
              listing.acceptedOfferId == null &&
              (myOffer == null || myOffer.status == 'pending'))
            AppButton(
              label: myOffer == null ? t.marketplace.makeOffer : t.marketplace.yourOffer,
              onPressed: () => _showOfferSheet(context),
              width: double.infinity,
            )
          else if (!listing.acceptOffers || listing.acceptedOfferId != null)
            Text(
              t.marketplace.offersDisabled,
              style: tt.small.copyWith(color: scheme.mutedForeground),
            ),
          const VGap(AppSpacing.sm),
          if (listing.openForDiscussion && listing.isActive)
            AppButton(
              isOutlined: true,
              label: t.marketplace.startDiscussion,
              onPressed: () async {
                final conv = await vm.openConversation(listing.id);
                if (conv != null && context.mounted) {
                  context.push('/marketplace/conversations/${conv.id}');
                } else if (context.mounted && vm.error != null) {
                  AppSnackBar.show(context, localizeApiException(vm.error, t), error: true);
                }
              },
              width: double.infinity,
            )
          else if (!listing.openForDiscussion)
            Text(
              t.marketplace.discussionClosed,
              style: tt.small.copyWith(color: scheme.mutedForeground),
              textAlign: TextAlign.center,
            ),
          if (listing.conversationId != null) ...[
            const VGap(AppSpacing.sm),
            AppButton(
              isText: true,
              label: t.marketplace.viewChat,
              onPressed: () => context.push('/marketplace/conversations/${listing.conversationId}'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showOfferSheet(BuildContext context) async {
    final t = Translations.of(context);
    final priceController = TextEditingController(
      text: listing.myOffer?.price.toStringAsFixed(0) ?? '',
    );
    final messageController = TextEditingController(text: listing.myOffer?.message ?? '');
    final formKey = GlobalKey<ShadFormState>();

    await AppBottomSheet.show<void>(
      context: context,
      title: Text(t.marketplace.makeOffer),
      child: ShadForm(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: priceController,
              label: t.marketplace.offerAmount,
              hint: listing.price.toStringAsFixed(0),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => Validators.positiveNumber(v, fieldName: t.marketplace.priceLabel),
            ),
            const VGap(AppSpacing.md),
            AppTextField(
              controller: messageController,
              label: t.marketplace.offerMessage,
              hint: t.marketplace.offerMessageHint,
              maxLines: 3,
            ),
            const VGap(AppSpacing.lg),
            AppButton(
              label: t.marketplace.submitOffer,
              width: double.infinity,
              onPressed: () async {
                final ok = formKey.currentState?.saveAndValidate() ?? false;
                if (!ok) return;
                final price = double.tryParse(priceController.text.trim());
                if (price == null) return;
                final vm = context.read<MarketplaceViewModel>();
                final offer = await vm.createOffer(
                  listing.id,
                  price: price,
                  message: messageController.text.trim(),
                );
                if (context.mounted) {
                  Navigator.of(context).pop();
                  if (offer != null) {
                    AppSnackBar.show(context, t.common.success);
                  } else {
                    AppSnackBar.show(context, localizeApiException(vm.error, t), error: true);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerManageCard extends StatelessWidget {
  const _OwnerManageCard({required this.listing});
  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.read<MarketplaceViewModel>();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: t.common.details),
          const VGap(AppSpacing.sm),
          if (listing.status == 'active')
            AppButton(
              isOutlined: true,
              label: t.marketplace.markSold,
              onPressed: () async {
                final confirmed = await _confirm(context, t.marketplace.confirmMarkSold);
                if (!confirmed || !context.mounted) return;
                final ok = await vm.updateListing(listing.id, {'status': 'sold'});
                if (context.mounted) {
                  AppSnackBar.show(
                    context,
                    ok ? t.common.success : localizeApiException(vm.error, t),
                    error: !ok,
                  );
                }
              },
            ),
          const VGap(AppSpacing.sm),
          if (listing.status == 'active')
            AppButton(
              isOutlined: true,
              label: t.marketplace.closeListing,
              onPressed: () async {
                final ok = await vm.updateListing(listing.id, {'status': 'closed'});
                if (context.mounted) {
                  AppSnackBar.show(
                    context,
                    ok ? t.common.success : localizeApiException(vm.error, t),
                    error: !ok,
                  );
                }
              },
            ),
          const VGap(AppSpacing.sm),
          AppButton(
            isDestructive: true,
            label: t.marketplace.deleteListing,
            onPressed: () async {
              final confirmed = await _confirm(context, t.marketplace.confirmDelete);
              if (!confirmed || !context.mounted) return;
              final ok = await vm.deleteListing(listing.id);
              if (context.mounted) {
                if (ok) {
                  AppSnackBar.show(context, t.common.success);
                  context.go('/marketplace');
                } else {
                  AppSnackBar.show(context, localizeApiException(vm.error, t), error: true);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(BuildContext context, String message) async {
    final t = Translations.of(context);
    final result = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog(
        title: Text(t.common.confirm),
        description: Text(message),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.common.cancel),
          ),
          ShadButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.common.confirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
