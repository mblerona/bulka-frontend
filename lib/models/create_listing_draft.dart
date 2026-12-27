import 'package:agroekoturizam/models/create_offer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:agroekoturizam/models/listing_amenity.dart';
import 'package:agroekoturizam/models/listing_category.dart';

/// The categories the Create Offer wizard (and the search filters) offer,
/// in display order. Chips show [ListingCategory.shortLabel].
const List<ListingCategory> createOfferCategories = ListingCategory.values;

/// Whether a listing in [category] charges a nightly price — only
/// accommodation does (Step 6's "по ноќ, доколку се работи за сместување"
/// hint). A listing with no category doesn't.
bool categoryRequiresPrice(ListingCategory? category) =>
    category?.requiresPrice ?? false;

/// Mutable, single shared draft for the entire Create Offer wizard.
/// Deliberately not immutable/copyWith-based like the app's persisted
/// domain models (`ProviderListing` etc.) — this is edited field-by-field
/// across 6 steps by one screen's `State`, closer in spirit to how
/// `ProviderProfileScreen` already manages many fields directly.
///
/// Every field starts at a genuinely blank value — the Figma mockup's
/// filled-looking numbers/checkboxes are illustrative example content
/// (same convention as every other screen's Figma placeholders in this
/// app), not sensible defaults for a brand new listing.
class CreateListingDraft {
  ListingCategory category = createOfferCategories.first;
  String title = '';
  String location = '';

  int guestCapacity = 1;
  int roomCount = 1;
  int bedCount = 1;

  Set<ListingAmenity> amenities = {};

  List<XFile> photos = [];

  String description = '';
  double? price;

  // Signed in, the wizard creates the listing on the backend and also
  // asks for these (the backend needs them before a review):
  OfferKind? offerKind;
  String? categoryId;
  String categoryName = '';
  String? regionId;
  String? municipalityId;
  String? settlementId;
  String addressLine = '';
  String? propertyTypeId;
  Set<String> amenityIds = {};

  /// Cancellation terms: the guest gets [refundPercentage] % back when
  /// cancelling at least [refundDaysBefore] days before arrival.
  String refundDaysBefore = '';
  String refundPercentage = '';

  // An experience ([guestCapacity] is its places per time slot):
  int minimumGuests = 1;
  int durationMinutes = 120;
  int advanceNoticeHours = 24;
  ExperiencePricing pricing = ExperiencePricing.perPerson;
  List<DateTime> slotStarts = [];

  bool get isExperience => offerKind == OfferKind.experience;

  static const int minPhotos = 5;

  bool get hasMeaningfulContent =>
      title.trim().isNotEmpty ||
      location.trim().isNotEmpty ||
      addressLine.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      photos.isNotEmpty;

  bool get isStep1Valid => title.trim().isNotEmpty;
  bool get isStep2Valid => location.trim().isNotEmpty;
  bool get isStep3Valid => true;
  bool get isStep4Valid => true;
  bool get isStep5Valid => photos.length >= minPhotos;
  bool get isStep6Valid =>
      description.trim().isNotEmpty &&
      (!categoryRequiresPrice(category) || (price != null && price! > 0));
}
