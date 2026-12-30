import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:agroekoturizam/models/booking_follow_up.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'bloc_timing.dart';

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
    await Future<void>.delayed(blocStep);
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
    wait: blocWait,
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
    wait: blocWait,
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
    wait: blocWait,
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
    wait: blocWait,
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
    wait: blocWait,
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
    wait: blocWait,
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

  group('cancelling', () {
    Map<String, Object?> upcoming({String payment = 'Pending'}) => {
      ...booking('b1', 'Confirmed'),
      'version': 4,
      'paymentStatus': payment,
      'startUtc': '2099-01-10T14:00:00Z',
      'endUtc': '2099-01-12T11:00:00Z',
    };
    List<String> calls() => [
      for (final r in backend.requests) '${r.method} ${r.path}',
    ];

    blocTest<ProviderBookingsBloc, ProviderBookingsState>(
      'an unpaid booking is cancelled with the reason',
      build: () => blocWith({
        list: (200, ok([upcoming()])),
        '$list/b1/cancel': (200, ok(null)),
        '$list/b1': (200, ok(booking('b1', 'CancelledByProvider'))),
      }),
      act: (bloc) async {
        await load(bloc);
        bloc.add(const ProviderBookingCancelled('b1', reason: 'Поплава'));
      },
      wait: blocWait,
      verify: (bloc) {
        expect(calls().skip(1), ['POST $list/b1/cancel', 'GET $list/b1']);
        expect(backend.requests[1].data, {'reason': 'Поплава'});
        expect(bloc.state.byId('b1')?.status, ReservationStatus.cancelled);
        expect(bloc.state.notice?.kind, ProviderBookingNoticeKind.cancelled);
      },
    );

    blocTest<ProviderBookingsBloc, ProviderBookingsState>(
      'a paid one is cancelled with a refund and its version',
      build: () => blocWith({
        list: (200, ok([upcoming(payment: 'Paid')])),
        '$list/b1/cancel-confirmed': (200, ok(null)),
        '$list/b1': (200, ok(booking('b1', 'CancelledByProvider'))),
      }),
      act: (bloc) async {
        await load(bloc);
        bloc.add(const ProviderBookingCancelled('b1', reason: 'Болест'));
      },
      wait: blocWait,
      verify: (bloc) {
        expect(calls()[1], 'POST $list/b1/cancel-confirmed');
        expect(backend.requests[1].data, {
          'reason': 'Болест',
          'expectedVersion': 4,
        });
      },
    );

    blocTest<ProviderBookingsBloc, ProviderBookingsState>(
      'paid meanwhile: fetched again and cancelled with a refund',
      build: () => blocWith({
        list: (200, ok([upcoming()])),
        '$list/b1/cancel': (
          409,
          {
            'success': false,
            'errors': [
              {'code': 'BOOKING_PAID_CANCEL_REQUIRES_REFUND', 'message': 'x'},
            ],
          },
        ),
        '$list/b1': (200, ok({...upcoming(payment: 'Paid'), 'version': 5})),
        '$list/b1/cancel-confirmed': (200, ok(null)),
      }),
      act: (bloc) async {
        await load(bloc);
        bloc.add(const ProviderBookingCancelled('b1', reason: 'Болест'));
      },
      wait: blocWait,
      verify: (bloc) {
        expect(calls().skip(1), [
          'POST $list/b1/cancel',
          'GET $list/b1',
          'POST $list/b1/cancel-confirmed',
          'GET $list/b1',
        ]);
        expect((backend.requests[3].data as Map)['expectedVersion'], 5);
        expect(bloc.state.actionError, isNull);
      },
    );

    test('not once it has started, has an outcome or is a rural trip', () {
      final now = DateTime.now();
      BookingFollowUp? of(Map<String, Object?> json) =>
          Reservation.fromBookingJson(json)?.followUp;
      expect(of(upcoming())!.canCancelNow(now), isTrue);
      expect(of(upcoming(payment: 'Paid'))!.canCancel, isFalse);
      expect(
        of({
          ...upcoming(payment: 'Paid'),
          'startUtc': '2020-01-01T10:00:00Z',
        })!.canCancelNow(now),
        isFalse,
      );
      expect(
        of({...upcoming(), 'ruralTripBookingId': 't1'})!.canCancelNow(now),
        isFalse,
      );
      expect(
        of({
          ...upcoming(),
          'mode': 'Itemized',
          'items': [
            {'id': 'i1', 'outcome': 'Completed', 'arrivalDate': '2099-01-10'},
          ],
        })!.canCancelNow(now),
        isFalse,
      );
    });
  });

  group('answering reviews', () {
    Map<String, Object?> reviewed({Map<String, Object?>? reply}) => {
      ...booking('b1', 'Completed'),
      'mode': 'Itemized',
      'items': [
        {
          'id': 'i1',
          'kind': 'Accommodation',
          'arrivalDate': '2026-12-01',
          'departureDate': '2026-12-03',
          'outcome': 'Completed',
          'review': {
            'id': 'r1',
            'rating': 5,
            'reviewText': 'Прекрасно',
            'status': 'Approved',
            'isPublic': true,
          },
          'providerReply': ?reply,
        },
        {
          'id': 'i2',
          'kind': 'Accommodation',
          'arrivalDate': '2026-12-01',
          'departureDate': '2026-12-03',
          'outcome': 'Completed',
          'review': {'id': 'r2', 'rating': 2, 'status': 'PendingModeration'},
        },
      ],
    };

    test('only approved, public reviews of completed items are shown', () {
      final reviews = Reservation.fromBookingJson(
        reviewed(),
      )!.followUp!.reviews;
      expect(reviews.map((r) => r.id), ['r1']);
      expect(reviews.single.text, 'Прекрасно');
      expect(reviews.single.canReply, isTrue);
    });

    test('an answer can change only while it awaits moderation', () {
      GuestBookingReview of(String status) => Reservation.fromBookingJson(
        reviewed(reply: {'replyText': 'Фала', 'replyStatus': status}),
      )!.followUp!.reviews.single;
      expect(of('PendingModeration').canReply, isTrue);
      expect(of('Approved').canReply, isFalse);
      expect(of('Approved').replyText, 'Фала');
    });

    blocTest<ProviderBookingsBloc, ProviderBookingsState>(
      'a first answer is POSTed, a changed one PUT',
      build: () => blocWith({
        list: (
          200,
          ok([
            reviewed(),
            {
              ...reviewed(
                reply: {
                  'replyText': 'Фала',
                  'replyStatus': 'PendingModeration',
                },
              ),
              'id': 'b2',
            },
          ]),
        ),
        '/api/provider/reviews/r1/reply': (200, ok(null)),
        '$list/b1': (200, ok(reviewed())),
        '$list/b2': (200, ok(reviewed())),
      }),
      act: (bloc) async {
        await load(bloc);
        bloc.add(
          const ProviderReviewReplied(
            'b1',
            reviewId: 'r1',
            replyText: '  Ви благодариме!  ',
          ),
        );
        await Future<void>.delayed(blocStep);
        bloc.add(
          const ProviderReviewReplied(
            'b2',
            reviewId: 'r1',
            replyText: 'Фала многу',
          ),
        );
      },
      wait: blocWait,
      verify: (bloc) {
        final replies = backend.requests
            .where((r) => r.path.startsWith('/api/provider/reviews'))
            .toList();
        expect(replies.map((r) => r.method), ['POST', 'PUT']);
        expect(replies.first.data, {'replyText': 'Ви благодариме!'});
        expect(bloc.state.notice?.kind, ProviderBookingNoticeKind.replySent);
      },
    );
  });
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
