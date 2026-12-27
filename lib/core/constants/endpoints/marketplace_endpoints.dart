class MarketplaceEndpoints {
  static const String root = '/marketplace';
  static const String conversations = '$root/conversations';

  static String byId(String id) => '$root/$id';
  static String offers(String listingId) => '$root/$listingId/offers';
  static String offerDecision(String offerId) => '$root/offers/$offerId';
  static String openConversation(String listingId) =>
      '$root/$listingId/conversations';
  static String conversationById(String id) => '$root/conversations/$id';
  static String messages(String conversationId) =>
      '$root/conversations/$conversationId/messages';
}
