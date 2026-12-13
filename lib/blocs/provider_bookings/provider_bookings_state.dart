part of 'provider_bookings_bloc.dart';

enum ProviderBookingsStatus { initial, loading, loaded, failed }

/// A confirm/reject the backend refused.
final class ProviderBookingActionError {
  const ProviderBookingActionError(this.bookingId, this.error);

  final String bookingId;
  final ApiException error;
}

final class ProviderBookingsState {
  ProviderBookingsState({
    List<Reservation> bookings = const [],
    this.fetchedFor,
    this.status = ProviderBookingsStatus.initial,
    Set<String> busy = const {},
    this.actionError,
  }) : bookings = List.unmodifiable(bookings),
       busy = Set.unmodifiable(busy);

  final List<Reservation> bookings;

  /// The Provider account [bookings] belong to.
  final String? fetchedFor;
  final ProviderBookingsStatus status;

  /// Bookings with a confirm/reject on its way (their buttons are off).
  final Set<String> busy;

  /// The last refused confirm/reject, for the screen to say why.
  final ProviderBookingActionError? actionError;

  /// Bookings of the Provider [userId]; empty for any other account.
  List<Reservation> forProvider(String? userId) =>
      userId != null && userId == fetchedFor ? bookings : const [];

  Reservation? byId(String id) {
    for (final booking in bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  ProviderBookingsState copyWith({
    List<Reservation>? bookings,
    String? fetchedFor,
    ProviderBookingsStatus? status,
    Set<String>? busy,
    ProviderBookingActionError? actionError,
    bool clearError = false,
  }) => ProviderBookingsState(
    bookings: bookings ?? this.bookings,
    fetchedFor: fetchedFor ?? this.fetchedFor,
    status: status ?? this.status,
    busy: busy ?? this.busy,
    actionError: clearError ? null : actionError ?? this.actionError,
  );
}
