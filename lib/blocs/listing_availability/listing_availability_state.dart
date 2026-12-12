part of 'listing_availability_bloc.dart';

enum ListingAvailabilityStatus { initial, loading, loaded, failed }

/// One open night of a listing item (an item of `nights` in the
/// availability response).
final class OpenNight {
  const OpenNight({
    required this.listingItemId,
    required this.date,
    required this.remainingCapacity,
  });

  /// Null if the night has no item id or date.
  static OpenNight? fromJson(Map<String, dynamic> json) {
    final itemId = json['listingItemId'];
    final date = DateTime.tryParse('${json['date']}');
    if (itemId is! String || date == null) return null;
    return OpenNight(
      listingItemId: itemId,
      date: DateTime(date.year, date.month, date.day),
      remainingCapacity: (json['remainingCapacity'] as num?)?.toInt() ?? 0,
    );
  }

  final String listingItemId;

  /// The night's date (local midnight), i.e. the night starting that day.
  final DateTime date;
  final int remainingCapacity;
}

final class ListingAvailabilityState {
  const ListingAvailabilityState({
    this.statuses = const {},
    this.nights = const {},
  });

  /// By listing slug.
  final Map<String, ListingAvailabilityStatus> statuses;
  final Map<String, List<OpenNight>> nights;

  ListingAvailabilityStatus statusFor(String slug) =>
      statuses[slug] ?? ListingAvailabilityStatus.initial;

  /// The dates (local midnight) of [listingItemId]'s nights that still
  /// have room, or null if [slug]'s nights haven't loaded.
  Set<DateTime>? openNightsFor(String slug, String listingItemId) {
    final all = nights[slug];
    if (all == null) return null;
    return {
      for (final night in all)
        if (night.listingItemId == listingItemId && night.remainingCapacity > 0)
          night.date,
    };
  }

  ListingAvailabilityState withStatus(
    String slug,
    ListingAvailabilityStatus status,
  ) => ListingAvailabilityState(
    statuses: {...statuses, slug: status},
    nights: nights,
  );

  ListingAvailabilityState withNights(String slug, List<OpenNight> loaded) =>
      ListingAvailabilityState(
        statuses: {...statuses, slug: ListingAvailabilityStatus.loaded},
        nights: {...nights, slug: List.unmodifiable(loaded)},
      );
}
