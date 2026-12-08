part of 'reservations_bloc.dart';

sealed class ReservationsEvent {
  const ReservationsEvent();
}

/// A Tourist books [listing] from the Booking Request screen.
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
