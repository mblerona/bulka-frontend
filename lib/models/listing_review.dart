/// A guest's review of a *listing/property* — deliberately the opposite
/// direction from `GuestRating` (a provider rating a guest after a
/// completed reservation). The two are separate concepts with separate
/// authors and separate subjects; this one is never written by a
/// provider and never reachable from the Provider Rate Guest flow.
class ListingReview {
  const ListingReview({
    required this.id,
    required this.listingId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.reservationId,
  });

  /// One item of `GET /api/listings/{slug}/reviews`.
  ///
  /// Swagger doesn't describe this response and no listing had a review to
  /// check it against, so this accepts the names the backend's other review
  /// DTOs use (`rating`, `reviewText`, `submittedAtUtc`) and a few likely
  /// alternatives. [authorName] is empty when no author name is sent.
  factory ListingReview.fromJson(
    Map<String, dynamic> json, {
    required String listingId,
  }) {
    String text(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return '';
    }

    final rating = (json['rating'] as num?)?.round() ?? 0;
    return ListingReview(
      id: '${json['id'] ?? ''}',
      listingId: listingId,
      authorName: text(const [
        'authorDisplayName',
        'authorName',
        'buyerDisplayName',
        'buyerName',
        'reviewerName',
      ]),
      rating: rating.clamp(0, 5),
      comment: text(const ['reviewText', 'comment', 'text']),
      createdAt:
          _parseDate(json['submittedAtUtc']) ??
          _parseDate(json['createdAtUtc']) ??
          DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  final String id;
  final String listingId;
  final String authorName;

  /// Whole stars, 1–5 (0 if the backend sent none) — matches the Figma "★★★★★" rendering exactly
  /// (repeated glyph count), not a fractional average.
  final int rating;
  final String comment;
  final DateTime createdAt;

  /// The completed `Reservation` this review was written for — the
  /// one-review-per-reservation uniqueness boundary
  /// (`ListingReviewsState.hasReviewForReservation`). Nullable: the
  /// 2 pre-existing mock reviews predate this relationship (neither mock
  /// author actually has a *completed* reservation for that listing in
  /// the mock data) and simply don't participate in the dedup check;
  /// every review created through the real Leave Review flow always has
  /// a real one.
  final String? reservationId;
}
