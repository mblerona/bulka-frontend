part of 'provider_listing_counts_bloc.dart';

final class ProviderListingCountsState {
  const ProviderListingCountsState({
    this.countedFor,
    this.active,
    this.underReview,
  });

  /// The Provider account the counts belong to.
  final String? countedFor;

  /// Null until loaded (or if loading failed).
  final int? active;
  final int? underReview;

  /// The counts for [userId], or nulls for any other account.
  (int?, int?) forProvider(String? userId) =>
      userId != null && userId == countedFor
      ? (active, underReview)
      : (null, null);
}
