/// What the guest is booking: one accommodation item of a listing, for
/// some nights and guests. The quote and the booking send the same
/// `selections` ([toJson]).
class BookingSelection {
  const BookingSelection({
    required this.listingSlug,
    required this.listingItemId,
    required this.arrivalDate,
    required this.departureDate,
    required this.guestCount,
  });

  final String listingSlug;
  final String listingItemId;
  final DateTime arrivalDate;
  final DateTime departureDate;
  final int guestCount;

  /// One item of `selections`. The guest count is sent as adults (the form
  /// doesn't ask about children yet). `unitCount` is null: the backend
  /// takes the item's own; 1 is refused for shared accommodation.
  Map<String, Object?> toJson() => {
    'listingItemId': listingItemId,
    'participantCount': guestCount,
    'unitCount': null,
    'arrivalDate': _apiDate(arrivalDate),
    'departureDate': _apiDate(departureDate),
    'experienceSlotId': null,
    'adultCount': guestCount,
    'childCount': 0,
    'seniorCount': 0,
    'studentCount': 0,
  };

  @override
  bool operator ==(Object other) =>
      other is BookingSelection &&
      other.listingSlug == listingSlug &&
      other.listingItemId == listingItemId &&
      other.arrivalDate == arrivalDate &&
      other.departureDate == departureDate &&
      other.guestCount == guestCount;

  @override
  int get hashCode => Object.hash(
    listingSlug,
    listingItemId,
    arrivalDate,
    departureDate,
    guestCount,
  );

  /// `yyyy-MM-dd`, as the bookings API takes dates.
  static String _apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// The price and terms the backend quotes for a booking
/// (`POST /api/itemized-listings/{slug}/quote`), shown on Booking Request
/// before the guest books. Booking sends back its [fingerprint], so the
/// guest can't book at a price or on terms they haven't seen.
class BookingQuote {
  const BookingQuote({
    required this.fingerprint,
    required this.total,
    this.currencyCode = 'MKD',
    this.nights = const [],
    this.cancellation,
  });

  /// Null if the response has no fingerprint (then it can't be booked).
  static BookingQuote? fromJson(Map<String, dynamic> json) {
    final fingerprint = json['quoteFingerprint'];
    final total =
        (json['payableAmount'] as num?) ?? (json['totalAmount'] as num?);
    if (fingerprint is! String || fingerprint.isEmpty || total == null) {
      return null;
    }
    final lines = [
      for (final line in (json['lines'] as List?) ?? const [])
        if (line is Map<String, dynamic>) line,
    ];
    final policy = json['cancellationPolicy'];
    return BookingQuote(
      fingerprint: fingerprint,
      total: total.toDouble(),
      currencyCode: json['currencyCode'] as String? ?? 'MKD',
      nights: [
        for (final line in lines)
          for (final charge in (line['charges'] as List?) ?? const [])
            if (charge is Map<String, dynamic>) ?QuoteNight.fromJson(charge),
      ],
      cancellation: policy is Map<String, dynamic>
          ? CancellationPolicy.fromJson(policy)
          : null,
    );
  }

  final String fingerprint;

  /// What the guest pays (`payableAmount`, or `totalAmount` without a
  /// coupon).
  final double total;
  final String currencyCode;

  /// The price of each night, in date order.
  final List<QuoteNight> nights;
  final CancellationPolicy? cancellation;

  /// Every night costs the same, so one "price × nights" row says it all.
  bool get hasOneNightlyPrice =>
      nights.isNotEmpty && nights.every((n) => n.amount == nights.first.amount);
}

/// One night of a quote (`lines[].charges[]`).
class QuoteNight {
  const QuoteNight({required this.date, required this.amount});

  static QuoteNight? fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse('${json['date']}');
    final amount = json['totalAmount'] as num?;
    if (date == null || amount == null) return null;
    return QuoteNight(
      date: DateTime(date.year, date.month, date.day),
      amount: amount.toDouble(),
    );
  }

  final DateTime date;
  final double amount;
}

/// The cancellation terms of a quote (`cancellationPolicy`).
class CancellationPolicy {
  const CancellationPolicy({
    this.names = const {},
    this.descriptions = const {},
    this.refundTiers = const [],
  });

  factory CancellationPolicy.fromJson(Map<String, dynamic> json) {
    final names = <String, String>{};
    final descriptions = <String, String>{};
    for (final t in (json['translations'] as List?) ?? const []) {
      if (t is! Map<String, dynamic>) continue;
      final language = t['languageCode'];
      if (language is! String) continue;
      final name = (t['name'] as String?)?.trim();
      final description = (t['description'] as String?)?.trim();
      if (name != null && name.isNotEmpty) names[language] = name;
      if (description != null && description.isNotEmpty) {
        descriptions[language] = description;
      }
    }
    return CancellationPolicy(
      names: names,
      descriptions: descriptions,
      refundTiers: [
        for (final tier in (json['refundTiers'] as List?) ?? const [])
          if (tier is Map<String, dynamic>)
            RefundTier(
              hoursBeforeStart:
                  (tier['minimumHoursBeforeStart'] as num?)?.toInt() ?? 0,
              percentage: (tier['refundPercentage'] as num?)?.toInt() ?? 0,
            ),
      ]..sort((a, b) => b.hoursBeforeStart.compareTo(a.hoursBeforeStart)),
    );
  }

  /// By language code (the backend sends `mk` and `en`).
  final Map<String, String> names;
  final Map<String, String> descriptions;

  /// Earliest cancellation first.
  final List<RefundTier> refundTiers;

  /// The name in [language], else English, else Macedonian, else any.
  String? nameIn(String language) => _pick(names, language);
  String? descriptionIn(String language) => _pick(descriptions, language);

  static String? _pick(Map<String, String> texts, String language) =>
      texts[language] ??
      texts['en'] ??
      texts['mk'] ??
      (texts.isEmpty ? null : texts.values.first);
}

/// Cancelling at least [hoursBeforeStart] hours before the start refunds
/// [percentage] percent.
class RefundTier {
  const RefundTier({required this.hoursBeforeStart, required this.percentage});

  final int hoursBeforeStart;
  final int percentage;
}
