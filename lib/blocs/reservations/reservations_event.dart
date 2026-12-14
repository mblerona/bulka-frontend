part of 'reservations_bloc.dart';

sealed class ReservationsEvent {
  const ReservationsEvent();
}

/// A booking made on this device only (sample data and tests). The app's
/// Booking Request screen books on the backend ([BookingCreateRequested]).
final class ReservationRequested extends ReservationsEvent {
  const ReservationRequested({
    required this.listing,
    required this.guestId,
    required this.guestName,
    required this.startDate,
    required this.endDate,
    required this.guestCount,
  });

  final ProviderListing listing;

  /// The signed-in Tourist's `AuthUser.id` (null only for dev seed
  /// bookings made while signed out).
  final String? guestId;
  final String guestName;
  final DateTime startDate;
  final DateTime endDate;
  final int guestCount;
}

/// The Tourist books [selection] from Booking Request
/// (`POST /api/bookings/itemized`), at the quote they saw. How it went is
/// in [ReservationsState.create].
final class BookingCreateRequested extends ReservationsEvent {
  const BookingCreateRequested({
    required this.listingId,
    required this.selection,
    required this.quoteFingerprint,
    required this.idempotencyKey,
    required this.userId,
  });

  final String listingId;
  final BookingSelection selection;

  /// The `quoteFingerprint` of the quote shown to the guest.
  final String quoteFingerprint;

  /// Sent as the `Idempotency-Key` header, so a repeated request (e.g. a
  /// retry after a lost response) can't book twice. The same key for the
  /// same quote; a new one for a new quote (the fingerprint is part of the
  /// request, and reusing a key with other data is
  /// `BOOKING_IDEMPOTENCY_CONFLICT`).
  final String idempotencyKey;

  /// `AuthUser.id`: the new booking joins this account's bookings.
  final String userId;
}

/// My Reservations loads the signed-in Tourist's bookings
/// (`GET /api/bookings`).
final class MyBookingsRequested extends ReservationsEvent {
  const MyBookingsRequested(this.userId);

  /// `AuthUser.id`: the bookings are kept for this account only.
  final String userId;
}

/// A booking that isn't loaded yet is opened (`GET /api/bookings/{id}`),
/// e.g. from a notification.
final class BookingDetailsRequested extends ReservationsEvent {
  const BookingDetailsRequested(this.bookingId, {required this.userId});

  final String bookingId;
  final String userId;
}

/// The Tourist cancels their backend booking
/// (`POST /api/bookings/{id}/cancel`).
final class BookingCancelRequested extends ReservationsEvent {
  const BookingCancelRequested(
    this.bookingId, {
    required this.userId,
    this.reason,
  });

  final String bookingId;
  final String userId;

  /// Optional; sent as null when empty.
  final String? reason;
}

/// Leave Review's "Испрати рецензија" for a backend booking: reviews each
/// item that can still be reviewed (`POST /api/bookings/{id}/items/
/// {itemId}/review`), or the whole booking if it isn't itemized
/// (`POST /api/bookings/{id}/review`). How it went is in
/// [ReservationsState.review].
final class BookingReviewSubmitted extends ReservationsEvent {
  const BookingReviewSubmitted(
    this.bookingId, {
    required this.userId,
    required this.rating,
    this.reviewText,
  });

  final String bookingId;
  final String userId;

  /// 1–5.
  final int rating;

  /// Sent as null when empty.
  final String? reviewText;
}

/// The Provider accepts a pending request.
final class ReservationAccepted extends ReservationsEvent {
  const ReservationAccepted(this.reservationId);

  final String reservationId;
}

/// The Provider rejects a pending request.
final class ReservationRejected extends ReservationsEvent {
  const ReservationRejected(this.reservationId);

  final String reservationId;
}
