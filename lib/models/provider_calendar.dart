import 'package:agroekoturizam/models/availability_status.dart';

/// One of the host's listings on the calendar, from
/// `GET /api/provider/itemized-listings` (the website's calendar page).
class CalendarListing {
  const CalendarListing({
    required this.id,
    required this.title,
    required this.status,
    required this.items,
  });

  /// [languageCode] picks the title translation (Macedonian otherwise).
  factory CalendarListing.fromJson(
    Map<String, dynamic> json, {
    required String languageCode,
  }) {
    final items = [
      for (final item in json['items'] as List<dynamic>? ?? const [])
        if (item is Map<String, dynamic> && item['isReference'] != true) item,
    ]..sort((a, b) => _sortOrder(a).compareTo(_sortOrder(b)));
    return CalendarListing(
      id: json['id']?.toString() ?? '',
      title: titleOf(json, languageCode) ?? json['slug'] as String? ?? '',
      status: json['status'] as String? ?? '',
      items: [
        for (final item in items)
          CalendarItem.fromJson(item, languageCode: languageCode),
      ],
    );
  }

  final String id;
  final String title;
  final String status;

  /// The bookable parts (rooms, units, experiences). Combined listings'
  /// reference items are left out: they use their source's calendar.
  final List<CalendarItem> items;

  bool get isSuspended => status.toLowerCase() == 'suspended';

  static int _sortOrder(Map<String, dynamic> json) =>
      (json['sortOrder'] as num?)?.toInt() ?? 0;

  /// `translations[].title` in [languageCode], else Macedonian.
  static String? titleOf(Map<String, dynamic> json, String languageCode) {
    final translations = [
      for (final t in json['translations'] as List<dynamic>? ?? const [])
        if (t is Map<String, dynamic>) t,
    ];
    String? find(String code) {
      for (final t in translations) {
        final title = (t['title'] as String?)?.trim();
        if (t['languageCode'] == code && title != null && title.isNotEmpty) {
          return title;
        }
      }
      return null;
    }

    return find(languageCode) ?? find('mk') ?? (json['title'] as String?);
  }
}

/// A listing's bookable item. Accommodation is open by the night;
/// experiences have time slots, which the app's calendar doesn't edit.
class CalendarItem {
  const CalendarItem({
    required this.id,
    required this.title,
    required this.isAccommodation,
    required this.defaultCapacity,
  });

  factory CalendarItem.fromJson(
    Map<String, dynamic> json, {
    required String languageCode,
  }) {
    final isAccommodation =
        (json['kind'] as String?)?.toLowerCase() != 'experience';
    final accommodation = json['accommodation'];
    final experience = json['experience'];
    int capacity = 1;
    if (isAccommodation && accommodation is Map<String, dynamic>) {
      // A shared room sells places; a private one is booked whole.
      if ((accommodation['occupancy'] as String?)?.toLowerCase() == 'shared') {
        capacity = (accommodation['guestCapacity'] as num?)?.toInt() ?? 1;
      }
    } else if (experience is Map<String, dynamic>) {
      capacity = (experience['capacity'] as num?)?.toInt() ?? 1;
    }
    return CalendarItem(
      id: json['id']?.toString() ?? '',
      title: CalendarListing.titleOf(json, languageCode) ?? '',
      isAccommodation: isAccommodation,
      defaultCapacity: capacity < 1 ? 1 : capacity,
    );
  }

  final String id;
  final String title;
  final bool isAccommodation;

  /// The capacity a newly opened night gets (the website's default).
  final int defaultCapacity;
}

/// One night of an item (`nights` in
/// `GET .../items/{itemId}/availability`).
class CalendarNight {
  const CalendarNight({
    required this.date,
    this.capacity = 1,
    this.remainingCapacity = 0,
    this.isClosed = false,
    this.isHidden = false,
    this.hiddenCapacity = 0,
    this.priceAmountOverride,
    this.bookedQuantity = 0,
  });

  static CalendarNight? fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    if (date == null) return null;
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    return CalendarNight(
      date: DateTime(date.year, date.month, date.day),
      capacity: number('capacity'),
      remainingCapacity: number('remainingCapacity'),
      isClosed: json['isClosed'] == true,
      isHidden: json['isHidden'] == true,
      hiddenCapacity: number('hiddenCapacity'),
      priceAmountOverride: json['priceAmountOverride'] as num?,
      bookedQuantity:
          number('pendingQuantity') +
          number('confirmedQuantity') +
          number('usedQuantity'),
    );
  }

  final DateTime date;
  final int capacity;
  final int remainingCapacity;
  final bool isClosed;
  final bool isHidden;
  final int hiddenCapacity;
  final num? priceAmountOverride;

  /// Pending plus confirmed (and used) bookings.
  final int bookedQuantity;

  /// Fully booked → occupied; closed → blocked; otherwise open.
  AvailabilityStatus get status {
    if (bookedQuantity > 0 && remainingCapacity <= 0) {
      return AvailabilityStatus.occupied;
    }
    return isClosed ? AvailabilityStatus.blocked : AvailabilityStatus.available;
  }
}

/// An item's nights plus the versions the backend wants back with a write.
class CalendarInventory {
  const CalendarInventory({
    this.nights = const {},
    this.listingVersion,
    this.itemVersion,
  });

  factory CalendarInventory.fromJson(Map<String, dynamic> json) {
    final nights = <DateTime, CalendarNight>{};
    for (final item in json['nights'] as List<dynamic>? ?? const []) {
      if (item is Map<String, dynamic>) {
        final night = CalendarNight.fromJson(item);
        if (night != null) nights[night.date] = night;
      }
    }
    return CalendarInventory(
      nights: nights,
      listingVersion: json['listingVersion'],
      itemVersion: json['itemVersion'],
    );
  }

  final Map<DateTime, CalendarNight> nights;
  final Object? listingVersion;
  final Object? itemVersion;

  /// A night that was never opened can't be booked either, so it shows as
  /// blocked; unblocking opens it.
  AvailabilityStatus statusFor(DateTime date) =>
      nights[DateTime(date.year, date.month, date.day)]?.status ??
      AvailabilityStatus.blocked;
}
