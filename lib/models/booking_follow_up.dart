/// What a Provider can still do with one of their bookings after the
/// guest's time: record how each booked item went, and rate the guest.
/// Read from a booking in `/api/provider/bookings`; field names and rules
/// taken from the website (`Ve`/`ke` in `ItemizedBookingItems-*.js`):
///
/// - an itemized booking records an outcome per item (`Completed` or
///   `NoShow`) once the booking is `Confirmed` and the item's end has
///   passed (`POST .../items/{itemId}/outcome`);
/// - any other booking is completed or marked a no-show as a whole, within
///   a day after its end (`POST .../complete`, `.../no-show`);
/// - the guest is rated per item that was `Completed`, before that item's
///   review deadline (`.../items/{itemId}/guest-review`), or, for a booking
///   that isn't itemized, once it's `Completed` and before its deadline
///   (`.../guest-review`).
///
/// The Tourist's side (`/api/bookings`) uses the same booking: they review
/// each item that was `Completed`, before its review deadline
/// (`POST /api/bookings/{id}/items/{itemId}/review`), or a booking that
/// isn't itemized once it's `Completed` and before its deadline
/// (`POST /api/bookings/{id}/review`). Rules from the website's `G`/`K`/`q`.
///
/// Before the guest's time the host can cancel (website's `ke`):
/// `POST .../cancel` (`{ reason }`) for a pending or confirmed booking
/// that isn't paid and has no outcome yet; a paid one that's confirmed
/// and hasn't started goes through `POST .../cancel-confirmed`
/// (`{ reason, expectedVersion }`), which refunds the guest. Neither for a
/// booking that's part of a rural trip.
///
/// The host answers the guest's approved, public review of a completed
/// item ([GuestBookingReview]).
class BookingFollowUp {
  const BookingFollowUp({
    required this.version,
    required this.itemized,
    required this.confirmed,
    required this.completed,
    this.pending = false,
    this.paid = false,
    this.ruralTrip = false,
    this.start,
    this.end,
    this.guestReviewed = false,
    this.reviewed = false,
    this.reviewDeadline,
    this.review,
    this.items = const [],
  });

  /// From a booking's JSON; null if it has no id.
  static BookingFollowUp? fromJson(Map<String, dynamic> json) {
    if (json['id'] is! String) return null;
    final status = '${json['status'] ?? ''}'.toLowerCase();
    return BookingFollowUp(
      version: (json['version'] as num?)?.toInt() ?? 0,
      itemized: '${json['mode'] ?? ''}'.toLowerCase() == 'itemized',
      confirmed: status == 'confirmed',
      completed: status == 'completed',
      pending: status.startsWith('pending'),
      paid: _isPaid(json['paymentStatus']),
      ruralTrip: json['ruralTripBookingId'] != null,
      start: _time(json['startUtc']),
      end: _time(json['endUtc']),
      guestReviewed: json['providerGuestReview'] != null,
      reviewed: json['hasReview'] == true || json['review'] != null,
      reviewDeadline: _time(json['reviewDeadlineUtc']),
      review: status == 'completed' ? GuestBookingReview.fromJson(json) : null,
      items: [
        for (final item in (json['items'] as List?) ?? const [])
          if (item is Map<String, dynamic> && item['id'] is String)
            BookingItemFollowUp.fromJson(item),
      ],
    );
  }

  /// Sent back with every action, so a booking changed meanwhile is
  /// refused instead of overwritten.
  final int version;
  final bool itemized;
  final bool confirmed;
  final bool completed;

  /// Waiting for the host to confirm or reject.
  final bool pending;

  /// The guest paid (`Paid` / `PartiallyPaid`).
  final bool paid;

  /// Part of a rural trip, which is managed as a whole.
  final bool ruralTrip;
  final DateTime? start;
  final DateTime? end;
  final bool guestReviewed;

  /// The guest's review of a booking that isn't itemized, if it can be
  /// answered.
  final GuestBookingReview? review;

  /// The Tourist reviewed the booking (`hasReview` / `review`; for a booking
  /// that isn't itemized).
  final bool reviewed;
  final DateTime? reviewDeadline;
  final List<BookingItemFollowUp> items;

  // ── Cancelling ──

  bool get _hasOutcome => items.any((i) => i.outcome != null);

  /// `POST .../cancel`: pending or confirmed, unpaid, no outcome yet.
  bool get canCancel =>
      !ruralTrip && (pending || confirmed) && !paid && !_hasOutcome;

  /// `POST .../cancel-confirmed`: confirmed and not started yet; refunds
  /// the guest.
  bool canCancelWithRefund(DateTime now) =>
      !ruralTrip &&
      confirmed &&
      (start == null || start!.isAfter(now)) &&
      !_hasOutcome;

  /// The host can cancel this booking one way or the other.
  bool canCancelNow(DateTime now) => canCancel || canCancelWithRefund(now);

  // ── The guest's reviews, for the host to answer ──

  /// Every review of this booking the host can see and answer.
  List<GuestBookingReview> get reviews => [
    ?review,
    for (final item in items) ?item.review,
  ];

  /// Items whose outcome can be recorded now.
  List<BookingItemFollowUp> itemsAwaitingOutcome(DateTime now) => [
    if (itemized && confirmed)
      for (final item in items)
        if (item.outcome == null && item.end != null && !item.end!.isAfter(now))
          item,
  ];

  /// A booking that isn't itemized: can be completed / marked a no-show.
  bool canCompleteWhole(DateTime now) {
    final end = this.end;
    return !itemized &&
        confirmed &&
        end != null &&
        !end.isAfter(now) &&
        now.isBefore(end.add(const Duration(days: 1)));
  }

