import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/booking_quote/booking_quote_bloc.dart';
import 'package:bulka_frontend/models/booking_quote.dart';

void main() {
  const path = '/api/itemized-listings/asdf/quote';
  final selection = BookingSelection(
    listingSlug: 'asdf',
    listingItemId: 'room',
    arrivalDate: DateTime(2026, 12, 20),
    departureDate: DateTime(2026, 12, 22),
    guestCount: 1,
  );

  // Trimmed from a real response (dev backend, 2026-12-12).
  const realQuote = {
    'success': true,
    'data': {
      'listingId': '56d9fdcd-1b07-902a-6456-49331e025a38',
      'currencyCode': 'MKD',
      'lines': [
        {
          'listingItemId': 'room',
          'kind': 'Accommodation',
          'nightCount': 2,
          'totalAmount': 2000.0,
          'charges': [
            {
              'date': '2026-12-20',
              'unitPriceAmount': 1000.0,
              'totalAmount': 1000.0,
            },
            {
              'date': '2026-12-21',
              'unitPriceAmount': 1000.0,
              'totalAmount': 1000.0,
            },
          ],
        },
      ],
      'totalAmount': 2000.0,
      'cancellationPolicy': {
        'translations': [
          {
            'languageCode': 'en',
            'name': 'Cancellation before the start',
            'description': null,
          },
          {
            'languageCode': 'mk',
            'name': 'Откажување до почетокот',
            'description': null,
          },
        ],
        'refundTiers': [
          {'minimumHoursBeforeStart': 0, 'refundPercentage': 100},
        ],
      },
      'quoteFingerprint':
          'FEB40948E67338F48CD9C6283ECFCC2C86810F17FA60ED3D7DC8E5FDB11CFB45',
      'couponCode': null,
      'discountAmount': null,
      'payableAmount': null,
    },
  };

  late _Answer adapter;
  BookingQuoteBloc blocAnswering(int status, Object body) {
    adapter = _Answer(path, status, body);
    return BookingQuoteBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = adapter,
    );
  }

  blocTest<BookingQuoteBloc, BookingQuoteState>(
    'posts the selection and reads the price, nights and cancellation terms',
    build: () => blocAnswering(200, realQuote),
    act: (bloc) => bloc.add(BookingQuoteRequested(selection)),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.data, {
        'selections': [selection.toJson()],
        'couponCode': null,
      });
      final quote = bloc.state.quoteFor(selection)!;
      expect(quote.fingerprint, hasLength(64));
      expect(quote.total, 2000);
      expect(quote.nights.map((n) => n.date), [
        DateTime(2026, 12, 20),
        DateTime(2026, 12, 21),
      ]);
      expect(quote.hasOneNightlyPrice, isTrue);
      final policy = quote.cancellation!;
      expect(policy.nameIn('mk'), 'Откажување до почетокот');
      expect(policy.nameIn('sq'), 'Cancellation before the start');
      expect(policy.refundTiers.single.percentage, 100);
    },
  );

  blocTest<BookingQuoteBloc, BookingQuoteState>(
    'a quote is only used for its own selection',
    build: () => blocAnswering(200, realQuote),
    act: (bloc) => bloc.add(BookingQuoteRequested(selection)),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      final otherGuests = BookingSelection(
        listingSlug: 'asdf',
        listingItemId: 'room',
        arrivalDate: DateTime(2026, 12, 20),
        departureDate: DateTime(2026, 12, 22),
        guestCount: 2,
      );
      expect(bloc.state.quoteFor(selection), isNotNull);
      expect(bloc.state.quoteFor(otherGuests), isNull);
      expect(bloc.state.quoteFor(null), isNull);
    },
  );

  blocTest<BookingQuoteBloc, BookingQuoteState>(
    'closed nights fail with the "dates not available" error',
    build: () => blocAnswering(409, {
      'success': false,
      'errors': [
        {'code': 'BOOKING_CAPACITY_EXCEEDED', 'field': 'selections'},
      ],
    }),
    act: (bloc) => bloc.add(BookingQuoteRequested(selection)),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.status, BookingQuoteStatus.failed);
      expect(bloc.state.quoteFor(selection), isNull);
      expect(
        bloc.state.error?.hasErrorCode('BOOKING_CAPACITY_EXCEEDED'),
        isTrue,
      );
    },
  );

  test('different nightly prices are listed night by night', () {
    final quote = BookingQuote.fromJson({
      'quoteFingerprint': 'FP',
      'totalAmount': 2500,
      'lines': [
        {
          'charges': [
            {'date': '2027-01-01', 'totalAmount': 1000},
            {'date': '2027-01-02', 'totalAmount': 1500},
          ],
        },
      ],
    })!;
    expect(quote.hasOneNightlyPrice, isFalse);
    expect(quote.cancellation, isNull);
  });

  test('a response without a fingerprint can\'t be booked', () {
    expect(BookingQuote.fromJson({'totalAmount': 2000}), isNull);
  });
}

/// Answers [path] with [status] and [body]; anything else gets a 404.
class _Answer implements HttpClientAdapter {
  _Answer(this.path, this.status, this.body);

  final String path;
  final int status;
  final Object body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final match = options.path == path;
    return ResponseBody.fromString(
      jsonEncode(match ? body : const {'success': false}),
      match ? status : 404,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
