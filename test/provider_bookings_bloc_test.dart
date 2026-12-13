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

  Map<String, Object?> pastStay({String? outcome, Object? review}) => {
    'id': 'b9',
    'listingTitle': 'асдф',
    'status': outcome == null ? 'Confirmed' : 'Completed',
    'mode': 'Itemized',
    'version': outcome == null ? 4 : 5,
    'participantSnapshot': {'buyerDisplayName': 'Milica'},
    'items': [
      {
        'id': 'it1',
        'version': outcome == null ? 2 : 3,
        'kind': 'Accommodation',
        'arrivalDate': '2026-12-01',
        'departureDate': '2026-12-03',
        'endUtc': '2026-12-03T10:00:00Z',
        'outcome': outcome,
        'reviewDeadlineUtc': '2099-01-01T00:00:00Z',
        'providerGuestReview': review,
      },
    ],
  };

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    '"Заврши" records the item\'s outcome with both versions, then reloads it',
    build: () => blocWith({
      list: (200, ok([pastStay()])),
      '$list/b9/items/it1/outcome': (200, ok(null)),
      '$list/b9': (200, ok(pastStay(outcome: 'Completed'))),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(const ProviderBookingOutcomeRecorded('b9', completed: true));
    },
    wait: const Duration(milliseconds: 80),
    verify: (bloc) {
      final post = backend.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '$list/b9/items/it1/outcome');
      expect(post.data, {
        'outcome': 'Completed',
        'expectedVersion': 4,
        'expectedItemVersion': 2,
      });
      final booking = bloc.state.byId('b9')!;
      expect(booking.status, ReservationStatus.completed);
      expect(booking.followUp!.canRateGuest(DateTime.now()), isTrue);
      expect(bloc.state.busy, isEmpty);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'rating the guest posts it for the completed item and reports it sent',
    build: () => blocWith({
      list: (200, ok([pastStay(outcome: 'Completed')])),
      '$list/b9/items/it1/guest-review': (200, ok(null)),
      '$list/b9': (
        200,
        ok(pastStay(outcome: 'Completed', review: {'rating': 5})),
      ),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(
        const ProviderGuestReviewSubmitted('b9', rating: 5, reviewText: '  '),
      );
    },
    wait: const Duration(milliseconds: 80),
    verify: (bloc) {
      final post = backend.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '$list/b9/items/it1/guest-review');
      expect(post.data, {'rating': 5, 'reviewText': null});
      expect(bloc.state.guestReview.status, GuestReviewStatus.sent);
      expect(bloc.state.byId('b9')!.followUp!.guestRated, isTrue);
    },
  );

  blocTest<ProviderBookingsBloc, ProviderBookingsState>(
    'a refused rating is reported with the backend\'s error',
    build: () => blocWith({
      list: (200, ok([pastStay(outcome: 'Completed')])),
      '$list/b9/items/it1/guest-review': (
        400,
        {
          'success': false,
          'errors': [
            {'code': 'REVIEW_DEADLINE_PASSED', 'message': 'Too late'},
          ],
        },
      ),
    }),
    act: (bloc) async {
      await load(bloc);
      bloc.add(const ProviderGuestReviewSubmitted('b9', rating: 4));
    },
    wait: const Duration(milliseconds: 80),
    verify: (bloc) {
      expect(bloc.state.guestReview.status, GuestReviewStatus.failed);
      expect(bloc.state.guestReview.error, isNotNull);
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
