import '../../../core/constants/endpoints/marketplace_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../models/marketplace.dart';

class MarketplaceApi extends BaseApi {
  MarketplaceApi(super.dio);

  Future<Result<List<MarketplaceListing>>> listListings({
    String? q,
    String? governorate,
    bool? mine,
  }) =>
      apiGet<List<MarketplaceListing>>(
        MarketplaceEndpoints.root,
        queryParameters: {
          if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
          if (governorate != null && governorate.isNotEmpty)
            'governorate': governorate,
          if (mine == true) 'mine': 'true',
        },
        fromJson: (json) => (json as List)
            .map((e) =>
                MarketplaceListing.fromJson(e as Map<String, dynamic>))
            .toList(),
        dataKey: 'listings',
      );

  Future<Result<MarketplaceListing>> getListing(String id) =>
      apiGet<MarketplaceListing>(
        MarketplaceEndpoints.byId(id),
        fromJson: (json) =>
            MarketplaceListing.fromJson(json as Map<String, dynamic>),
        dataKey: 'listing',
      );

  Future<Result<MarketplaceListing>> createListing(CreateListingRequest request) =>
      apiPost<MarketplaceListing>(
        MarketplaceEndpoints.root,
        data: request.toJson(),
        fromJson: (json) =>
            MarketplaceListing.fromJson(json as Map<String, dynamic>),
        dataKey: 'listing',
      );

  Future<Result<MarketplaceListing>> updateListing(
    String id,
    Map<String, dynamic> patch,
  ) =>
      apiPatch<MarketplaceListing>(
        MarketplaceEndpoints.byId(id),
        data: patch,
        fromJson: (json) =>
            MarketplaceListing.fromJson(json as Map<String, dynamic>),
        dataKey: 'listing',
      );

  Future<Result<void>> deleteListing(String id) =>
      apiDelete(MarketplaceEndpoints.byId(id));

  Future<Result<MarketplaceOffer>> createOffer(
    String listingId, {
    required num price,
    String message = '',
  }) =>
      apiPost<MarketplaceOffer>(
        MarketplaceEndpoints.offers(listingId),
        data: {'price': price, 'message': message},
        fromJson: (json) =>
            MarketplaceOffer.fromJson(json as Map<String, dynamic>),
        dataKey: 'offer',
      );

  Future<Result<List<MarketplaceOffer>>> listOffers(String listingId) =>
      apiGet<List<MarketplaceOffer>>(
        MarketplaceEndpoints.offers(listingId),
        fromJson: (json) => (json as List)
            .map((e) => MarketplaceOffer.fromJson(e as Map<String, dynamic>))
            .toList(),
        dataKey: 'offers',
      );

  Future<Result<Map<String, dynamic>>> decideOffer(
    String offerId,
    String status,
  ) =>
      apiPatch<Map<String, dynamic>>(
        MarketplaceEndpoints.offerDecision(offerId),
        data: {'status': status},
        fromJson: (json) => json as Map<String, dynamic>,
      );

  Future<Result<MarketplaceConversation>> openConversation(
    String listingId, {
    String? buyerId,
  }) =>
      apiPost<MarketplaceConversation>(
        MarketplaceEndpoints.openConversation(listingId),
        data: buyerId != null ? {'buyerId': buyerId} : const <String, dynamic>{},
        fromJson: (json) =>
            MarketplaceConversation.fromJson(json as Map<String, dynamic>),
        dataKey: 'conversation',
      );

  Future<Result<List<MarketplaceConversation>>> listConversations() =>
      apiGet<List<MarketplaceConversation>>(
        MarketplaceEndpoints.conversations,
        fromJson: (json) => (json as List)
            .map((e) =>
                MarketplaceConversation.fromJson(e as Map<String, dynamic>))
            .toList(),
        dataKey: 'conversations',
      );

  Future<Result<MarketplaceConversation>> getConversation(String id) =>
      apiGet<MarketplaceConversation>(
        MarketplaceEndpoints.conversationById(id),
        fromJson: (json) =>
            MarketplaceConversation.fromJson(json as Map<String, dynamic>),
        dataKey: 'conversation',
      );

  Future<Result<MarketplaceMessage>> sendMessage(
    String conversationId,
    String text,
  ) =>
      apiPost<MarketplaceMessage>(
        MarketplaceEndpoints.messages(conversationId),
        data: {'text': text},
        fromJson: (json) =>
            MarketplaceMessage.fromJson(json as Map<String, dynamic>),
        dataKey: 'message',
      );
}
