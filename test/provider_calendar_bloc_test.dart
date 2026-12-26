import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/provider_calendar/provider_calendar_bloc.dart';
import 'package:agroekoturizam/models/availability_status.dart';
import 'bloc_timing.dart';

/// Answers by "METHOD path" and records every request.
class _Backend implements HttpClientAdapter {
  _Backend(this.responses);

  final Map<String, (int, Object)> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) =
        responses['${options.method} ${options.path}'] ??
        (404, const {'success': false});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _ok(Object? data) => {'success': true, 'data': data};

const _listings = [
  {
    'id': 'l1',
    'slug': 'kuka',
    'status': 'Published',
    'translations': [
      {'languageCode': 'mk', 'title': 'Куќа'},
      {'languageCode': 'en', 'title': 'House'},
    ],
    'items': [
      {
        'id': 'ref',
        'kind': 'Accommodation',
        'isReference': true,
        'sortOrder': 0,
      },
      {
        'id': 'i2',
        'kind': 'Accommodation',
        'sortOrder': 2,
        'translations': [
          {'languageCode': 'mk', 'title': 'Соба 2'},
        ],
        'accommodation': {'occupancy': 'Private', 'guestCapacity': 4},
      },
      {
        'id': 'i1',
        'kind': 'Accommodation',
        'sortOrder': 1,
        'translations': [
          {'languageCode': 'mk', 'title': 'Соба 1'},
        ],
        'accommodation': {'occupancy': 'Shared', 'guestCapacity': 6},
      },
    ],
  },
  {'id': 'old', 'status': 'Archived', 'items': []},
];

Map<String, Object?> _inventory({required bool closed, int version = 1}) => {
  'listingVersion': version,
  'itemVersion': version * 10,
  'nights': [
    {
      'date': '2027-01-10',
      'capacity': 6,
      'remainingCapacity': 6,
      'isClosed': closed,
      'priceAmountOverride': 2500,
    },
    {
      'date': '2027-01-11',
      'capacity': 6,
      'remainingCapacity': 0,
      'confirmedQuantity': 6,
      'isClosed': false,
    },
  ],
};

void main() {
  late _Backend backend;
  const availability =
      '/api/provider/itemized-listings/l1/items/i1/availability';

  ProviderCalendarBloc blocWith(Map<String, (int, Object)> responses) {
    backend = _Backend(responses);
    return ProviderCalendarBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  blocTest<ProviderCalendarBloc, ProviderCalendarState>(
    'loads the listings and the first item\'s nights',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider/itemized-listings': (200, _ok(_listings)),
      'GET $availability': (200, _ok(_inventory(closed: false))),
    }),
    act: (bloc) =>
        bloc.add(const ProviderCalendarRequested(languageCode: 'en')),
    verify: (bloc) {
      final state = bloc.state;
      expect(state.listings.map((l) => l.id), ['l1']);
      expect(state.listing!.title, 'House');
      // Reference items left out, sorted by sortOrder.
      expect(state.listing!.items.map((i) => i.title), ['Соба 1', 'Соба 2']);
      expect(state.item!.defaultCapacity, 6);
      expect(state.listing!.items.last.defaultCapacity, 1);
      expect(
        state.statusFor(DateTime(2027, 1, 10)),
        AvailabilityStatus.available,
      );
      expect(
        state.statusFor(DateTime(2027, 1, 11)),
        AvailabilityStatus.occupied,
      );
      // Never opened: can't be booked.
      expect(
        state.statusFor(DateTime(2027, 1, 12)),
        AvailabilityStatus.blocked,
      );
    },
  );

  blocTest<ProviderCalendarBloc, ProviderCalendarState>(
    'blocking keeps the night\'s capacity and price and sends the versions',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider/itemized-listings': (200, _ok(_listings)),
      'GET $availability': (200, _ok(_inventory(closed: false))),
      'POST $availability/nights': (
        200,
        _ok(_inventory(closed: true, version: 2)),
      ),
    }),
    act: (bloc) async {
      bloc.add(const ProviderCalendarRequested(languageCode: 'mk'));
      await Future<void>.delayed(blocStep);
      bloc.add(
        ProviderCalendarNightsChanged(
          dates: {DateTime(2027, 1, 10)},
          close: true,
        ),
      );
    },
    verify: (bloc) {
      final post = backend.requests.lastWhere((r) => r.method == 'POST');
      expect(post.data, {
        'fromDate': '2027-01-10',
        'toDate': '2027-01-11',
        'capacity': 6,
        'priceAmountOverride': 2500,
        'isClosed': true,
        'isHidden': false,
        'hiddenCapacity': 0,
        'expectedVersion': 1,
        'expectedItemVersion': 10,
      });
      expect(bloc.state.write.status, ProviderCalendarWriteStatus.done);
      expect(
        bloc.state.statusFor(DateTime(2027, 1, 10)),
        AvailabilityStatus.blocked,
      );
    },
  );

  blocTest<ProviderCalendarBloc, ProviderCalendarState>(
    'unblocking a night that was never opened uses the item\'s capacity',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider/itemized-listings': (200, _ok(_listings)),
      'GET $availability': (200, _ok(_inventory(closed: false))),
      'POST $availability/nights': (
        409,
        {
          'success': false,
          'errors': [
            {'code': 'SOMETHING_NEW'},
          ],
        },
      ),
    }),
    act: (bloc) async {
      bloc.add(const ProviderCalendarRequested(languageCode: 'mk'));
      await Future<void>.delayed(blocStep);
      bloc.add(
        ProviderCalendarNightsChanged(
          dates: {DateTime(2027, 1, 20)},
          close: false,
        ),
      );
    },
    verify: (bloc) {
      final post = backend.requests.lastWhere((r) => r.method == 'POST');
      final body = post.data as Map<String, Object?>;
      expect(body['capacity'], 6);
      expect(body['isClosed'], isFalse);
      expect(body['priceAmountOverride'], isNull);
      expect(bloc.state.write.status, ProviderCalendarWriteStatus.failed);
      // Reloaded after the failure.
      expect(bloc.state.inventoryStatus, ProviderCalendarStatus.loaded);
    },
  );
}
