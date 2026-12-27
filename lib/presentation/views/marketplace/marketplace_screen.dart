import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/constants/marketplace_constants.dart';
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
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../core/widgets/tunisian_plate.dart';
import '../../../data/models/marketplace.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/marketplace_viewmodel.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  int _tab = 0;
  final _searchController = TextEditingController();
  String _query = '';
  String? _governorate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<MarketplaceViewModel>();
      vm.loadListings();
      vm.loadMyListings();
      vm.loadConversations();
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
    final vm = context.watch<MarketplaceViewModel>();

    return AppScaffold(
      title: t.marketplace.marketplace,
      maxContentWidth: 1200,
      actions: [
        AppButton(
          isText: true,
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: () => context.push('/marketplace/conversations'),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedMessage01,
            size: AppIconSize.md,
          ),
        ),
        AppButton(
          isText: true,
          width: AppIconSize.hero,
          height: AppIconSize.hero,
          onPressed: () => context.push('/marketplace/create'),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedAdd01,
            size: AppIconSize.md,
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              0,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final search = AppSearchField(
                  controller: _searchController,
                  hint: t.marketplace.searchHint,
                  onChanged: (v) => setState(() => _query = v),
                  onSubmitted: (_) => _refresh(vm),
                );
                final governorate = _governorateSelect(t, vm);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (constraints.maxWidth >= AppBreakpoint.compact)
                      Row(
                        children: [
                          Expanded(child: search),
                          const HGap(AppSpacing.md),
                          SizedBox(width: 260, child: governorate),
                        ],
                      )
                    else ...[
                      search,
                      const VGap(AppSpacing.sm),
                      governorate,
                    ],
                    const VGap(AppSpacing.sm),
                    ShadTabs<int>(
                      value: _tab,
                      onChanged: (v) => setState(() => _tab = v),
                      tabs: [
                        ShadTab(
                          value: 0,
                          content: const SizedBox.shrink(),
                          child: Text(t.marketplace.browse),
                        ),
                        ShadTab(
                          value: 1,
                          content: const SizedBox.shrink(),
                          child: Text(t.marketplace.myListings),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const VGap(AppSpacing.sm),
          Expanded(
            child: AppRefresh(
              onRefresh: () => _refresh(vm),
              child: _tab == 0
                  ? _BrowseTab(
                      vm: vm,
                      query: _query,
                      governorate: _governorate,
                    )
                  : _MyListingsTab(vm: vm),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh(MarketplaceViewModel vm) async {
    await Future.wait([
      vm.loadListings(q: _query, governorate: _governorate),
      vm.loadMyListings(),
      vm.loadConversations(),
    ]);
  }

  Widget _governorateSelect(
    Translations t,
    MarketplaceViewModel vm,
  ) {
    return LabeledSelect<String?>(
      value: _governorate,
      placeholder: t.marketplace.allGovernorates,
      items: [
        (null, t.marketplace.allGovernorates),
        for (final g in tunisianGovernorates) (g.name, g.name),
      ],
      onChanged: (v) {
        setState(() => _governorate = v);
        _refresh(vm);
      },
    );
  }
}

class _BrowseTab extends StatelessWidget {
  const _BrowseTab({
    required this.vm,
    required this.query,
    required this.governorate,
  });

  final MarketplaceViewModel vm;
  final String query;
  final String? governorate;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    if (vm.isLoading && vm.listings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: ListSkeleton(itemCount: 3, hasImage: true),
      );
    }
    if (vm.error != null && vm.listings.isEmpty) {
      return ErrorState(
        title: t.common.error,
        message: localizeApiException(vm.error, t),
        onRetry: () => vm.loadListings(q: query, governorate: governorate),
      );
    }

    final q = query.trim().toLowerCase();
    final items = vm.listings.where((l) {
      if (q.isEmpty) return true;
      final hay = [
        l.car.make,
        l.car.model,
        l.description,
        l.location.city,
        l.location.governorate,
        l.car.licensePlate,
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: EmptyState(
              icon: LucideIcons.store,
              title: t.marketplace.noListings,
              subtitle: t.marketplace.noListingsSubtitle,
              action: AppPrimaryButton(
                width: 240,
                label: t.marketplace.listYourCar,
                onPressed: () => context.push('/marketplace/create'),
              ),
            ),
          ),
        ],
      );
    }

    return _ListingCollection(listings: items);
  }
}

class _MyListingsTab extends StatelessWidget {
  const _MyListingsTab({required this.vm});
  final MarketplaceViewModel vm;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    if (vm.myListings.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: EmptyState(
              icon: LucideIcons.carFront,
              title: t.marketplace.noMyListings,
              subtitle: t.marketplace.noListingsSubtitle,
              action: AppPrimaryButton(
                width: 240,
                label: t.marketplace.listYourCar,
                onPressed: () => context.push('/marketplace/create'),
              ),
            ),
          ),
        ],
      );
    }
    return _ListingCollection(listings: vm.myListings, showStatus: true);
  }
}

class _ListingCollection extends StatelessWidget {
  const _ListingCollection({required this.listings, this.showStatus = false});

  final List<MarketplaceListing> listings;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = AppBreakpoint.gutterFor(constraints.maxWidth);
        final padding = EdgeInsets.fromLTRB(
          gutter,
          0,
          gutter,
          AppSpacing.giant,
        );
        if (constraints.maxWidth < AppBreakpoint.compact) {
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: listings.length,
            separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
            itemBuilder: (context, i) => _ListingCard(
              listing: listings[i],
              showStatus: showStatus,
            ),
          );
        }
        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 400,
            mainAxisExtent: 460,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
          ),
          itemCount: listings.length,
          itemBuilder: (context, i) => _ListingCard(
            listing: listings[i],
            showStatus: showStatus,
          ),
        );
      },
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing, this.showStatus = false});
  final MarketplaceListing listing;
  final bool showStatus;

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
      onTap: () => context.push('/marketplace/${listing.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.md),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: photoUrl == null
                  ? _photoFallback(scheme)
                  : Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _photoFallback(scheme),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${listing.car.make} ${listing.car.model} ${listing.car.year}',
                        style: tt.large.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const HGap(AppSpacing.sm),
                    Text(
                      formatCurrency(listing.price, currencyCode: listing.currency),
                      style: tt.large.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const VGap(AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        listing.location.display,
                        style: tt.small.copyWith(color: scheme.mutedForeground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (showStatus)
                      AppBadge(label: statusLabel, color: statusColor),
                  ],
                ),
                const VGap(AppSpacing.sm),
                TunisianPlate(
                  plate: listing.car.licensePlate,
                  size: TunisianPlateSize.compact,
                ),
                if (listing.description.isNotEmpty) ...[
                  const VGap(AppSpacing.sm),
                  Text(
                    listing.description,
                    style: tt.small.copyWith(color: scheme.mutedForeground),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const VGap(AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (listing.acceptOffers)
                      AppBadge(
                        label: t.marketplace.negotiable,
                        color: scheme.primary,
                        compact: true,
                      ),
                    if (listing.openForDiscussion)
                      AppBadge(
                        label: t.marketplace.discussionOpen,
                        color: scheme.mutedForeground,
                        compact: true,
                        outline: true,
                      ),
                    if (listing.offersCount > 0)
                      Text(
                        '${listing.offersCount} ${t.marketplace.offers.toLowerCase()}',
                        style: tt.small.copyWith(color: scheme.mutedForeground),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoFallback(ShadColorScheme scheme) {
    return ColoredBox(
      color: scheme.muted,
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedCar01,
          size: 48,
          color: scheme.mutedForeground,
        ),
      ),
    );
  }
}

