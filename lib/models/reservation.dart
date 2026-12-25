import 'package:flutter/material.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/models/booking_follow_up.dart';

/// A reservation's lifecycle state. [label]/[pillTextColor] centralize the
/// Figma status styling here instead of scattering raw status strings or
/// color-picking logic across the widgets that render a reservation —
/// same convention as `TicketStatus`.
enum ReservationStatus {
  pending,
  accepted,
  rejected,
  completed,
  cancelled;

  /// A backend booking status (`BookingDetailDto.status`), or null for one
  /// the app doesn't know. Swagger doesn't list the values, so this goes by
  /// the words in them; no-shows and expired requests count as cancelled.
  static ReservationStatus? fromApi(String? value) {
    final v = (value ?? '').toLowerCase();
    if (v.contains('cancel') ||
        v.contains('expire') ||
        v.contains('noshow') ||
        v.contains('no_show')) {
      return ReservationStatus.cancelled;
    }
    if (v.contains('reject') || v.contains('declin')) {
      return ReservationStatus.rejected;
    }
    // 'MixedOutcome': some items completed, some no-shows.
    if (v.contains('complete') || v.contains('mixed')) {
      return ReservationStatus.completed;
    }
    // Before 'confirm': e.g. 'PendingProviderConfirmation' isn't confirmed.
    if (v.contains('pending') || v.contains('request') || v.contains('await')) {
      return ReservationStatus.pending;
    }
    if (v.contains('confirm') ||
        v.contains('accept') ||
        v.contains('approve')) {
      return ReservationStatus.accepted;
    }
    return null;
  }

  String get label {
    switch (this) {
      case ReservationStatus.pending:
        return AppStrings.reservationStatusPending;
      case ReservationStatus.accepted:
        return AppStrings.reservationStatusAccepted;
      case ReservationStatus.rejected:
        return AppStrings.reservationStatusRejected;
      case ReservationStatus.completed:
        return AppStrings.reservationStatusCompleted;
      case ReservationStatus.cancelled:
        return AppStrings.reservationStatusCancelled;
    }
  }

  /// The Tourist-facing label — identical to [label] except `accepted`,
  /// which Figma's My Reservations screen shows as "ПОТВРДЕНА" ("confirmed",
  /// the guest's perspective) rather than [label]'s "ПРИФАТЕНА" ("accepted",
  /// the Provider Dashboard's own perspective on the exact same status).
  String get touristLabel => this == ReservationStatus.accepted
      ? AppStrings.reservationStatusAcceptedTourist
      : label;

  Color get pillTextColor {
    switch (this) {
      case ReservationStatus.pending:
        // Figma's "agro-gold-600" (#D1BFA7) — same hex already defined as
        // AppColors.agroGold100.
        return AppColors.agroGold100;
      case ReservationStatus.accepted:
        return AppColors.agroGreen700;
      case ReservationStatus.rejected:
      case ReservationStatus.cancelled:
        return AppColors.settingsDangerColor;
      case ReservationStatus.completed:
        return AppColors.agroInk500;
    }
  }
}

/// A guest's reservation against one of a provider's listings. Shaped to
/// map directly onto a future reservations API response so the mock data
/// in `ReservationsBloc` can be swapped for real fetched records
/// without changing this model or anything that reads it.
///
/// `listingId` — added alongside the Tourist booking flow, which is the
/// first place a `Reservation` is ever created directly from a real
/// `ProviderListing` in hand. Nullable/optional: older mock reservations
/// (and anything a future backend response might omit) still work with
/// only `listingName`, which remains the field every existing screen
/// (Provider Dashboard, `AvailabilityState.statusFor`) actually reads — this
/// doesn't replace that, just finally gives new reservations a proper
/// foreign key for when something needs one.
///
/// `bookingReference`/`nightlyPriceAtBooking`/`serviceFee`/`totalAmount`
/// are a price/reference *snapshot* taken at booking time — deliberately
/// separate from `id` (`bookingReference` is the human-readable display
/// value shown in the UI; `id` stays the internal domain identity) and
/// deliberately not re-derived from the listing's *current* price later,
/// so a provider editing a listing's price after the fact can never
/// retroactively change what an already-confirmed reservation shows.
/// `numberOfNights` isn't stored — it's trivially `endDate.difference(
/// startDate).inDays` and storing it would risk drifting from the dates.
class Reservation {
  const Reservation({
    required this.id,
    required this.guestName,
    required this.listingName,
    required this.startDate,
    required this.endDate,
    required this.guestCount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.listingId,
    this.guestId,
    this.bookingReference,
    this.nightlyPriceAtBooking,
    this.serviceFee,
    this.totalAmount,
    this.listingLocation,
    this.providerName,
    this.startTime,
    this.endTime,
    this.canSelfCancel = false,
    this.cancelDeadline,
    this.followUp,
    this.chatConversationId,
  });