  /// Whether the host has an outcome to record ("Заврши" / "Не се појави").
  bool awaitsOutcome(DateTime now) =>
      itemsAwaitingOutcome(now).isNotEmpty || canCompleteWhole(now);

  /// Items the guest can be rated for now.
  List<BookingItemFollowUp> itemsToRate(DateTime now) => [
    if (itemized)
      for (final item in items)
        if (item.outcome == 'Completed' &&
            !item.guestReviewed &&
            item.reviewDeadline != null &&
            !item.reviewDeadline!.isBefore(now))
          item,
  ];

  /// A booking that isn't itemized: the guest can be rated now.
  bool canRateWhole(DateTime now) =>
      !itemized &&
      completed &&
      !guestReviewed &&
      (reviewDeadline == null || !reviewDeadline!.isBefore(now));

  /// Whether "Оцени гостин" applies.
  bool canRateGuest(DateTime now) =>
      itemsToRate(now).isNotEmpty || canRateWhole(now);

  /// The guest was already rated (for the whole booking or an item).
  bool get guestRated => guestReviewed || items.any((i) => i.guestReviewed);

  // ── The Tourist's review of the booking ──

  /// Items the Tourist can review now.
  List<BookingItemFollowUp> itemsToReview(DateTime now) => [
    if (itemized)
      for (final item in items)
        if (item.outcome == 'Completed' &&
            !item.reviewed &&
            item.reviewDeadline != null &&
            !item.reviewDeadline!.isBefore(now))
          item,
  ];

  /// A booking that isn't itemized: the Tourist can review it now.
  bool canReviewWhole(DateTime now) =>
      !itemized &&
      completed &&
      !reviewed &&
      (reviewDeadline == null || !reviewDeadline!.isBefore(now));

  /// Whether "Остави рецензија" applies.
  bool canReview(DateTime now) =>
      itemsToReview(now).isNotEmpty || canReviewWhole(now);

  /// The Tourist already reviewed it (the whole booking or an item).
  bool get touristReviewed =>
      itemized ? items.any((i) => i.reviewed) : reviewed;

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  static bool _isPaid(Object? status) =>
      status == 'Paid' || status == 'PartiallyPaid';
}

/// The guest's review of a completed booking (or item) and the host's
/// answer. Only approved, public reviews are answered (the website's
/// `itemized-review-reply`): `POST /api/provider/reviews/{id}/reply`
/// (`{ replyText }`), or `PUT` the same to change an answer that's still
/// waiting for moderation. Once moderated it can't be changed.
class GuestBookingReview {
  const GuestBookingReview({
    required this.id,
    required this.rating,
    this.text = '',
    this.replyText,
    this.replyStatus,
  });

  /// The `review` of a booking or item JSON, with its `providerReply`.
  /// Null if there's none, or it isn't approved and public.
  static GuestBookingReview? fromJson(Map<String, dynamic> owner) {
    final review = owner['review'];
    if (review is! Map<String, dynamic>) return null;
    final id = review['id'];
    if (id is! String ||
        review['status'] != 'Approved' ||
        review['isPublic'] == false) {
      return null;
    }
    final reply = owner['providerReply'];
    final replyText = reply is Map<String, dynamic>
        ? reply['replyText'] as String?
        : review['providerReplyText'] as String?;
    final replyStatus = reply is Map<String, dynamic>
        ? reply['replyStatus'] as String?
        : review['providerReplyStatus'] as String?;
    return GuestBookingReview(
      id: id,
      rating: (review['rating'] as num?)?.toInt() ?? 0,
      text: (review['reviewText'] as String?)?.trim() ?? '',
      replyText: replyText?.trim().isEmpty ?? true ? null : replyText!.trim(),
      replyStatus: replyText == null ? null : replyStatus,
    );
  }

  /// The longest answer the backend takes.
  static const replyMaxLength = 1000;

  final String id;

  /// 1–5.
  final int rating;
  final String text;
  final String? replyText;

  /// `PendingModeration`, `Approved` or `Rejected`; null without an answer.
  final String? replyStatus;

  bool get hasReply => replyText != null;

  /// Not answered yet, or the answer is still waiting for moderation.
  bool get canReply => !hasReply || replyStatus == 'PendingModeration';
}

/// One booked item (a stay, a time slot, ...) of a [BookingFollowUp].
class BookingItemFollowUp {
  const BookingItemFollowUp({
    required this.id,
    required this.version,
    this.end,
    this.outcome,
    this.reviewDeadline,
    this.guestReviewed = false,
    this.reviewed = false,
    this.review,
  });

  factory BookingItemFollowUp.fromJson(Map<String, dynamic> json) {
    // A stay's item may only have its departure date.
    final departure = json['departureDate'];
    return BookingItemFollowUp(
      id: json['id'] as String,
      version: (json['version'] as num?)?.toInt() ?? 0,
      end:
          BookingFollowUp._time(json['endUtc']) ??
          (departure is String ? DateTime.tryParse(departure) : null),
      outcome: json['outcome'] as String?,
      reviewDeadline: BookingFollowUp._time(json['reviewDeadlineUtc']),
      guestReviewed: json['providerGuestReview'] != null,
      reviewed: json['review'] != null,
      review: json['outcome'] == 'Completed'
          ? GuestBookingReview.fromJson(json)
          : null,
    );
  }

  final String id;
  final int version;
  final DateTime? end;

  /// `Completed`, `NoShow`, or null while not recorded.
  final String? outcome;
  final DateTime? reviewDeadline;
  final bool guestReviewed;

  /// The Tourist reviewed this item (`review`).
  final bool reviewed;

  /// That review, if the host can see and answer it.
  final GuestBookingReview? review;
}
