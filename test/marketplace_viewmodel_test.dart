import 'package:autivo/core/network/api_exception.dart';
import 'package:autivo/core/network/result.dart';
import 'package:autivo/core/storage/secure_storage_service.dart';
import 'package:autivo/data/datasources/remote/marketplace_api.dart';
import 'package:autivo/data/models/marketplace.dart';
import 'package:autivo/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> listingJson({
  String id = 'listing-1',
  String governorate = 'Tunis',
  bool showCarDetails = false,
  bool showServiceHistory = false,
  bool acceptOffers = true,
  bool openForDiscussion = false,
  String? acceptedOfferId,
  Map<String, dynamic>? myOffer,
}) =>
    {
      'id': id,
      'carId': 'car-1',
      'ownerId': 'owner-1',
      'price': 18500,
      'currency': 'TND',
      'description': 'Clean family car',
      'location': {
        'governorate': governorate,
        'city': 'La Marsa',
        'latitude': 36.887,
        'longitude': 10.318,
      },
      'car': {
        'id': 'car-1',
        'make': 'Peugeot',
        'model': '208',
        'year': 2019,
        'fuelType': 'gasoline',
        'transmission': 'Manual',
        'licensePlate': '241 تونس 1234',
        'status': 'active',
      },
      'owner': {'id': 'owner-1', 'firstName': 'Ahmed', 'lastName': 'Ben Ali'},
      'showCarDetails': showCarDetails,
      'showServiceHistory': showServiceHistory,
      'acceptOffers': acceptOffers,
      'openForDiscussion': openForDiscussion,
      'status': 'active',
      'acceptedOfferId': acceptedOfferId,
      'offersCount': 0,
      'myOffer': myOffer,
      'createdAt': '2026-12-25T10:00:00.000Z',
    };

Map<String, dynamic> offerJson({
  String id = 'offer-1',
  num price = 17000,
  String status = 'pending',
}) =>
    {
      'id': id,
      'listingId': 'listing-1',
      'buyerId': 'buyer-1',
      'price': price,
      'message': 'Interested',
      'status': status,
      'createdAt': '2026-12-25T10:05:00.000Z',
    };

class FakeMarketplaceApi extends MarketplaceApi {
  FakeMarketplaceApi() : super(Dio());

  List<MarketplaceListing> listings = [];
  List<MarketplaceOffer> offers = [];
  String? lastGovernorate;
  ApiException? nextError;

  @override
  Future<Result<List<MarketplaceListing>>> listListings({
    String? q,
    String? governorate,
    bool? mine,
  }) async {
    lastGovernorate = governorate;
    if (nextError != null) return Result.failure(nextError!);
    final data = mine == true
        ? listings.where((l) => l.ownerId == 'owner-1').toList()
        : listings.where((l) => governorate == null || l.location.governorate == governorate).toList();
    return Result.success(data);
  }

  @override
  Future<Result<MarketplaceListing>> getListing(String id) async {
    if (nextError != null) return Result.failure(nextError!);
    final found = listings.firstWhere(
      (l) => l.id == id,
      orElse: () => listings.first,
    );
    return Result.success(found);
  }

  @override
  Future<Result<MarketplaceOffer>> createOffer(
    String listingId, {
    required num price,
    String message = '',
  }) async {
    if (nextError != null) return Result.failure(nextError!);
    final offer = MarketplaceOffer.fromJson(offerJson(price: price));
    offers = [offer];
    return Result.success(offer);
  }

  @override
  Future<Result<List<MarketplaceOffer>>> listOffers(String listingId) async =>
      Result.success(offers);

  @override
  Future<Result<void>> deleteListing(String id) async {
    listings.removeWhere((l) => l.id == id);
    return Result.success(null);
  }
}

void main() {
  group('Marketplace models', () {
    test('parses privacy toggles, location, and the Tunisian plate', () {
      final listing = MarketplaceListing.fromJson(
        listingJson(showCarDetails: true, showServiceHistory: true),
      );

      expect(listing.price, 18500);
      expect(listing.currency, 'TND');
      expect(listing.car.licensePlate, '241 تونس 1234');
      expect(listing.car.hasFullDetails, isFalse);
      expect(listing.location.display, 'La Marsa, Tunis');
      expect(listing.showCarDetails, isTrue);
      expect(listing.showServiceHistory, isTrue);
      expect(listing.acceptOffers, isTrue);
      expect(listing.openForDiscussion, isFalse);
      expect(listing.isActive, isTrue);
    });
  });

  group('MarketplaceViewModel', () {
    late FakeMarketplaceApi api;
    late MarketplaceViewModel vm;

    setUp(() {
      api = FakeMarketplaceApi();
      vm = MarketplaceViewModel(api, SecureStorageService());
    });

    test('loads listings and applies governorate filter', () async {
      api.listings = [
        MarketplaceListing.fromJson(listingJson(id: 'a', governorate: 'Tunis')),
        MarketplaceListing.fromJson(listingJson(id: 'b', governorate: 'Sousse')),
      ];

      await vm.loadListings();
      expect(vm.listings, hasLength(2));
      expect(vm.isLoading, isFalse);

      await vm.loadListings(governorate: 'Sousse');
      expect(api.lastGovernorate, 'Sousse');
      expect(vm.listings.map((l) => l.id), ['b']);
    });

    test('stores an API failure without wiping existing listings', () async {
      api.listings = [MarketplaceListing.fromJson(listingJson())];
      await vm.loadListings();

      api.nextError = ApiException(
        code: 'OFFERS_DISABLED',
        message: 'Seller is not accepting offers',
      );
      await vm.createOffer('listing-1', price: 17000);

      expect(vm.error?.code, 'OFFERS_DISABLED');
      expect(vm.offers, isEmpty);
      expect(vm.listings, hasLength(1));
    });

    test('createOffer records the offer and refreshes the selected listing', () async {
      api.listings = [
        MarketplaceListing.fromJson(
          listingJson(myOffer: offerJson(status: 'accepted')),
        ),
      ];
      await vm.loadListing('listing-1');
      expect(vm.selectedListing?.myOffer?.status, 'accepted');

      final offer = await vm.createOffer('listing-1', price: 16000);
      expect(offer, isNotNull);
      expect(offer!.price, 16000);
      expect(vm.offers, hasLength(1));
      expect(vm.selectedListing?.id, 'listing-1');
      expect(vm.isLoading, isFalse);
    });

    test('deleteListing removes the listing from browse and my listings', () async {
      api.listings = [MarketplaceListing.fromJson(listingJson())];
      await vm.loadListings();
      await vm.loadMyListings();
      await vm.loadListing('listing-1');

      final deleted = await vm.deleteListing('listing-1');
      expect(deleted, isTrue);
      expect(vm.listings, isEmpty);
      expect(vm.myListings, isEmpty);
      expect(vm.selectedListing, isNull);
    });
  });
}
