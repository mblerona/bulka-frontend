part of 'booking_quote_bloc.dart';

sealed class BookingQuoteEvent {
  const BookingQuoteEvent();
}

/// Booking Request has a complete selection (dates and guests), or the
/// price changed and a new quote is needed.
final class BookingQuoteRequested extends BookingQuoteEvent {
  const BookingQuoteRequested(this.selection);

  final BookingSelection selection;
}

/// The selection is no longer complete (e.g. the dates aren't valid).
final class BookingQuoteCleared extends BookingQuoteEvent {
  const BookingQuoteCleared();
}
