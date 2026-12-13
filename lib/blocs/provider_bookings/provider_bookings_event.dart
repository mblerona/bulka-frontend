part of 'provider_bookings_bloc.dart';

sealed class ProviderBookingsEvent {
  const ProviderBookingsEvent();
}

/// Loads the bookings of the Provider with account id [userId], each time
/// the Dashboard opens.
final class ProviderBookingsRequested extends ProviderBookingsEvent {
  const ProviderBookingsRequested(this.userId);

  final String userId;
}

/// "Прифати" on a pending booking.
final class ProviderBookingConfirmed extends ProviderBookingsEvent {
  const ProviderBookingConfirmed(this.bookingId);

  final String bookingId;
}

/// "Одбиј" on a pending booking. The Dashboard has no field for a reason
/// (Figma), so it's null.
final class ProviderBookingRejected extends ProviderBookingsEvent {
  const ProviderBookingRejected(this.bookingId, {this.reason});

  final String bookingId;
  final String? reason;
}
