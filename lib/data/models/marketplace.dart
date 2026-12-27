class MarketplaceLocation {
  const MarketplaceLocation({
    required this.governorate,
    required this.city,
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final String governorate;
  final String city;
  final String? address;
  final double latitude;
  final double longitude;

  factory MarketplaceLocation.fromJson(Map<String, dynamic> json) =>
      MarketplaceLocation(
        governorate: (json['governorate'] as String?) ?? '',
        city: (json['city'] as String?) ?? '',
        address: json['address'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 36.8065,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 10.1815,
      );

  Map<String, dynamic> toJson() => {
        'governorate': governorate,
        'city': city,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      };

  String get display {
    final parts = [city, governorate].where((p) => p.isNotEmpty);
    return parts.join(', ');
  }
}

class MarketplaceOwner {
  const MarketplaceOwner({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  final String id;
  final String firstName;
  final String lastName;

  factory MarketplaceOwner.fromJson(Map<String, dynamic> json) =>
      MarketplaceOwner(
        id: (json['id'] as String?) ?? '',
        firstName: (json['firstName'] as String?) ?? '',
        lastName: (json['lastName'] as String?) ?? '',
      );

  String get fullName => '$firstName $lastName'.trim();
}

/// Car data embedded in a listing. Full details are only present when the
/// seller enabled `showCarDetails` or when the viewer is the owner.
class MarketplaceCar {
  const MarketplaceCar({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.fuelType,
    required this.transmission,
    required this.licensePlate,
    required this.status,
    this.image,
    this.mileage,
    this.engine,
    this.vin,
    this.color,
    this.colorName,
    this.serviceInterval,
  });

  final String id;
  final String make;
  final String model;
  final int year;
  final String fuelType;
  final String transmission;
  final String licensePlate;
  final String status;
  final String? image;
  final int? mileage;
  final String? engine;
  final String? vin;
  final String? color;
  final String? colorName;
  final int? serviceInterval;

  bool get hasFullDetails => mileage != null;

  String get fullName => '$make $model';

  factory MarketplaceCar.fromJson(Map<String, dynamic> json) =>
      MarketplaceCar(
        id: (json['id'] as String?) ?? '',
        make: (json['make'] as String?) ?? '',
        model: (json['model'] as String?) ?? '',
        year: (json['year'] as num?)?.toInt() ?? 0,
        fuelType: (json['fuelType'] as String?) ?? '',
        transmission: (json['transmission'] as String?) ?? '',
        licensePlate: (json['licensePlate'] as String?) ?? '',
        status: (json['status'] as String?) ?? '',
        image: json['image'] as String?,
        mileage: (json['mileage'] as num?)?.toInt(),
        engine: json['engine'] as String?,
        vin: json['vin'] as String?,
        color: json['color'] as String?,
        colorName: json['colorName'] as String?,
        serviceInterval: (json['serviceInterval'] as num?)?.toInt(),
      );
}

class MarketplaceOffer {
  const MarketplaceOffer({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.price,
    required this.message,
    required this.status,
    required this.createdAt,
    this.buyer,
  });

  final String id;
  final String listingId;
  final String buyerId;
  final double price;
  final String message;
  final String status;
  final DateTime createdAt;
  final MarketplaceOwner? buyer;

  factory MarketplaceOffer.fromJson(Map<String, dynamic> json) =>
      MarketplaceOffer(
        id: (json['id'] as String?) ?? '',
        listingId: (json['listingId'] as String?) ?? '',
        buyerId: (json['buyerId'] as String?) ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        message: (json['message'] as String?) ?? '',
        status: (json['status'] as String?) ?? 'pending',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        buyer: json['buyer'] is Map<String, dynamic>
            ? MarketplaceOwner.fromJson(json['buyer'] as Map<String, dynamic>)
            : null,
      );
}

class MarketplaceMaintenance {
  const MarketplaceMaintenance({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    this.cost = 0,
    this.mileage,
    this.garage,
    this.notes,
  });

  final String id;
  final String type;
  final String title;
  final String date;
  final double cost;
  final int? mileage;
  final String? garage;
  final String? notes;

  factory MarketplaceMaintenance.fromJson(Map<String, dynamic> json) =>
      MarketplaceMaintenance(
        id: (json['id'] as String?) ?? '',
        type: (json['type'] as String?) ?? '',
        title: (json['title'] as String?) ?? '',
        date: (json['date'] as String?) ?? '',
        cost: (json['cost'] as num?)?.toDouble() ?? 0,
        mileage: (json['mileage'] as num?)?.toInt(),
        garage: json['garage'] as String?,
        notes: json['notes'] as String?,
      );
}

class MarketplaceListing {
  const MarketplaceListing({
    required this.id,
    required this.carId,
    required this.ownerId,
    required this.price,
    required this.currency,
    required this.description,
    required this.location,
    required this.car,
    required this.owner,
    required this.showCarDetails,
    required this.showServiceHistory,
    required this.acceptOffers,
    required this.openForDiscussion,
    required this.status,
    required this.offersCount,
    required this.createdAt,
    this.acceptedOfferId,
    this.myOffer,
    this.offers,
    this.maintenance,
    this.conversationId,
  });

  final String id;
  final String carId;
  final String ownerId;
  final double price;
  final String currency;
  final String description;
  final MarketplaceLocation location;
  final MarketplaceCar car;
  final MarketplaceOwner owner;
  final bool showCarDetails;
  final bool showServiceHistory;
  final bool acceptOffers;
  final bool openForDiscussion;
  final String status;
  final int offersCount;
  final DateTime createdAt;
  final String? acceptedOfferId;
  final MarketplaceOffer? myOffer;
  final List<MarketplaceOffer>? offers;
  final List<MarketplaceMaintenance>? maintenance;
  final String? conversationId;

  bool get isActive => status == 'active';

  factory MarketplaceListing.fromJson(Map<String, dynamic> json) =>
      MarketplaceListing(
        id: (json['id'] as String?) ?? '',
        carId: (json['carId'] as String?) ?? '',
        ownerId: (json['ownerId'] as String?) ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        currency: (json['currency'] as String?) ?? 'TND',
        description: (json['description'] as String?) ?? '',
        location: MarketplaceLocation.fromJson(
          (json['location'] as Map<String, dynamic>?) ?? const {},
        ),
        car: MarketplaceCar.fromJson(
          (json['car'] as Map<String, dynamic>?) ?? const {},
        ),
        owner: MarketplaceOwner.fromJson(
          (json['owner'] as Map<String, dynamic>?) ?? const {},
        ),
        showCarDetails: (json['showCarDetails'] as bool?) ?? true,
        showServiceHistory: (json['showServiceHistory'] as bool?) ?? false,
        acceptOffers: (json['acceptOffers'] as bool?) ?? true,
        openForDiscussion: (json['openForDiscussion'] as bool?) ?? false,
        status: (json['status'] as String?) ?? 'active',
        offersCount: (json['offersCount'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        acceptedOfferId: json['acceptedOfferId'] as String?,
        myOffer: json['myOffer'] is Map<String, dynamic>
            ? MarketplaceOffer.fromJson(
                json['myOffer'] as Map<String, dynamic>,
              )
            : null,
        offers: (json['offers'] as List?)
            ?.map((e) =>
                MarketplaceOffer.fromJson(e as Map<String, dynamic>))
            .toList(),
        maintenance: (json['maintenance'] as List?)
            ?.map((e) => MarketplaceMaintenance.fromJson(
                e as Map<String, dynamic>))
            .toList(),
        conversationId: json['conversationId'] as String?,
      );
}

class MarketplaceMessage {
  const MarketplaceMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;

  factory MarketplaceMessage.fromJson(Map<String, dynamic> json) =>
      MarketplaceMessage(
        id: (json['id'] as String?) ?? '',
        conversationId: (json['conversationId'] as String?) ?? '',
        senderId: (json['senderId'] as String?) ?? '',
        text: (json['text'] as String?) ?? '',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class MarketplaceConversation {
  const MarketplaceConversation({
    required this.id,
    required this.listingId,
    required this.ownerId,
    required this.buyerId,
    required this.otherParticipant,
    required this.listing,
    required this.createdAt,
    required this.updatedAt,
    this.offerId,
    this.lastMessage,
    this.unreadCount = 0,
    this.messages,
  });

  final String id;
  final String listingId;
  final String ownerId;
  final String buyerId;
  final MarketplaceOwner otherParticipant;
  final ConversationListing listing;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? offerId;
  final MarketplaceMessage? lastMessage;
  final int unreadCount;
  final List<MarketplaceMessage>? messages;

  factory MarketplaceConversation.fromJson(Map<String, dynamic> json) =>
      MarketplaceConversation(
        id: (json['id'] as String?) ?? '',
        listingId: (json['listingId'] as String?) ?? '',
        ownerId: (json['ownerId'] as String?) ?? '',
        buyerId: (json['buyerId'] as String?) ?? '',
        otherParticipant: MarketplaceOwner.fromJson(
          (json['otherParticipant'] as Map<String, dynamic>?) ?? const {},
        ),
        listing: ConversationListing.fromJson(
          (json['listing'] as Map<String, dynamic>?) ?? const {},
        ),
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
            DateTime.now(),
        offerId: json['offerId'] as String?,
        lastMessage: json['lastMessage'] is Map<String, dynamic>
            ? MarketplaceMessage.fromJson(
                json['lastMessage'] as Map<String, dynamic>,
              )
            : null,
        unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
        messages: (json['messages'] as List?)
            ?.map((e) =>
                MarketplaceMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ConversationListing {
  const ConversationListing({
    required this.id,
    required this.price,
    required this.currency,
    required this.status,
    required this.location,
    required this.car,
  });

  final String id;
  final double price;
  final String currency;
  final String status;
  final MarketplaceLocation location;
  final MarketplaceCar car;

  factory ConversationListing.fromJson(Map<String, dynamic> json) =>
      ConversationListing(
        id: (json['id'] as String?) ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        currency: (json['currency'] as String?) ?? 'TND',
        status: (json['status'] as String?) ?? 'active',
        location: MarketplaceLocation.fromJson(
          (json['location'] as Map<String, dynamic>?) ?? const {},
        ),
        car: MarketplaceCar.fromJson(
          (json['car'] as Map<String, dynamic>?) ?? const {},
        ),
      );
}

class CreateListingRequest {
  const CreateListingRequest({
    required this.carId,
    required this.price,
    required this.location,
    this.description = '',
    this.showCarDetails = true,
    this.showServiceHistory = false,
    this.acceptOffers = true,
    this.openForDiscussion = false,
  });

  final String carId;
  final num price;
  final MarketplaceLocation location;
  final String description;
  final bool showCarDetails;
  final bool showServiceHistory;
  final bool acceptOffers;
  final bool openForDiscussion;

  Map<String, dynamic> toJson() => {
        'carId': carId,
        'price': price,
        'description': description,
        'location': location.toJson(),
        'showCarDetails': showCarDetails,
        'showServiceHistory': showServiceHistory,
        'acceptOffers': acceptOffers,
        'openForDiscussion': openForDiscussion,
      };
}
