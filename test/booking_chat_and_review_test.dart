import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/chat/chat_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:bulka_frontend/models/reservation.dart';
import 'bloc_timing.dart';

Map<String, Object?> ok(Object? data) => {
  'success': true,
  'data': data,
  'errors': <Object>[],
};

Map<String, Object?> refused(String code) => {
  'success': false,
  'data': null,
  'errors': [
    {'code': code, 'message': 'Refused.'},
  ],
};

Dio _dioWith(_Backend backend) =>
    Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = backend;

void main() {
  group('starting a conversation from a booking', () {
    late _Backend backend;
    ChatBloc blocWith(Map<String, (int, Object)> answers) {
      backend = _Backend(answers);
      return ChatBloc(dio: _dioWith(backend));
    }

    blocTest<ChatBloc, ChatState>(
      'the Tourist posts to /api/bookings/{id}/chat and gets the conversation',
      build: () => blocWith({
        'POST /api/bookings/b1/chat': (200, ok({'id': 'conv-9'})),
      }),
      act: (bloc) => bloc.add(
        const ChatBookingConversationStartRequested('b1', asProvider: false),
      ),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.start.status, ChatStartStatus.started);
        expect(bloc.state.start.bookingId, 'b1');
        expect(bloc.state.start.conversationId, 'conv-9');
        expect(backend.requests.single.data, {'initialMessage': null});
      },
    );

    blocTest<ChatBloc, ChatState>(
      'the host posts to /api/provider/bookings/{id}/chat',
      build: () => blocWith({
        'POST /api/provider/bookings/b1/chat': (200, ok({'id': 'conv-9'})),
      }),
      act: (bloc) => bloc.add(
        const ChatBookingConversationStartRequested('b1', asProvider: true),
      ),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.start.status, ChatStartStatus.started);
        expect(bloc.state.start.conversationId, 'conv-9');
      },
    );

    blocTest<ChatBloc, ChatState>(
      'a refusal keeps the backend\'s reason',
      build: () => blocWith({
        'POST /api/chat/conversations': (
          400,
          refused('CHAT_CONFIRMED_BOOKING_REQUIRED'),
        ),
      }),
      act: (bloc) => bloc.add(const ChatConversationStartRequested('p1')),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.start.status, ChatStartStatus.failed);
        expect(bloc.state.start.providerProfileId, 'p1');
        expect(
          bloc.state.start.error?.hasErrorCode(
            'CHAT_CONFIRMED_BOOKING_REQUIRED',
          ),
          isTrue,
        );
      },
    );
  });

  test('a booking keeps its conversation and can be chatted about once '
      'confirmed', () {
    final confirmed = Reservation.fromBookingJson(
      booking('b1', 'Confirmed', chat: 'conv-1'),
    )!;
    expect(confirmed.chatConversationId, 'conv-1');
    expect(confirmed.canChat, isTrue);
    final pending = Reservation.fromBookingJson(booking('b2', 'Pending'))!;
    expect(pending.chatConversationId, isNull);
    expect(pending.canChat, isFalse);
  });

  group('the Tourist reviews a backend booking', () {
    late _Backend backend;
    ReservationsBloc blocWith(Map<String, (int, Object)> answers) {
      backend = _Backend(answers);
      return ReservationsBloc(initialReservations: [], dio: _dioWith(backend));
    }

    Future<void> loadThen(ReservationsBloc bloc, ReservationsEvent next) async {
      bloc.add(const MyBookingsRequested('u1'));
      await Future<void>.delayed(blocStep);
      bloc.add(next);
    }

    const review = BookingReviewSubmitted(
      'b1',
      userId: 'u1',
      rating: 5,
      reviewText: '  Одлично!  ',
    );

    blocTest<ReservationsBloc, ReservationsState>(
      'each completed item is reviewed, then the booking is reloaded',
      build: () => blocWith({
        'GET /api/bookings': (200, ok([itemized(reviewed: false)])),
        'POST /api/bookings/b1/items/i1/review': (
          200,
          ok({'id': 'r1', 'rating': 5, 'status': 'PendingModeration'}),
        ),
        'GET /api/bookings/b1': (200, ok(itemized(reviewed: true))),
      }),
      act: (bloc) => loadThen(bloc, review),
      wait: blocWait,
      verify: (bloc) {
        final post = backend.requests.singleWhere((r) => r.method == 'POST');
        expect(post.data, {'rating': 5, 'reviewText': 'Одлично!'});
        expect(bloc.state.review.status, BookingReviewStatus.sent);
        expect(bloc.state.review.awaitsModeration, isTrue);
        final now = DateTime.utc(2026, 12, 20);
        expect(bloc.state.byId('b1')!.followUp!.canReview(now), isFalse);
      },
    );

    blocTest<ReservationsBloc, ReservationsState>(
      'a booking that isn\'t itemized is reviewed as a whole',
      build: () => blocWith({
        'GET /api/bookings': (
          200,
          ok([
            {
              ...booking('b1', 'Completed'),
              'mode': 'Simple',
              'reviewDeadlineUtc': '2099-01-01T00:00:00Z',
            },
          ]),
        ),
        'POST /api/bookings/b1/review': (
          200,
          ok({'id': 'r1', 'status': 'Published'}),
        ),
      }),
      act: (bloc) => loadThen(
        bloc,
        const BookingReviewSubmitted('b1', userId: 'u1', rating: 4),
      ),
      wait: blocWait,
      verify: (bloc) {
        final post = backend.requests.singleWhere((r) => r.method == 'POST');
        expect(post.path, '/api/bookings/b1/review');
        expect(post.data, {'rating': 4, 'reviewText': null});
        expect(bloc.state.review.status, BookingReviewStatus.sent);
        expect(bloc.state.review.awaitsModeration, isFalse);
      },
    );

    blocTest<ReservationsBloc, ReservationsState>(
      'a refusal is reported with the backend\'s error',
      build: () => blocWith({
        'GET /api/bookings': (200, ok([itemized(reviewed: false)])),
        'POST /api/bookings/b1/items/i1/review': (
          400,
          refused('REVIEW_WINDOW_CLOSED'),
        ),
      }),
      act: (bloc) => loadThen(bloc, review),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.review.status, BookingReviewStatus.failed);
        expect(bloc.state.review.error, isNotNull);
      },
    );
  });
}

Map<String, Object?> booking(String id, String status, {String? chat}) => {
  'id': id,
  'listingId': 'l1',
  'buyerUserId': 'u1',
  'listingTitle': 'Куќа',
  'addressLine': 'Куманово',
  'status': status,
  'priceAmountSnapshot': 2000,
  'chatConversationId': chat,
  'startUtc': '2026-12-14T00:00:00Z',
  'endUtc': '2026-12-15T00:00:00Z',
  'items': <Object>[],
};

/// A completed itemized booking with one completed item, reviewable until
/// 2099.
Map<String, Object?> itemized({required bool reviewed}) => {
  ...booking('b1', 'Completed'),
  'mode': 'Itemized',
  'items': [
    {
      'id': 'i1',
      'kind': 'Accommodation',
      'arrivalDate': '2026-12-14',
      'departureDate': '2026-12-15',
      'outcome': 'Completed',
      'reviewDeadlineUtc': '2099-01-01T00:00:00Z',
      'review': reviewed ? {'id': 'r1', 'rating': 5} : null,
    },
  ],
};

/// Answers "METHOD path"; anything else gets a 404.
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
    final (status, body) =
        answers['${options.method} ${options.path}'] ??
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
