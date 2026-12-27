import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../data/datasources/remote/marketplace_api.dart';
import '../../data/models/marketplace.dart';

/// Coordinates marketplace listings, price offers, and live chat.
///
/// Real-time updates arrive over `/ws/marketplace`; REST polling is used as a
/// fallback whenever the socket cannot be established, so chat always works.
class MarketplaceViewModel extends ChangeNotifier {
  MarketplaceViewModel(this._api, this._storage);

  final MarketplaceApi _api;
  final SecureStorageService _storage;

  WebSocketChannel? _wsChannel;
  StreamSubscription<dynamic>? _wsSubscription;
  Timer? _pollTimer;
  Timer? _reconnectTimer;
  String? _activeConversationId;
  bool _wsConnected = false;

  List<MarketplaceListing> _listings = [];
  List<MarketplaceListing> _myListings = [];
  MarketplaceListing? _selectedListing;
  List<MarketplaceOffer> _offers = [];
  List<MarketplaceConversation> _conversations = [];
  MarketplaceConversation? _activeConversation;
  ApiException? _error;
  bool _isLoading = false;
  bool _isSending = false;

  List<MarketplaceListing> get listings => List.unmodifiable(_listings);
  List<MarketplaceListing> get myListings => List.unmodifiable(_myListings);
  MarketplaceListing? get selectedListing => _selectedListing;
  List<MarketplaceOffer> get offers => List.unmodifiable(_offers);
  List<MarketplaceConversation> get conversations =>
      List.unmodifiable(_conversations);
  MarketplaceConversation? get activeConversation => _activeConversation;
  ApiException? get error => _error;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  bool get isLive => _wsConnected;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(ApiException? v) {
    _error = v;
    notifyListeners();
  }

  void clearError() => _setError(null);

