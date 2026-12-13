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
class BookingFollowUp {
  const BookingFollowUp({
    required this.version,
    required this.itemized,
    required this.confirmed,
    required this.completed,
    this.end,
    this.guestReviewed = false,
    this.reviewDeadline,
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
      end: _time(json['endUtc']),
      guestReviewed: json['providerGuestReview'] != null,
      reviewDeadline: _time(json['reviewDeadlineUtc']),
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
  final DateTime? end;
  final bool guestReviewed;
  final DateTime? reviewDeadline;
  final List<BookingItemFollowUp> items;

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

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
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
    );
  }

  final String id;
  final int version;
  final DateTime? end;

  /// `Completed`, `NoShow`, or null while not recorded.
  final String? outcome;
  final DateTime? reviewDeadline;
  final bool guestReviewed;
}
