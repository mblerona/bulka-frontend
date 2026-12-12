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

/// The Tourist books one item of a backend listing from the Booking
/// Request screen: quoted, then booked (`POST /api/bookings/itemized`).
/// How it went is in [ReservationsState.create].
final class BookingCreateRequested extends ReservationsEvent {
  const BookingCreateRequested({
    required this.listingId,
    required this.listingSlug,
    required this.listingItemId,
    required this.userId,
    required this.arrivalDate,
    required this.departureDate,
    required this.guestCount,
  });

  final String listingId;

  /// For the quote (`/api/itemized-listings/{slug}/quote`).
  final String listingSlug;

  /// The accommodation item being booked (`PublicListing.bookableItem`).
  final String listingItemId;

  /// `AuthUser.id`: the new booking joins this account's bookings.
  final String userId;
  final DateTime arrivalDate;
  final DateTime departureDate;
  final int guestCount;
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