  Future<void> loadListings({String? q, String? governorate}) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.listListings(q: q, governorate: governorate);
    _setLoading(false);
    if (result.isSuccess) {
      _listings = result.data!;
      notifyListeners();
    } else {
      _setError(result.error!);
    }
  }

  Future<void> loadMyListings() async {
    final result = await _api.listListings(mine: true);
    if (result.isSuccess) {
      _myListings = result.data!;
      notifyListeners();
    } else {
      _setError(result.error!);
    }
  }

  Future<bool> loadListing(String id) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.getListing(id);
    _setLoading(false);
    if (result.isSuccess) {
      _selectedListing = result.data;
      _upsertListing(result.data!);
      notifyListeners();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<MarketplaceListing?> createListing(CreateListingRequest request) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.createListing(request);
    _setLoading(false);
    if (result.isSuccess) {
      final created = result.data!;
      _selectedListing = created;
      _upsertListing(created);
      _upsertMyListing(created);
      notifyListeners();
      return created;
    }
    _setError(result.error!);
    return null;
  }

  Future<bool> updateListing(String id, Map<String, dynamic> patch) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.updateListing(id, patch);
    _setLoading(false);
    if (result.isSuccess) {
      final updated = result.data!;
      _selectedListing = updated;
      _upsertListing(updated);
      _upsertMyListing(updated);
      notifyListeners();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<bool> deleteListing(String id) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.deleteListing(id);
    _setLoading(false);
    if (result.isSuccess) {
      _listings.removeWhere((l) => l.id == id);
      _myListings.removeWhere((l) => l.id == id);
      if (_selectedListing?.id == id) _selectedListing = null;
      notifyListeners();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<MarketplaceOffer?> createOffer(
    String listingId, {
    required num price,
    String message = '',
  }) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.createOffer(
      listingId,
      price: price,
      message: message,
    );
    _setLoading(false);
    if (result.isSuccess) {
      final offer = result.data!;
      _offers = [offer, ..._offers.where((o) => o.id != offer.id)];
      await loadListing(listingId);
      return offer;
    }
    _setError(result.error!);
    return null;
  }

  Future<bool> loadOffers(String listingId) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.listOffers(listingId);
    _setLoading(false);
    if (result.isSuccess) {
      _offers = result.data!;
      notifyListeners();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<bool> decideOffer(
    String offerId,
    String status, {
    String? listingId,
  }) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.decideOffer(offerId, status);
    _setLoading(false);
    if (result.isSuccess) {
      if (listingId != null) {
        await Future.wait([loadListing(listingId), loadOffers(listingId)]);
      } else {
        final listing = result.data?['listing'];
        if (listing is Map<String, dynamic>) {
          final view = MarketplaceListing.fromJson(listing);
          _selectedListing = view;
          _upsertListing(view);
          _upsertMyListing(view);
          await loadOffers(view.id);
        }
      }
      await loadMyListings();
      notifyListeners();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<MarketplaceConversation?> openConversation(
    String listingId, {
    String? buyerId,
  }) async {
    _setLoading(true);
    _setError(null);
    final result = await _api.openConversation(listingId, buyerId: buyerId);
    _setLoading(false);
    if (result.isSuccess) {
      final conv = result.data!;
      _activeConversation = conv;
      _upsertConversation(conv);
      await enterConversation(conv.id);
      return conv;
    }
    _setError(result.error!);
    return null;
  }

  Future<void> loadConversations() async {
    final result = await _api.listConversations();
    if (result.isSuccess) {
      _conversations = result.data!;
      notifyListeners();
    } else {
      _setError(result.error!);
    }
  }

  Future<bool> enterConversation(String id) async {
    _activeConversationId = id;
    _setLoading(true);
    _setError(null);
    final result = await _api.getConversation(id);
    _setLoading(false);
    if (result.isSuccess) {
      _activeConversation = result.data;
      _upsertConversation(result.data!);
      notifyListeners();
      await _connectWebSocket();
      _startPolling();
      return true;
    }
    _setError(result.error!);
    return false;
  }

  Future<MarketplaceMessage?> sendMessage(
    String conversationId,
    String text,
  ) async {
    if (text.trim().isEmpty || _isSending) return null;
    _isSending = true;
    _setError(null);
    notifyListeners();
    final result = await _api.sendMessage(conversationId, text.trim());
    _isSending = false;
    if (result.isSuccess) {
      _appendMessage(result.data!);
      notifyListeners();
      return result.data;
    }
    _setError(result.error!);
    notifyListeners();
    return null;
  }

  void leaveConversation() {
    _activeConversationId = null;
    _activeConversation = null;
    _wsSubscription?.cancel();
    _wsSubscription = null;
    _wsChannel?.sink.close();
    _wsChannel = null;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _wsConnected = false;
    notifyListeners();
  }

  Future<void> _connectWebSocket() async {
    _wsSubscription?.cancel();
    _wsChannel?.sink.close();
    _reconnectTimer?.cancel();

    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty || _activeConversationId == null) return;

    final uri = Uri.parse(
      '${ApiConfig.wsBaseUrl}/ws/marketplace?token=${Uri.encodeComponent(token)}',
    );
    try {
      final channel = WebSocketChannel.connect(uri);
      _wsChannel = channel;
      await channel.ready;
      if (_activeConversationId == null) {
        await channel.sink.close();
        return;
      }
      _wsConnected = true;
      notifyListeners();
      channel.sink.add(jsonEncode({
        'type': 'conversation:join',
        'conversationId': _activeConversationId,
      }));
      _wsSubscription = channel.stream.listen(
        _handleWsEvent,
        onError: (_) => _onSocketLost(),
        onDone: _onSocketLost,
      );
    } catch (error) {
      debugPrint('Marketplace WS unavailable, using REST polling: $error');
      _onSocketLost();
    }
  }

  void _onSocketLost() {
    if (_activeConversationId == null) return;
    _wsConnected = false;
    notifyListeners();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 8), () {
      if (_activeConversationId != null) _connectWebSocket();
    });
  }

  void _handleWsEvent(dynamic raw) {
    Object? decoded;
    try {
      decoded = jsonDecode(raw as String);
    } catch (_) {
      return;
    }
    if (decoded is! Map<String, dynamic>) return;
    final type = decoded['type'] as String?;
    switch (type) {
      case 'message:new':
        final data = decoded['message'];
        if (data is Map<String, dynamic>) {
          final message = MarketplaceMessage.fromJson(data);
          if (message.conversationId == _activeConversationId) {
            _appendMessage(message);
            notifyListeners();
          }
        }
      case 'offer:new':
      case 'offer:status':
      case 'listing:updated':
        final listingId = decoded['listingId'] as String?;
        if (listingId != null && _selectedListing?.id == listingId) {
          loadListing(listingId);
        }
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) async {
      final id = _activeConversationId;
      if (id == null) return;
      final result = await _api.getConversation(id);
      if (result.isSuccess && _activeConversationId == id && !_wsConnected) {
        final conv = result.data!;
        _activeConversation = conv;
        _upsertConversation(conv);
        notifyListeners();
      }
    });
  }

  void _appendMessage(MarketplaceMessage message) {
    final current = _activeConversation;
    if (current == null || current.id != message.conversationId) return;
    final messages = [
      ...(current.messages ?? const <MarketplaceMessage>[]),
    ];
    if (messages.any((m) => m.id == message.id)) return;
    messages.add(message);
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _activeConversation = MarketplaceConversation(
      id: current.id,
      listingId: current.listingId,
      ownerId: current.ownerId,
      buyerId: current.buyerId,
      offerId: current.offerId,
      otherParticipant: current.otherParticipant,
      listing: current.listing,
      lastMessage: message,
      unreadCount: 0,
      createdAt: current.createdAt,
      updatedAt: message.createdAt,
      messages: messages,
    );
    _upsertConversation(_activeConversation!);
  }

  void _upsertListing(MarketplaceListing listing) {
    final index = _listings.indexWhere((l) => l.id == listing.id);
    if (index == -1) {
      _listings = [listing, ..._listings];
    } else {
      _listings[index] = listing;
    }
  }

  void _upsertMyListing(MarketplaceListing listing) {
    final index = _myListings.indexWhere((l) => l.id == listing.id);
    if (index == -1) {
      _myListings = [listing, ..._myListings];
    } else {
      _myListings[index] = listing;
    }
  }

  void _upsertConversation(MarketplaceConversation conv) {
    final index = _conversations.indexWhere((c) => c.id == conv.id);
    if (index == -1) {
      _conversations = [conv, ..._conversations];
    } else {
      _conversations[index] = conv;
    }
  }

  @override
  void dispose() {
    leaveConversation();
    super.dispose();
  }
}
