import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/core/network/auth_interceptor.dart';
import 'package:agroekoturizam/models/booking_quote.dart';

part 'booking_quote_event.dart';
part 'booking_quote_state.dart';

/// The quote Booking Request shows before the guest books
/// (`POST /api/itemized-listings/{slug}/quote`, public). Only the latest
/// selection's quote is kept; an older answer that arrives late is ignored.
class BookingQuoteBloc extends Bloc<BookingQuoteEvent, BookingQuoteState> {
  BookingQuoteBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const BookingQuoteState()) {
    on<BookingQuoteRequested>(_onRequested);
    on<BookingQuoteCleared>((event, emit) => emit(const BookingQuoteState()));
  }

  final Dio _dio;
  int _latestRequest = 0;

  Future<void> _onRequested(
    BookingQuoteRequested event,
    Emitter<BookingQuoteState> emit,
  ) async {
    final request = ++_latestRequest;
    final selection = event.selection;
    emit(
      BookingQuoteState(
        selection: selection,
        status: BookingQuoteStatus.loading,
      ),
    );
    try {
      final quote = await _fetch(selection);
      if (request != _latestRequest) return;
      emit(
        BookingQuoteState(
          selection: selection,
          status: BookingQuoteStatus.loaded,
          quote: quote,
        ),
      );
    } on ApiException catch (e) {
      if (request != _latestRequest) return;
      emit(
        BookingQuoteState(
          selection: selection,
          status: BookingQuoteStatus.failed,
          error: e,
        ),
      );
    }
  }

  Future<BookingQuote> _fetch(BookingSelection selection) async {
    final Response<Object?> response;
    try {
      response = await _dio.post<Object?>(
        '/api/itemized-listings/'
        '${Uri.encodeComponent(selection.listingSlug)}/quote',
        data: {
          'selections': [selection.toJson()],
          'couponCode': null,
        },
        options: Options(extra: {skipAuth: true}),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    final data = envelope.data;
    final quote = data is Map<String, dynamic>
        ? BookingQuote.fromJson(data)
        : null;
    if (quote == null) throw const ApiException(kind: ApiErrorKind.unknown);
    return quote;
  }
}
