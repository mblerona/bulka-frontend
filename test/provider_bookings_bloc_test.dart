import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:bulka_frontend/models/reservation.dart';

void main() {
  Map<String, Object?> booking(String id, String status) => {
    'id': id,
    'listingTitle': 'асдф',
    'status': status,
    'participantSnapshot': {'buyerDisplayName': 'Milica'},
    'priceAmountSnapshot': 2000,
    'items': [
      {
        'kind': 'Accommodation',
        'arrivalDate': '2027-01-10',
        'departureDate': '2027-01-12',
        'participantCount': 1,
      },
    ],
  };
  Map<String, Object?> ok(Object? data) => {
    'success': true,
    'data': data,
    'errors': <Object>[],
  };
  const list = '/api/provider/bookings';

  late _Backend backend;
  ProviderBookingsBloc blocWith(Map<String, (int, Object)> answers) {
    backend = _Backend(answers);
    return ProviderBookingsBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  Future<void> load(ProviderBookingsBloc bloc) async {
    bloc.add(const ProviderBookingsRequested('host'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'loads the Provider\'s bookings with the guest\'s name',
    build: () => blocWith({
      list: (200, ok([booking('b1', 'Pending'), booking('b2', 'Confirmed')])),
    }),
    act: load,
    verify: (bloc) {
      final bookings = bloc.state.forProvider('host');
      expect(bookings.map((b) => b.status), [
        ReservationStatus.pending,
        ReservationStatus.accepted,
      ]);
      expect(bookings.first.guestName, 'Milica');
      expect(bloc.state.forProvider('someone-else'), isEmpty);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'confirming uses the backend\'s copy of the booking',
    build: () => blocWith({
      list: (200, ok([booking('b1', 'Pending')])),
      '$list/b1/confirm': (200, ok(booking('b1', 'Confirmed'))),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(const ProviderBookingConfirmed('b1'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      final post = backend.requests.last;
      expect(post.method, 'POST');
      expect(post.path, '$list/b1/confirm');
      expect(bloc.state.byId('b1')?.status, ReservationStatus.accepted);
      expect(bloc.state.busy, isEmpty);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'rejecting sends the reason; without a booking back it\'s marked rejected',
    build: () => blocWith({
      list: (200, ok([booking('b1', 'Pending')])),
      '$list/b1/reject': (200, ok(null)),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(const ProviderBookingRejected('b1', reason: 'Full that week'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(backend.requests.last.data, {'reason': 'Full that week'});
      expect(bloc.state.byId('b1')?.status, ReservationStatus.rejected);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'a refused confirm keeps the booking pending and says why',
    build: () => blocWith({
      list: (200, ok([booking('b1', 'Pending')])),
      '$list/b1/confirm': (
        409,
        {
          'success': false,
          'errors': [
            {'code': 'BOOKING_INVALID_STATUS', 'message': 'No'},
          ],
        },
      ),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(const ProviderBookingConfirmed('b1'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.byId('b1')?.status, ReservationStatus.pending);
      expect(bloc.state.actionError?.bookingId, 'b1');
      expect(bloc.state.busy, isEmpty);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'a failed load says so',
    build: () => blocWith({list: (500, const {})}),
    act: load,
    verify: (bloc) {
      expect(bloc.state.status, ProviderBookingsStatus.failed);
    },
  );
}

class _Backend implements HttpClientAdapter {
  _Backend(this.answers);

  final Map<String, (int, Object)> answers;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = answers[options.path] ?? (404, const {});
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
