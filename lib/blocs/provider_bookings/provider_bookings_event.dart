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

/// "Заврши" (the guest came: [completed]) or "Не се појави" on a confirmed
/// booking whose time has passed. Records it for every item still without
/// an outcome, or for the whole booking if it isn't itemized.
final class ProviderBookingOutcomeRecorded extends ProviderBookingsEvent {
  const ProviderBookingOutcomeRecorded(
    this.bookingId, {
    required this.completed,
  });

  final String bookingId;
  final bool completed;
}

/// Rate Guest's "Зачувај оценка" for a backend booking.
final class ProviderGuestReviewSubmitted extends ProviderBookingsEvent {
  const ProviderGuestReviewSubmitted(
    this.bookingId, {
    required this.rating,
    this.reviewText,
  });

  final String bookingId;

  /// 1–5.
  final int rating;
  final String? reviewText;
}

/// "Откажи резервација" on a booking the host can still cancel (see
/// `BookingFollowUp.canCancelNow`), with the reason the guest will see.
final class ProviderBookingCancelled extends ProviderBookingsEvent {
  const ProviderBookingCancelled(this.bookingId, {required this.reason});

  final String bookingId;
  final String reason;
}

/// The host's answer to the guest's review [reviewId] of [bookingId]: a
/// new one, or a change to one still waiting for moderation.
final class ProviderReviewReplied extends ProviderBookingsEvent {
  const ProviderReviewReplied(
    this.bookingId, {
    required this.reviewId,
    required this.replyText,
  });

  final String bookingId;
  final String reviewId;
  final String replyText;
}
