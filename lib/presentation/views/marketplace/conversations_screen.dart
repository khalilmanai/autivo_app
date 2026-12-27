import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/marketplace_viewmodel.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MarketplaceViewModel>().loadConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MarketplaceViewModel>();
    final tt = ShadTheme.of(context).textTheme;
    final scheme = ShadTheme.of(context).colorScheme;

    return AppScaffold(
      title: t.marketplace.messages,
      maxContentWidth: 900,
      body: AppRefresh(
        onRefresh: vm.loadConversations,
        child: Builder(
          builder: (context) {
            if (vm.isLoading && vm.conversations.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.gutter),
                child: ListSkeleton(itemCount: 4),
              );
            }
            if (vm.error != null && vm.conversations.isEmpty) {
              return ErrorState(
                title: t.common.error,
                message: localizeApiException(vm.error, t),
                onRetry: vm.loadConversations,
              );
            }
            if (vm.conversations.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 420,
                    child: EmptyState(
                      icon: LucideIcons.messagesSquare,
                      title: t.marketplace.noConversations,
                      subtitle: t.marketplace.noConversationsSubtitle,
                    ),
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.gutter),
              itemCount: vm.conversations.length,
              separatorBuilder: (_, _) => const VGap(AppSpacing.sm),
              itemBuilder: (context, i) {
                final c = vm.conversations[i];
                final last = c.lastMessage?.text ?? '';
                final name = c.otherParticipant.fullName.trim();
                final initial = name.isEmpty
                    ? '?'
                    : String.fromCharCode(name.runes.first).toUpperCase();
                return AppCard(
                  onTap: () => context.push('/marketplace/conversations/${c.id}'),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  border: c.unreadCount > 0
                      ? Border.all(
                          color: scheme.primary.withValues(alpha: .35),
                        )
                      : null,
                  showShadow: c.unreadCount > 0,
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: .12),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: .2),
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: tt.large.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const HGap(AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.otherParticipant.fullName,
                                    style: tt.small.copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const HGap(AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    formatDateTime(c.updatedAt),
                                    style: tt.small.copyWith(
                                      color: scheme.mutedForeground,
                                      fontSize: AppTextScale.caption,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                            const VGap(2),
                            Text(
                              '${c.listing.car.make} ${c.listing.car.model} • ${formatCurrency(c.listing.price, currencyCode: c.listing.currency)}',
                              style: tt.small.copyWith(color: scheme.primary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (last.isNotEmpty) ...[
                              const VGap(2),
                              Text(
                                last,
                                style: tt.small.copyWith(color: scheme.mutedForeground),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (c.unreadCount > 0) ...[
                        const HGap(AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '${c.unreadCount}',
                            style: tt.small.copyWith(
                              color: scheme.primaryForeground,
                              fontSize: AppTextScale.caption,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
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
