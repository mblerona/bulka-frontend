/// What the Create Offer wizard needs from the backend, and what it sends,
/// following the website's listing editor
/// (`ProviderItemizedListingEditorPage`).
library;

/// A municipality or settlement, with its centre (the listing's map point
/// when the host doesn't pick one).
class GeoPlace {
  const GeoPlace({
    required this.id,
    required this.name,
    this.latitude,
    this.longitude,
  });

  factory GeoPlace.fromJson(Map<String, dynamic> json) {
    final centroid = json['centroid'];
    double? coordinate(String key) => centroid is Map<String, dynamic>
        ? (centroid[key] as num?)?.toDouble()
        : null;
    return GeoPlace(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      latitude: coordinate('latitude'),
      longitude: coordinate('longitude'),
    );
  }

  final String id;
  final String name;
  final double? latitude;
  final double? longitude;

  bool get hasCentre => latitude != null && longitude != null;
}

/// `GET /api/property-types`: house, apartment, rural stay…
class PropertyType {
  const PropertyType({required this.id, required this.name, this.description});

  factory PropertyType.fromJson(Map<String, dynamic> json) => PropertyType(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    description: json['description'] as String?,
  );

  final String id;
  final String name;
  final String? description;
}

/// What the listing offers: the website's first question ("Изберете што
/// нудите").
enum OfferKind { accommodation, experience }

/// How an experience is priced.
enum ExperiencePricing {
  perPerson('PricePerPerson'),
  perSlot('PricePerTerm');

  const ExperiencePricing(this.backendValue);

  final String backendValue;
}

/// Everything "Објави" sends: the listing, its one item (an accommodation
/// with its capacity and nightly price, or an experience with its time
/// slots), its photos and cancellation terms.
class CreateOfferRequest {
  const CreateOfferRequest({
    this.kind = OfferKind.accommodation,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.regionId,
    required this.municipalityId,
    required this.settlementId,
    required this.addressLine,
    required this.latitude,
    required this.longitude,
    required this.propertyTypeId,
    required this.guestCapacity,
    required this.bedroomCount,
    required this.nightlyPrice,
    required this.amenityIds,
    required this.photos,
    required this.refundDaysBefore,
    required this.refundPercentage,
    this.minimumGuests = 1,
    this.durationMinutes = 120,
    this.advanceNoticeHours = 24,
    this.pricing = ExperiencePricing.perPerson,
    this.slotStarts = const [],
  });

  final OfferKind kind;

  final String title;
  final String description;
  final String categoryId;
  final String regionId;
  final String municipalityId;
  final String? settlementId;
  final String addressLine;
  final double latitude;
  final double longitude;
  final String? propertyTypeId;

  /// Accommodation: guests; experience: places per time slot.
  final int guestCapacity;
  final int bedroomCount;

  /// Per night (accommodation), or per person / per slot (experience).
  final double nightlyPrice;
  final List<String> amenityIds;

  /// Local files, the first is the cover.
  final List<OfferPhoto> photos;
  final int refundDaysBefore;
  final double refundPercentage;

  // Experience only.
  final int minimumGuests;
  final int durationMinutes;
  final int advanceNoticeHours;
  final ExperiencePricing pricing;

  /// When the experience takes place, each lasting [durationMinutes].
  final List<DateTime> slotStarts;

  bool get isExperience => kind == OfferKind.experience;

  /// `POST /api/provider/itemized-listings`. The texts are sent as
  /// Macedonian, which the backend requires.
  Map<String, Object?> listingBody(String clientDraftId) => {
    'regionId': regionId,
    'municipalityId': municipalityId,
    'settlementId': settlementId,
    'addressLine': addressLine.trim(),
    'exactLocation': {'latitude': latitude, 'longitude': longitude},
    'priceCurrencyCode': 'MKD',
    'paymentMode': 'PayOnSite',
    'isBookable': true,
    'publisherType': 'Individual',
    'publisherDisplayName': null,
    'categoryIds': [categoryId],
    'propertyDeclarations': [
      for (final id in amenityIds) {'amenityId': id, 'state': 'Present'},
    ],
    'translations': [
      {
        'languageCode': 'mk',
        'title': title.trim(),
        'shortDescription': '',
        'description': description.trim(),
        'conditions': '',
        'pricingNote': '',
      },
    ],
    'guestCategories': {'categories': <Object>[]},
    'clientDraftId': clientDraftId,
  };

