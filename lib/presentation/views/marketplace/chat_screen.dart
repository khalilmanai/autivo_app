import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';
import '../../../core/utils/api_error_localizer.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_spacing.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/loading_states.dart';
import '../../../l10n/translations/strings.g.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/marketplace_viewmodel.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({required this.conversationId, super.key});
  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  int _lastMessageCount = -1;
  String? _lastConversationId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MarketplaceViewModel>().enterConversation(
        widget.conversationId,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    context.read<MarketplaceViewModel>().leaveConversation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final vm = context.watch<MarketplaceViewModel>();
    final myId = context.watch<AuthViewModel>().user?.id;
    final conv = vm.activeConversation;
    final scheme = ShadTheme.of(context).colorScheme;
    final tt = ShadTheme.of(context).textTheme;
    final conversation = conv;
    final messages = conversation?.messages ?? const [];
    if (conversation?.id == widget.conversationId &&
        (_lastConversationId != conversation!.id ||
            _lastMessageCount != messages.length)) {
      _lastConversationId = conversation.id;
      _lastMessageCount = messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      });
    }

    return AppScaffold(
      title: conv?.otherParticipant.fullName ?? t.marketplace.chat,
      maxContentWidth: 960,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: Center(
            child: Text(
              vm.isLive ? t.marketplace.live : t.marketplace.connecting,
              style: tt.small.copyWith(
                color: vm.isLive
                    ? const Color(0xFF16A34A)
                    : scheme.mutedForeground,
                fontSize: AppTextScale.caption,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
      body: Column(
        children: [
          if (conv != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.muted.withValues(alpha: .35),
                border: Border(bottom: BorderSide(color: scheme.border)),
              ),
              child: Text(
                '${conv.listing.car.make} ${conv.listing.car.model} • ${formatCurrency(conv.listing.price, currencyCode: conv.listing.currency)}',
                style: tt.small.copyWith(color: scheme.mutedForeground),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (vm.isLoading && conv?.id != widget.conversationId) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.gutter),
                    child: ListSkeleton(itemCount: 6),
                  );
                }
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        t.marketplace.noMessages,
                        style: tt.p.copyWith(color: scheme.mutedForeground),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppSpacing.gutter),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final m = messages[i];
                    final mine = m.senderId == myId;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width > 756
                              ? 620
                              : MediaQuery.sizeOf(context).width * 0.82,
                        ),
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? scheme.primary : scheme.muted,
                          borderRadius: BorderRadius.circular(AppRadius.lg)
                              .copyWith(
                                bottomRight: mine
                                    ? const Radius.circular(4)
                                    : null,
                                bottomLeft: mine
                                    ? null
                                    : const Radius.circular(4),
                              ),
                        ),
                        child: Column(
                          crossAxisAlignment: mine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.text,
                              style: tt.small.copyWith(
                                color: mine
                                    ? scheme.primaryForeground
                                    : scheme.foreground,
                              ),
                            ),
                            const VGap(2),
                            Text(
                              formatDateTime(m.createdAt),
                              style: tt.small.copyWith(
                                fontSize: 10,
                                color:
                                    (mine
                                            ? scheme.primaryForeground
                                            : scheme.mutedForeground)
                                        .withValues(alpha: .8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: scheme.background,
                  border: Border(top: BorderSide(color: scheme.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _controller,
                        label: t.marketplace.typeMessage,
                        hint: t.marketplace.typeMessage,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const HGap(AppSpacing.sm),
                    AppButton(
                      isLoading: vm.isSending,
                      width: 48,
                      height: 48,
                      onPressed: _send,
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSent,
                        size: AppIconSize.md,
                        color: scheme.primaryForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final vm = context.read<MarketplaceViewModel>();
    final sent = await vm.sendMessage(widget.conversationId, text);
    if (!mounted) return;
    if (sent != null) {
      _controller.clear();
    } else if (vm.error != null) {
      AppSnackBar.show(context, localizeApiException(vm.error, t), error: true);
    }
  }
}
