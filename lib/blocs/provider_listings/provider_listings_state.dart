part of 'provider_listings_bloc.dart';

enum ProviderListingsStatus { initial, loading, loaded, failed }

final class ProviderListingsState {
  ProviderListingsState({
    List<ProviderListing> listings = const [],
    this.fetchedFor,
    this.status = ProviderListingsStatus.initial,
    this.hasLoaded = false,
  }) : listings = List.unmodifiable(listings);

  /// Newest first: the active ones, then the archived ones.
  final List<ProviderListing> listings;

  /// The Provider account [listings] belong to.
  final String? fetchedFor;
  final ProviderListingsStatus status;

  /// [listings] were loaded at least once for [fetchedFor] (a failed reload
  /// keeps them).
  final bool hasLoaded;

  /// The listings of [userId]; empty for any other account.
  List<ProviderListing> forProvider(String? userId) =>
      userId != null && userId == fetchedFor ? listings : const [];

  /// The Dashboard's "Активни понуди" and "На преглед" for [userId], or
  /// nulls until they're loaded for that account.
  (int?, int?) countsFor(String? userId) {
    if (userId == null || userId != fetchedFor || !hasLoaded) {
      return (null, null);
    }
    int count(ListingStatus status) =>
        listings.where((l) => l.status == status).length;
    return (count(ListingStatus.active), count(ListingStatus.pendingReview));
  }
}
