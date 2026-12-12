import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/listing_availability/listing_availability_bloc.dart';

void main() {
  const path = '/api/itemized-listings/farm/availability';

  ListingAvailabilityBloc blocAnswering(int status, Object body) =>
      ListingAvailabilityBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _Answer(path, status, body),
      );

  Map<String, Object?> night(String itemId, String date, int remaining) => {
    'id': 'n-$date',
    'listingItemId': itemId,
    'date': date,
    'remainingCapacity': remaining,
    'priceAmountOverride': null,
  };

  blocTest<ListingAvailabilityBloc, ListingAvailabilityState>(
    'keeps the item\'s nights that still have room',
    build: () => blocAnswering(200, {
      'success': true,
      'data': {
        'listingId': 'l1',
        'nights': [
          night('room', '2027-01-10', 1),
          night('room', '2027-01-11', 0),
          night('room', '2027-01-12', 2),
          night('other-room', '2027-01-13', 1),
          {'listingItemId': 'room'},
        ],
        'slots': [],
      },
    }),
    act: (bloc) => bloc.add(const ListingAvailabilityRequested('farm')),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.statusFor('farm'), ListingAvailabilityStatus.loaded);
      expect(bloc.state.openNightsFor('farm', 'room'), {
        DateTime(2027, 1, 10),
        DateTime(2027, 1, 12),
      });
      expect(bloc.state.openNightsFor('farm', 'other-room'), {
        DateTime(2027, 1, 13),
      });
      expect(bloc.state.openNightsFor('farm', 'missing'), isEmpty);
    },
  );

  blocTest<ListingAvailabilityBloc, ListingAvailabilityState>(
    'a failed request leaves no nights (so any dates can be picked)',
    build: () => blocAnswering(500, const {}),
    act: (bloc) => bloc.add(const ListingAvailabilityRequested('farm')),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.statusFor('farm'), ListingAvailabilityStatus.failed);
      expect(bloc.state.openNightsFor('farm', 'room'), isNull);
    },
  );
}

/// Answers [path] with [status] and [body]; anything else gets a 404.
class _Answer implements HttpClientAdapter {
  _Answer(this.path, this.status, this.body);

  final String path;
  final int status;
  final Object body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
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