  /// One booking from `GET /api/bookings` or `/api/bookings/{id}`
  /// (`BookingDetailDto`). Null if it has no id or dates, or a status the
  /// app doesn't know (printed in debug builds, so it can be added).
  ///
  /// Prices: the backend sends the total; for a stay, the nightly price is
  /// that total spread over the nights, with no separate service fee.
  /// [bookingReference] is the id's first block: the backend has no
  /// separate reference number.
  static Reservation? fromBookingJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final status = ReservationStatus.fromApi(json['status'] as String?);
    if (status == null) {
      debugPrint('[API] Booking $id has an unknown status: ${json['status']}');
      return null;
    }

    final items = [
      for (final item in (json['items'] as List?) ?? const [])
        if (item is Map<String, dynamic>) item,
    ];
    final starts = [
      _date(json['startUtc']),
      for (final item in items) ...[
        _date(item['arrivalDate']),
        _date(item['startUtc']),
      ],
    ].whereType<DateTime>().toList()..sort();
    final ends = [
      _date(json['endUtc']),
      for (final item in items) ...[
        _date(item['departureDate']),
        _date(item['endUtc']),
      ],
    ].whereType<DateTime>().toList()..sort();
    if (starts.isEmpty) {
      debugPrint('[API] Booking $id has no dates');
      return null;
    }
    final start = starts.first;
    final end = ends.isEmpty ? start : ends.last;

    // A stay is booked by nights (dates only); anything else, e.g. an
    // experience, has a time slot.
    final isStay = items.isEmpty
        ? end.isAfter(start)
        : items.any(
            (item) =>
                item['arrivalDate'] != null ||
                '${item['kind']}'.toLowerCase().contains('accommodation'),
          );
    final slotStarts = isStay
        ? const <DateTime>[]
        : ([
            _time(json['startUtc']),
            for (final item in items) _time(item['startUtc']),
          ].whereType<DateTime>().toList()..sort());
    final slotEnds = isStay
        ? const <DateTime>[]
        : ([
            _time(json['endUtc']),
            for (final item in items) _time(item['endUtc']),
          ].whereType<DateTime>().toList()..sort());
    final startTime = slotStarts.isEmpty ? null : slotStarts.first;
    final endTime = slotEnds.isEmpty || startTime == null
        ? null
        : slotEnds.last.isAfter(startTime)
        ? slotEnds.last
        : null;

    final participants =
        (json['participantCount'] as num?)?.toInt() ??
        items.fold<int>(
          0,
          (sum, item) =>
              sum + ((item['participantCount'] as num?)?.toInt() ?? 0),
        );
    final total = (json['priceAmountSnapshot'] as num?)?.toDouble();
    final nights = end.difference(start).inDays;
    final created = _date(json['createdAtUtc']) ?? start;

    // A Provider's booking (`/api/provider/bookings`) says who the guest is.
    final participant = json['participantSnapshot'];
    final guestName = participant is Map<String, dynamic>
        ? (participant['buyerDisplayName'] as String?)?.trim()
        : null;

