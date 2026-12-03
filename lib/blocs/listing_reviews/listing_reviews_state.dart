part of 'listing_reviews_bloc.dart';

final class ListingReviewsState {
  ListingReviewsState(
    List<ListingReview> reviews, {
    Map<String, List<ListingReview>> fetched = const {},
  }) : reviews = List.unmodifiable(reviews),
       fetched = Map.unmodifiable(fetched);

  /// Left in the app (the still-local Leave Review flow, and sample data).
  /// Newest first.
  final List<ListingReview> reviews;

  /// From `GET /api/listings/{slug}/reviews`, by listing id, in the order
  /// the backend sent them.
  final Map<String, List<ListingReview>> fetched;

  List<ListingReview> forListing(String listingId) => [
    ...reviews.where((r) => r.listingId == listingId),
    ...?fetched[listingId],
  ];

  bool hasReviewForReservation(String reservationId) =>
      reviews.any((r) => r.reservationId == reservationId);

  /// The average of the listing's reviews, or its stored rating when it has
  /// none yet.
  double? effectiveRating(ProviderListing listing) {
    final listingReviews = forListing(listing.id);
    if (listingReviews.isEmpty) return listing.rating;
    final sum = listingReviews.fold<int>(0, (total, r) => total + r.rating);
    return sum / listingReviews.length;
  }

  ListingReviewsState copyWith({
    List<ListingReview>? reviews,
    Map<String, List<ListingReview>>? fetched,
  }) => ListingReviewsState(
    reviews ?? this.reviews,
    fetched: fetched ?? this.fetched,
  );
}
