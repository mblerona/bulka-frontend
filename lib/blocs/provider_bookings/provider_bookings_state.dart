part of 'provider_bookings_bloc.dart';

enum ProviderBookingsStatus { initial, loading, loaded, failed }

enum GuestReviewStatus { idle, sending, sent, failed }

/// The last guest rating sent from Rate Guest.
final class GuestReviewSubmission {
  const GuestReviewSubmission({
    this.bookingId,
    this.status = GuestReviewStatus.idle,
    this.error,
  });

  final String? bookingId;
  final GuestReviewStatus status;
  final ApiException? error;
}

enum ProviderBookingNoticeKind { cancelled, replySent }

/// Something done that the screen confirms (a new one each time).
final class ProviderBookingNotice {
  const ProviderBookingNotice(this.bookingId, this.kind);

  final String bookingId;
  final ProviderBookingNoticeKind kind;
}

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
    this.notice,
    this.guestReview = const GuestReviewSubmission(),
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

  /// The last cancel or review answer that went through.
  final ProviderBookingNotice? notice;

  final GuestReviewSubmission guestReview;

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
    ProviderBookingNotice? notice,
    GuestReviewSubmission? guestReview,
  }) => ProviderBookingsState(
    bookings: bookings ?? this.bookings,
    fetchedFor: fetchedFor ?? this.fetchedFor,
    status: status ?? this.status,
    busy: busy ?? this.busy,
    actionError: clearError ? null : actionError ?? this.actionError,
    notice: notice ?? this.notice,
    guestReview: guestReview ?? this.guestReview,
  );
}
