part of 'booking_quote_bloc.dart';

enum BookingQuoteStatus { idle, loading, loaded, failed }

final class BookingQuoteState {
  const BookingQuoteState({
    this.selection,
    this.status = BookingQuoteStatus.idle,
    this.quote,
    this.error,
  });

  /// What the quote is for. A screen only uses it if this is its own
  /// selection.
  final BookingSelection? selection;
  final BookingQuoteStatus status;
  final BookingQuote? quote;

  /// Why it failed, in the app's language (e.g. the nights aren't open).
  final ApiException? error;

  /// The loaded quote, if it's for [current].
  BookingQuote? quoteFor(BookingSelection? current) =>
      current != null &&
          current == selection &&
          status == BookingQuoteStatus.loaded
      ? quote
      : null;
}