  /// `POST .../{id}/items`. An accommodation is one private unit, priced
  /// per night, with the website's defaults for what the wizard doesn't
  /// ask (check-in 14:00, check-out 11:00, one night minimum, a day's
  /// notice).
  Map<String, Object?> itemBody(int expectedVersion) => {
    'kind': isExperience ? 'Experience' : 'Accommodation',
    'sortOrder': 0,
    'expectedVersion': expectedVersion,
    'translations': [
      {
        'languageCode': 'mk',
        'title': title.trim(),
        'description': '',
        'pricingNote': '',
      },
    ],
    'accommodation': isExperience ? null : _accommodation,
    'experience': isExperience
        ? {
            'capacity': guestCapacity,
            'minimumGuests': minimumGuests,
            'durationMinutes': durationMinutes,
            'advanceNoticeHours': advanceNoticeHours,
            'priceAmount': nightlyPrice,
            'pricingModel': pricing.backendValue,
          }
        : null,
    'guestCategoryPrices': <Object>[],
  };

  Map<String, Object?> get _accommodation => {
    'occupancy': 'Private',
    'unitCount': 1,
    'guestCapacity': guestCapacity,
    'minimumGuests': 1,
    'nightlyPriceAmount': nightlyPrice,
    'priceBasis': 'PerUnit',
    'checkInFrom': '14:00:00',
    'checkOutBy': '11:00:00',
    'minimumNights': 1,
    'maximumNights': null,
    'advanceNoticeDays': 1,
    'sameDayRequestCutoff': null,
    'propertyTypeId': propertyTypeId,
    'areaSquareMetres': null,
    'entranceFloor': null,
    'buildingFloorCount': null,
    'bedroomCount': bedroomCount,
    'beds': <Object>[],
  };

  /// `POST .../items/{itemId}/availability/slots`: one time slot, open,
  /// with the experience's places.
  Map<String, Object?> slotBody(
    DateTime start, {
    required int listingVersion,
    required int itemVersion,
  }) => {
    'startUtc': start.toUtc().toIso8601String(),
    'endUtc': start
        .add(Duration(minutes: durationMinutes))
        .toUtc()
        .toIso8601String(),
    'capacity': guestCapacity,
    'priceAmountOverride': null,
    'isClosed': false,
    'isHidden': false,
    'hiddenCapacity': 0,
    'expectedVersion': listingVersion,
    'expectedItemVersion': itemVersion,
  };

  /// `PUT .../{id}/cancellation-policy`, the host's own terms (no preset).
  Map<String, Object?> termsBody(int expectedVersion) => {
    'expectedVersion': expectedVersion,
    'cancellationPolicyId': null,
    'refundDaysBefore': refundDaysBefore,
    'refundPercentage': refundPercentage,
  };
}

class OfferPhoto {
  const OfferPhoto({required this.path, required this.name});

  final String path;
  final String name;
}

/// The website's limits.
abstract final class OfferLimits {
  static const titleMax = 160;
  static const descriptionMax = 4000;

  /// A cover and ten more.
  static const photosMax = 11;
  static const refundDaysMax = 365;

  /// An experience lasts whole half hours.
  static const durationStep = 30;
  static const slotsMax = 30;

  static bool isValidRefundDays(String text) {
    final value = int.tryParse(text.trim());
    return RegExp(r'^\d+$').hasMatch(text.trim()) &&
        value != null &&
        value <= refundDaysMax;
  }

  static bool isValidRefundPercentage(String text) {
    final trimmed = text.trim().replaceAll(',', '.');
    final value = double.tryParse(trimmed);
    return RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(trimmed) &&
        value != null &&
        value <= 100;
  }
}