    return Reservation(
      id: id,
      guestId: json['buyerUserId'] as String?,
      guestName: guestName ?? '',
      listingName: (json['listingTitle'] as String?)?.trim() ?? '',
      listingId: json['listingId'] as String?,
      startDate: start,
      endDate: end,
      guestCount: participants > 0 ? participants : 1,
      status: status,
      createdAt: created,
      updatedAt: created,
      bookingReference: id.split('-').first.toUpperCase(),
      nightlyPriceAtBooking: total == null
          ? null
          : nights > 0
          ? total / nights
          : total,
      serviceFee: total == null ? null : 0,
      totalAmount: total,
      listingLocation: (json['addressLine'] as String?)?.trim() ?? '',
      providerName: json['providerBusinessName'] as String?,
      startTime: startTime,
      endTime: endTime,
      canSelfCancel: json['canSelfCancel'] == true,
      cancelDeadline: _time(json['selfCancellationDeadlineUtc']),
      followUp: BookingFollowUp.fromJson(json),
      chatConversationId: _nonEmpty(json['chatConversationId']),
    );
  }

  static String? _nonEmpty(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  /// A UTC timestamp in local time, keeping the time of day.
  static DateTime? _time(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value)?.toLocal();
  }

  /// A UTC timestamp or a plain date, as a local calendar date.
  static DateTime? _date(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return null;
    final local = parsed.isUtc ? parsed.toLocal() : parsed;
    return DateTime(local.year, local.month, local.day);
  }

  final String id;
  final String guestName;
  final String listingName;
  final DateTime startDate;
  final DateTime endDate;
  final int guestCount;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? listingId;

  /// The booking Tourist's account id (`AuthUser.id`) — what My
  /// Reservations matches on. [guestName] is only for display (the
  /// Provider's side). Null for the Provider-side sample reservations,
  /// which belong to no signed-in account.
  final String? guestId;
  final String? bookingReference;
  final double? nightlyPriceAtBooking;
  final double? serviceFee;
  final double? totalAmount;

  /// Only for backend bookings (`addressLine`): shown when the listing
  /// itself isn't loaded. Never null for them, even if empty.
  final String? listingLocation;
  final String? providerName;

  /// The booked time slot, for a booking that isn't a stay (e.g. an
  /// experience); null for stays, which are booked by nights. [endTime] is
  /// null when the backend sends no end.
  final DateTime? startTime;
  final DateTime? endTime;
  bool get isTimed => startTime != null;

  /// Whether the Tourist may cancel it themselves (`canSelfCancel`), and
  /// until when (null: no deadline given).
  final bool canSelfCancel;
  final DateTime? cancelDeadline;

  /// For a backend booking: the host's outcomes to record, whether the
  /// guest can be rated, and whether the Tourist can review it. Null for
  /// local reservations.
  final BookingFollowUp? followUp;

  /// The booking's conversation, once one was started (backend bookings).
  final String? chatConversationId;

  /// The guest and the host can message each other about it: a confirmed
  /// backend booking (the website's rule; the backend refuses otherwise).
  bool get canChat => isFromBackend && status == ReservationStatus.accepted;

  /// From `/api/bookings`, not made in the app.
  bool get isFromBackend => listingLocation != null;

  Reservation copyWith({
    ReservationStatus? status,
    DateTime? updatedAt,
    bool? canSelfCancel,
  }) {
    return Reservation(
      id: id,
      guestName: guestName,
      listingName: listingName,
      startDate: startDate,
      endDate: endDate,
      guestCount: guestCount,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      listingId: listingId,
      guestId: guestId,
      bookingReference: bookingReference,
      nightlyPriceAtBooking: nightlyPriceAtBooking,
      serviceFee: serviceFee,
      totalAmount: totalAmount,
      listingLocation: listingLocation,
      providerName: providerName,
      startTime: startTime,
      endTime: endTime,
      canSelfCancel: canSelfCancel ?? this.canSelfCancel,
      cancelDeadline: cancelDeadline,
      followUp: followUp,
      chatConversationId: chatConversationId,
    );
  }
}
