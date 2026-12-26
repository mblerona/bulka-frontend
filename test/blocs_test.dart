import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/amenities/amenities_bloc.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/availability/availability_bloc.dart';
import 'package:agroekoturizam/blocs/categories/categories_bloc.dart';
import 'package:agroekoturizam/blocs/chat/chat_bloc.dart';
import 'package:agroekoturizam/blocs/favorites/favorites_bloc.dart';
import 'package:agroekoturizam/blocs/guest_ratings/guest_ratings_bloc.dart';
import 'package:agroekoturizam/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/notifications/notifications_bloc.dart';
import 'package:agroekoturizam/blocs/public_listings/public_listings_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/token_storage.dart';
import 'package:agroekoturizam/models/auth_user.dart';
import 'package:agroekoturizam/models/booking_quote.dart';
import 'package:agroekoturizam/models/availability_status.dart';
import 'package:agroekoturizam/models/chat_conversation.dart';
import 'package:agroekoturizam/models/chat_message.dart';
import 'package:agroekoturizam/models/listing_amenity.dart';
import 'package:agroekoturizam/models/listing_category.dart';
import 'package:agroekoturizam/models/listing_search_filter.dart';
import 'package:agroekoturizam/models/notification_item.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'package:agroekoturizam/models/support_attachment.dart';
import 'package:agroekoturizam/models/support_ticket.dart';
import 'package:agroekoturizam/models/user_role.dart';
import 'bloc_timing.dart';

ProviderListing _listing({
  String id = 'l1',
  String title = 'Куќа',
  double price = 1000,
  ListingCategory? category = ListingCategory.accommodation,
  ListingStatus status = ListingStatus.active,
  Set<ListingAmenity> amenities = const {},
}) => ProviderListing(
  id: id,
  title: title,
  status: status,
  location: 'Охрид',
  updatedAt: DateTime(2026),
  price: price,
  category: category,
  guestCapacity: 4,
  amenities: amenities,
);

Reservation _reservation({
  String id = 'r1',
  ReservationStatus status = ReservationStatus.completed,
  String listingName = 'Куќа',
  DateTime? start,
  DateTime? end,
}) => Reservation(
  id: id,
  guestName: 'Гостин',
  listingName: listingName,
  listingId: 'l1',
  startDate: start ?? DateTime(2026, 8, 10),
  endDate: end ?? DateTime(2026, 8, 13),
  guestCount: 2,
  status: status,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  group('ReservationsBloc', () {
    group('the Tourist\'s bookings from the backend', () {
      Map<String, Object?> booking(
        String id,
        String status, {
        String? start = '2027-07-10T12:00:00Z',
        String? end = '2027-07-12T10:00:00Z',
        List<Object> items = const [],
      }) => {
        'id': id,
        'listingId': 'lx-$id',
        'buyerUserId': 'u1',
        'status': status,
        'participantCount': 2,
        'startUtc': start,
        'endUtc': end,
        'priceAmountSnapshot': 6000,
        'listingTitle': 'Куќа $id',
        'addressLine': 'Маврово',
        'items': items,
      };

      ReservationsBloc withBackend(Map<String, (int, Object)> responses) =>
          ReservationsBloc(
            initialReservations: const [],
            dio: Dio(BaseOptions(baseUrl: 'https://test'))
              ..httpClientAdapter = _FakeAdapter(responses),
          );

      blocTest<ReservationsBloc, ReservationsState>(
        'statuses are mapped; an unknown one is left out',
        build: () => withBackend({
          '/api/bookings': (
            200,
            {
              'success': true,
              'data': [
                booking('a', 'PendingProviderConfirmation'),
                booking('b', 'Confirmed'),
                booking('c', 'Completed'),
                booking('d', 'CancelledByProvider'),
                booking('e', 'Rejected'),
                booking('f', 'NoShow'),
                booking('g', 'SomethingNew'),
              ],
            },
          ),
        }),
        act: (bloc) => bloc.add(const MyBookingsRequested('u1')),
        wait: blocWait,
        verify: (bloc) {
          final byId = {
            for (final r in bloc.state.forGuest('u1')) r.id: r.status,
          };
          expect(byId, {
            'a': ReservationStatus.pending,
            'b': ReservationStatus.accepted,
            'c': ReservationStatus.completed,
            'd': ReservationStatus.cancelled,
            'e': ReservationStatus.rejected,
            'f': ReservationStatus.cancelled,
          });
          expect(bloc.state.fetchStatus, BookingsLoadStatus.loaded);
          // Another account sees none of them.
          expect(bloc.state.forGuest('u2'), isEmpty);
        },
      );

      blocTest<ReservationsBloc, ReservationsState>(
        'dates come from the items when the booking has none; '
        'the total is spread over the nights',
        build: () => withBackend({
          '/api/bookings': (
            200,
            {
              'success': true,
              'data': [
                booking(
                  'a',
                  'Confirmed',
                  start: null,
                  end: null,
                  items: [
                    {
                      'arrivalDate': '2027-05-01',
                      'departureDate': '2027-05-03',
                    },
                    {
                      'arrivalDate': '2027-05-02',
                      'departureDate': '2027-05-04',
                    },
                  ],
                ),
              ],
            },
          ),
        }),
        act: (bloc) => bloc.add(const MyBookingsRequested('u1')),
        wait: blocWait,
        verify: (bloc) {
          final r = bloc.state.byId('a')!;
          expect(r.startDate, DateTime(2027, 5, 1));
          expect(r.endDate, DateTime(2027, 5, 4));
          expect(r.totalAmount, 6000);
          expect(r.nightlyPriceAtBooking, 2000);
          expect(r.serviceFee, 0);
          expect(r.listingName, 'Куќа a');
          expect(r.listingLocation, 'Маврово');
          expect(r.isFromBackend, isTrue);
        },
      );

      blocTest<ReservationsBloc, ReservationsState>(
        'a failed list is marked failed and keeps local bookings',
        build: () => withBackend({}),
        seed: () => ReservationsState([_reservation()]),
        act: (bloc) => bloc.add(const MyBookingsRequested('u1')),
        wait: blocWait,
        verify: (bloc) {
          expect(bloc.state.fetchStatus, BookingsLoadStatus.failed);
          expect(bloc.state.reservations, hasLength(1));
        },
      );

      blocTest<ReservationsBloc, ReservationsState>(
        'one booking by id: added when found, notFound on a 404',
        build: () => withBackend({
          '/api/bookings/x': (
            200,
            {'success': true, 'data': booking('x', 'Confirmed')},
          ),
          '/api/bookings/missing': (404, {'success': false}),
        }),
        act: (bloc) => bloc
          ..add(const BookingDetailsRequested('x', userId: 'u1'))
          ..add(const BookingDetailsRequested('missing', userId: 'u1')),
        wait: blocWait,
        verify: (bloc) {
          expect(bloc.state.byId('x')?.status, ReservationStatus.accepted);
          expect(bloc.state.detailsStatusFor('x'), BookingsLoadStatus.loaded);
          expect(
            bloc.state.detailsStatusFor('missing'),
            BookingsLoadStatus.notFound,
          );
        },
      );

      blocTest<ReservationsBloc, ReservationsState>(
        'an experience keeps its time slot; a stay has none',
        build: () => withBackend({
          '/api/bookings': (
            200,
            {
              'success': true,
              'data': [
                {
                  ...booking('exp', 'Confirmed', start: null, end: null),
                  'canSelfCancel': true,
                  'selfCancellationDeadlineUtc': '2027-07-09T08:00:00Z',
                  'items': [
                    {
                      'kind': 'Experience',
                      'startUtc': '2027-07-10T08:00:00Z',
                      'endUtc': '2027-07-10T10:30:00Z',
                    },
                  ],
                },
                booking(
                  'stay',
                  'Confirmed',
                  items: [
                    {
                      'kind': 'Accommodation',
                      'arrivalDate': '2027-07-10',
                      'departureDate': '2027-07-12',
                    },
                  ],
                ),
              ],
            },
          ),
        }),
        act: (bloc) => bloc.add(const MyBookingsRequested('u1')),
        wait: blocWait,
        verify: (bloc) {
          final experience = bloc.state.byId('exp')!;
          expect(
            experience.startTime,
            DateTime.parse('2027-07-10T08:00:00Z').toLocal(),
          );
          expect(
            experience.endTime,
            DateTime.parse('2027-07-10T10:30:00Z').toLocal(),
          );
          expect(experience.isTimed, isTrue);
          expect(experience.canSelfCancel, isTrue);
          expect(
            experience.cancelDeadline,
            DateTime.parse('2027-07-09T08:00:00Z').toLocal(),
          );
          final stay = bloc.state.byId('stay')!;
          expect(stay.isTimed, isFalse);
          expect(stay.canSelfCancel, isFalse);
        },
      );

      group('cancelling', () {
        late _FakeAdapter adapter;

        ReservationsBloc cancelBloc((int, Object) cancelResponse) {
          adapter = _FakeAdapter({
            '/api/bookings': (
              200,
              {
                'success': true,
                'data': [
                  {...booking('x', 'Confirmed'), 'canSelfCancel': true},
                ],
              },
            ),
            '/api/bookings/x/cancel': cancelResponse,
            '/api/bookings/x': (
              200,
              {
                'success': true,
                'data': {...booking('x', 'CancelledByBuyer')},
              },
            ),
          });
          return ReservationsBloc(
            initialReservations: const [],
            dio: Dio(BaseOptions(baseUrl: 'https://test'))
              ..httpClientAdapter = adapter,
          );
        }

        Future<void> loadThenCancel(ReservationsBloc bloc) async {
          bloc.add(const MyBookingsRequested('u1'));
          await Future<void>.delayed(blocStep);
          bloc.add(
            const BookingCancelRequested(
              'x',
              userId: 'u1',
              reason: '  Се разболев  ',
            ),
          );
        }

        blocTest<ReservationsBloc, ReservationsState>(
          'posts the trimmed reason, then shows the backend\'s new status',
          build: () => cancelBloc((200, {'success': true, 'data': null})),
          act: loadThenCancel,
          wait: blocWait,
          verify: (bloc) {
            final post = adapter.requests.singleWhere(
              (r) => r.path == '/api/bookings/x/cancel',
            );
            expect(post.method, 'POST');
            expect(post.data, {'reason': 'Се разболев'});
            expect(bloc.state.cancel.status, BookingCancelStatus.cancelled);
            final booking = bloc.state.byId('x')!;
            expect(booking.status, ReservationStatus.cancelled);
            expect(booking.canSelfCancel, isFalse);
          },
        );

        blocTest<ReservationsBloc, ReservationsState>(
          'a refused cancel keeps the booking and says why',
          build: () => cancelBloc((
            400,
            {
              'success': false,
              'errors': [
                {'code': 'BOOKING_CANCEL_DEADLINE_PASSED'},
              ],
            },
          )),
          act: loadThenCancel,
          wait: blocWait,
          verify: (bloc) {
            expect(bloc.state.cancel.status, BookingCancelStatus.failed);
            expect(bloc.state.cancel.error, isNotNull);
            expect(bloc.state.byId('x')!.status, ReservationStatus.accepted);
          },
        );
      });

      group('booking on the backend', () {
        const createPath = '/api/bookings/itemized';
        late _FakeAdapter adapter;

        ReservationsBloc createBloc((int, Object) response) {
          adapter = _FakeAdapter({createPath: response});
          return ReservationsBloc(
            initialReservations: const [],
            dio: Dio(BaseOptions(baseUrl: 'https://test'))
              ..httpClientAdapter = adapter,
          );
        }

        void book(ReservationsBloc bloc) => bloc.add(
          BookingCreateRequested(
            listingId: 'l1',
            selection: BookingSelection(
              listingSlug: 'farm',
              listingItemId: 'item-1',
              arrivalDate: DateTime(2027, 5, 1),
              departureDate: DateTime(2027, 5, 4),
              guestCount: 3,
            ),
            quoteFingerprint: 'FP1',
            idempotencyKey: 'key-1',
            userId: 'u1',
          ),
        );

        blocTest<ReservationsBloc, ReservationsState>(
          'books the selection at the quote the guest saw, and keeps it',
          build: () => createBloc((
            200,
            {'success': true, 'data': booking('new', 'Pending')},
          )),
          act: book,
          wait: blocWait,
          verify: (bloc) {
            final post = adapter.requests.single;
            expect(post.method, 'POST');
            expect(post.path, createPath);
            expect(post.headers['Idempotency-Key'], 'key-1');
            expect(post.data, {
              'listingId': 'l1',
              'selections': [
                {
                  'listingItemId': 'item-1',
                  'participantCount': 3,
                  'unitCount': null,
                  'arrivalDate': '2027-05-01',
                  'departureDate': '2027-05-04',
                  'experienceSlotId': null,
                  'adultCount': 3,
                  'childCount': 0,
                  'seniorCount': 0,
                  'studentCount': 0,
                },
              ],
              'quoteFingerprint': 'FP1',
              'turnstileToken': null,
              'couponCode': null,
            });
            expect(bloc.state.create.status, BookingCreateStatus.created);
            expect(bloc.state.create.bookingId, 'new');
            expect(bloc.state.lastCreated?.id, 'new');
            expect(bloc.state.forGuest('u1').map((r) => r.id), ['new']);
          },
        );

        blocTest<ReservationsBloc, ReservationsState>(
          'keeps just the id when the response isn\'t a whole booking',
          build: () => createBloc((
            200,
            {
              'success': true,
              'data': {'bookingId': 'new'},
            },
          )),
          act: book,
          wait: blocWait,
          verify: (bloc) {
            expect(bloc.state.create.status, BookingCreateStatus.created);
            expect(bloc.state.create.bookingId, 'new');
            expect(bloc.state.byId('new'), isNull);
          },
        );

        blocTest<ReservationsBloc, ReservationsState>(
          'a changed price is refused with BOOKING_QUOTE_CHANGED',
          build: () => createBloc((
            409,
            {
              'success': false,
              'errors': [
                {'code': 'BOOKING_QUOTE_CHANGED', 'field': 'quoteFingerprint'},
              ],
            },
          )),
          act: book,
          wait: blocWait,
          verify: (bloc) {
            expect(bloc.state.create.status, BookingCreateStatus.failed);
            expect(
              bloc.state.create.error?.hasErrorCode('BOOKING_QUOTE_CHANGED'),
              isTrue,
            );
            expect(bloc.state.forGuest('u1'), isEmpty);
          },
        );
      });

      blocTest<ReservationsBloc, ReservationsState>(
        'signing in as someone else drops the previous account\'s bookings',
        build: () => withBackend({
          '/api/bookings': (
            200,
            {
              'success': true,
              'data': [booking('a', 'Confirmed')],
            },
          ),
        }),
        act: (bloc) async {
          bloc.add(const MyBookingsRequested('u1'));
          await Future<void>.delayed(blocStep);
          bloc.add(const BookingDetailsRequested('nope', userId: 'u2'));
        },
        wait: blocWait,
        verify: (bloc) {
          expect(bloc.state.byId('a'), isNull);
          expect(bloc.state.fetchedFor, 'u2');
        },
      );
    });

    blocTest<ReservationsBloc, ReservationsState>(
      'a booking is pending, prices are fixed, and it is lastCreated',
      build: () => ReservationsBloc(initialReservations: const []),
      act: (bloc) => bloc.add(
        ReservationRequested(
          listing: _listing(price: 1000),
          guestId: 'u1',
          guestName: 'Ана',
          startDate: DateTime(2026, 9, 1),
          endDate: DateTime(2026, 9, 4),
          guestCount: 2,
        ),
      ),
      verify: (bloc) {
        final created = bloc.state.lastCreated!;
        expect(bloc.state.reservations, [created]);
        expect(created.status, ReservationStatus.pending);
        expect(created.nightlyPriceAtBooking, 1000);
        expect(created.totalAmount, 3000 + created.serviceFee!);
        expect(created.bookingReference, startsWith('RB-'));
      },
    );

    blocTest<ReservationsBloc, ReservationsState>(
      'a booking belongs to the account that made it, not to a name',
      build: () => ReservationsBloc(initialReservations: [_reservation()]),
      act: (bloc) => bloc
        ..add(
          ReservationRequested(
            listing: _listing(),
            guestId: 'u1',
            guestName: 'Ана',
            startDate: DateTime(2026, 9, 1),
            endDate: DateTime(2026, 9, 4),
            guestCount: 2,
          ),
        )
        ..add(
          ReservationRequested(
            listing: _listing(),
            guestId: 'u2',
            // Same name, different account.
            guestName: 'Ана',
            startDate: DateTime(2026, 10, 1),
            endDate: DateTime(2026, 10, 4),
            guestCount: 2,
          ),
        ),
      verify: (bloc) {
        final mine = bloc.state.forGuest('u1');
        expect(mine, hasLength(1));
        expect(mine.single.guestId, 'u1');
        expect(mine.single.startDate, DateTime(2026, 9, 1));
        expect(bloc.state.forGuest('u2'), hasLength(1));
        // Signed out, or the sample reservations without an account.
        expect(bloc.state.forGuest(null), isEmpty);
        expect(bloc.state.forGuest('nobody'), isEmpty);
      },
    );

    blocTest<ReservationsBloc, ReservationsState>(
      'accepting changes only that reservation',
      build: () => ReservationsBloc(
        initialReservations: [
          _reservation(id: 'a', status: ReservationStatus.pending),
          _reservation(id: 'b', status: ReservationStatus.pending),
        ],
      ),
      act: (bloc) => bloc.add(const ReservationAccepted('a')),
      verify: (bloc) {
        expect(bloc.state.byId('a')!.status, ReservationStatus.accepted);
        expect(bloc.state.byId('b')!.status, ReservationStatus.pending);
        expect(bloc.state.pending.map((r) => r.id), ['b']);
      },
    );
  });

  group('ListingsBloc', () {
    blocTest<ListingsBloc, ListingsState>(
      'reactivating makes a listing active again',
      build: () => ListingsBloc(
        initialListings: [_listing(status: ListingStatus.archived)],
      ),
      act: (bloc) => bloc.add(const ListingReactivated('l1')),
      verify: (bloc) => expect(bloc.state.activeCount, 1),
    );

    blocTest<ListingsBloc, ListingsState>(
      'an unknown id changes nothing',
      build: () => ListingsBloc(initialListings: [_listing()]),
      act: (bloc) => bloc.add(const ListingReactivated('nope')),
      expect: () => isEmpty,
    );
  });

  group('ListingReviewsBloc', () {
    ListingReviewSubmitted review(Reservation reservation, {int rating = 5}) =>
        ListingReviewSubmitted(
          listing: _listing(),
          reservation: reservation,
          authorName: 'Ана',
          rating: rating,
          comment: '  Одлично  ',
        );

    blocTest<ListingReviewsBloc, ListingReviewsState>(
      'one review per completed reservation, comment trimmed',
      build: () => ListingReviewsBloc(initialReviews: const []),
      act: (bloc) => bloc
        ..add(review(_reservation()))
        ..add(review(_reservation(), rating: 1)),
      verify: (bloc) {
        expect(bloc.state.reviews, hasLength(1));
        expect(bloc.state.reviews.single.comment, 'Одлично');
        expect(bloc.state.effectiveRating(_listing()), 5);
      },
    );

    group('a backend listing\'s reviews', () {
      const path = '/api/listings/kuka-vo-gabrovo/reviews';
      const request = ListingReviewsRequested(
        listingId: 'listing-1',
        slug: 'kuka-vo-gabrovo',
      );

      ListingReviewsBloc withResponse((int, Object) response) =>
          ListingReviewsBloc(
            initialReviews: const [],
            dio: Dio(BaseOptions(baseUrl: 'https://test'))
              ..httpClientAdapter = _FakeAdapter({path: response}),
          );

      blocTest<ListingReviewsBloc, ListingReviewsState>(
        'are read from the page, without a missing author or rating',
        build: () => withResponse((
          200,
          {
            'success': true,
            'data': {
              'items': [
                {
                  'id': 'rv1',
                  'rating': 5,
                  'reviewText': '  Одлично  ',
                  'submittedAtUtc': '2026-09-20T10:00:00Z',
                  'authorDisplayName': 'Ана',
                },
                {'id': 'rv2', 'rating': 4},
                // No rating: not shown.
                {'id': 'rv3', 'reviewText': 'Без оценка'},
              ],
              'page': 1,
              'pageSize': 10,
              'totalCount': 3,
              'totalPages': 1,
            },
          },
        )),
        act: (bloc) => bloc.add(request),
        wait: blocWait,
        verify: (bloc) {
          final reviews = bloc.state.forListing('listing-1');
          expect(reviews.map((r) => r.id), ['rv1', 'rv2']);
          expect(reviews.first.authorName, 'Ана');
          expect(reviews.first.comment, 'Одлично');
          expect(reviews.first.createdAt, DateTime.utc(2026, 9, 20, 10));
          expect(reviews.last.authorName, isEmpty);
          expect(reviews.last.comment, isEmpty);
        },
      );

      blocTest<ListingReviewsBloc, ListingReviewsState>(
        'a failed request changes nothing',
        build: () => withResponse((500, const {})),
        act: (bloc) => bloc.add(request),
        wait: blocWait,
        expect: () => isEmpty,
      );

      blocTest<ListingReviewsBloc, ListingReviewsState>(
        'a review left in the app keeps the fetched ones',
        build: () => withResponse((
          200,
          {
            'success': true,
            'data': {
              'items': [
                {'id': 'rv1', 'rating': 5},
              ],
            },
          },
        )),
        act: (bloc) async {
          bloc.add(request);
          await Future<void>.delayed(blocStep);
          bloc.add(review(_reservation()));
        },
        wait: blocWait,
        verify: (bloc) {
          expect(bloc.state.forListing('listing-1'), hasLength(1));
          expect(bloc.state.forListing('l1'), hasLength(1));
        },
      );
    });

    blocTest<ListingReviewsBloc, ListingReviewsState>(
      'ignores stays that are not completed and invalid ratings',
      build: () => ListingReviewsBloc(initialReviews: const []),
      act: (bloc) => bloc
        ..add(review(_reservation(status: ReservationStatus.accepted)))
        ..add(review(_reservation(), rating: 6)),
      expect: () => isEmpty,
    );
  });

  group('GuestRatingsBloc', () {
    blocTest<GuestRatingsBloc, GuestRatingsState>(
      'one rating per completed reservation; empty note becomes null',
      build: GuestRatingsBloc.new,
      act: (bloc) => bloc
        ..add(
          GuestRatingSubmitted(
            reservation: _reservation(),
            rating: 4,
            note: ' ',
          ),
        )
        ..add(GuestRatingSubmitted(reservation: _reservation(), rating: 2)),
      verify: (bloc) {
        expect(bloc.state.ratings, hasLength(1));
        expect(bloc.state.forReservation('r1')!.note, isNull);
        expect(bloc.state.hasRating('r1'), isTrue);
      },
    );
  });

  group('ChatBloc', () {
    ChatBloc chatWith((int, Object) response) => ChatBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = _FakeAdapter({
          '/api/chat/conversations': response,
        }),
    );

    ChatConversation conversation({String id = 'c1', int unread = 1}) =>
        ChatConversation(
          id: id,
          buyerUserId: 'buyer',
          buyerName: 'Local Buyer',
          providerName: 'Local Provider',
          lastMessageText: 'Здраво',
          lastMessageAt: DateTime.utc(2026, 9),
          unreadCount: unread,
        );

    const older = {
      'id': '3d227cad-9691-426c-bff5-fa2b07bb9eb6',
      'buyerUserId': 'ac302986-d44a-4317-9b7b-7fb51d04dbab',
      'providerProfileId': 'd50f49c4-4236-4243-98aa-2533d6d6fd74',
      'bookingId': null,
      'title': 'Убав локален бизнис',
      'buyerDisplayName': 'Local Buyer',
      'providerDisplayName': 'Local Provider',
      'status': 'Blocked',
      'startedAtUtc': '2026-06-01T08:26:09.228527+00:00',
      'lastMessageAtUtc': '2026-06-01T08:27:14.770808+00:00',
      'unreadCount': 0,
      'lastMessageBody': 'kiako ste',
      'bookingContexts': <Object>[],
    };
    const newer = {
      'id': '77b8dddd-6f02-4fe2-95d3-0a94dada9514',
      'buyerUserId': 'ac302986-d44a-4317-9b7b-7fb51d04dbab',
      'title': 'Убав локален бизнис',
      'buyerDisplayName': 'Local Buyer',
      'providerDisplayName': 'Local Provider',
      'status': 'Closed',
      'startedAtUtc': '2026-07-22T13:56:19.913761+00:00',
      'lastMessageAtUtc': '2026-09-16T21:39:25.265009+00:00',
      'unreadCount': 3,
      'lastMessageBody': 'yes',
    };

    blocTest<ChatBloc, ChatState>(
      'loads the conversations, newest message first',
      build: () => chatWith((
        200,
        {
          'success': true,
          'data': [older, newer],
          'errors': <Object>[],
          'traceId': null,
        },
      )),
      act: (bloc) => bloc.add(const ChatConversationsRequested()),
      wait: blocWait,
      expect: () => [
        isA<ChatState>().having((s) => s.status, 'status', ChatStatus.loading),
        isA<ChatState>().having((s) => s.status, 'status', ChatStatus.loaded),
      ],
      verify: (bloc) {
        final [first, second] = bloc.state.conversations;
        expect(first.id, newer['id']);
        expect(first.status, ChatConversationStatus.closed);
        expect(first.previewText, 'yes');
        expect(
          first.previewTime,
          DateTime.utc(2026, 9, 16, 21, 39, 25, 265, 9),
        );
        expect(first.title, 'Убав локален бизнис');
        expect(second.status, ChatConversationStatus.blocked);
        expect(bloc.state.totalUnreadMessages, 3);
      },
    );

    blocTest<ChatBloc, ChatState>(
      'a failed request ends in failed',
      build: () => chatWith((401, const {'success': false})),
      act: (bloc) => bloc.add(const ChatConversationsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, ChatStatus.failed);
        expect(bloc.state.conversations, isEmpty);
      },
    );

    test('shows the other person: the Provider to the Buyer, and back', () {
      final c = ChatConversation.fromJson(older);
      expect(
        c.participantNameFor('ac302986-d44a-4317-9b7b-7fb51d04dbab'),
        'Local Provider',
      );
      expect(c.participantNameFor('someone-else'), 'Local Buyer');
      expect(ChatConversation.initialsOf('Local Provider'), 'LP');
      expect(ChatConversation.initialsOf('Љубица'), 'Љ');
    });

    const conversationId = '77b8dddd-6f02-4fe2-95d3-0a94dada9514';
    const buyerId = 'ac302986-d44a-4317-9b7b-7fb51d04dbab';
    const providerUserId = '52109fc1-0b16-4e2f-953c-fa838297c633';
    Map<String, Object?> message(
      String id,
      String sender,
      String body,
      String at, {
      String? deletedAt,
    }) => {
      'id': id,
      'conversationId': conversationId,
      'senderUserId': sender,
      'senderRole': sender == buyerId ? 'Buyer' : 'Provider',
      'body': body,
      'createdAtUtc': at,
      'mediaAssetIds': <Object>[],
      'deletedAtUtc': deletedAt,
      'isFlagged': false,
      'flaggedReason': null,
    };
    final details = {
      ...newer,
      'unreadCount': 0,
      'messages': {
        'items': [
          message('m3', providerUserId, 'yes', '2026-09-16T21:39:25.265009Z'),
          message(
            'm2',
            buyerId,
            'Dali moze so Drugarce?',
            '2026-09-16T21:37:16.185131Z',
            deletedAt: '2026-09-16T21:38:00Z',
          ),
          message(
            'm1',
            providerUserId,
            'Zdravo, kako si?',
            '2026-07-22T13:56:25.249442Z',
          ),
        ],
        'page': 1,
        'pageSize': 20,
        'totalCount': 3,
        'totalPages': 1,
      },
    };

    ChatBloc detailsWith((int, Object) response) => ChatBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = _FakeAdapter({
          '/api/chat/conversations/$conversationId': response,
        }),
    );

    blocTest<ChatBloc, ChatState>(
      'loads a conversation\'s messages, oldest first',
      build: () => detailsWith((
        200,
        {'success': true, 'data': details, 'errors': <Object>[]},
      )),
      act: (bloc) =>
          bloc.add(const ChatConversationDetailsRequested(conversationId)),
      wait: blocWait,
      expect: () => [
        isA<ChatState>().having(
          (s) => s.detailsStatusFor(conversationId),
          'detailsStatus',
          ChatStatus.loading,
        ),
        isA<ChatState>().having(
          (s) => s.detailsStatusFor(conversationId),
          'detailsStatus',
          ChatStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final conversation = bloc.state.detailsFor(conversationId)!;
        final [first, second, third] = conversation.messages;
        expect(first.text, 'Zdravo, kako si?');
        expect(third.text, 'yes');
        expect(conversation.previewText, 'yes');
        // Whose message it is depends on who's signed in.
        expect(first.isMineFor(buyerId), isFalse);
        expect(first.isMineFor(providerUserId), isTrue);
        expect(second.isMineFor(buyerId), isTrue);
        expect(second.isDeleted, isTrue);
        expect(third.isDeleted, isFalse);
      },
    );

    blocTest<ChatBloc, ChatState>(
      'an unknown conversation ends in notFound',
      build: () => detailsWith((404, const {'success': false})),
      act: (bloc) =>
          bloc.add(const ChatConversationDetailsRequested(conversationId)),
      wait: blocWait,
      verify: (bloc) {
        expect(
          bloc.state.detailsStatusFor(conversationId),
          ChatStatus.notFound,
        );
        expect(bloc.state.detailsFor(conversationId), isNull);
      },
    );

    blocTest<ChatBloc, ChatState>(
      'a failed reload keeps the messages already shown',
      build: () => detailsWith((500, const {})),
      seed: () => ChatState(
        details: {conversationId: ChatConversation.fromJson(details)},
        detailsStatus: {conversationId: ChatStatus.loaded},
      ),
      act: (bloc) =>
          bloc.add(const ChatConversationDetailsRequested(conversationId)),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.detailsStatusFor(conversationId), ChatStatus.failed);
        expect(bloc.state.detailsFor(conversationId)!.messages, hasLength(3));
      },
    );

    group('sending', () {
      const sendPath = '/api/chat/conversations/$conversationId/messages';
      late _FakeAdapter adapter;
      ChatBloc sendingWith(Map<String, (int, Object)> responses) {
        adapter = _FakeAdapter(responses);
        return ChatBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
        );
      }

      ChatState loaded({String status = 'Closed'}) => ChatState(
        conversations: [
          ChatConversation.fromJson({...newer, 'status': status}),
        ],
        status: ChatStatus.loaded,
        details: {
          conversationId: ChatConversation.fromJson({
            ...details,
            'status': status,
          }),
        },
        detailsStatus: {conversationId: ChatStatus.loaded},
      );

      Map<String, Object?> sentBody() =>
          adapter.requests.singleWhere((r) => r.path == sendPath).data
              as Map<String, Object?>;

      blocTest<ChatBloc, ChatState>(
        'shows the message as sending, then replaces it with the '
        'backend\'s copy',
        build: () => sendingWith({
          sendPath: (
            200,
            {
              'success': true,
              'data': message('m4', buyerId, 'Супер', '2026-09-17T10:00:00Z'),
            },
          ),
        }),
        seed: () => loaded(status: 'Open'),
        act: (bloc) => bloc.add(
          const ChatMessageSent(
            conversationId: conversationId,
            text: ' Супер ',
          ),
        ),
        wait: blocWait,
        expect: () => [
          isA<ChatState>().having(
            (s) => s.detailsFor(conversationId)!.messages.last.sendStatus,
            'sendStatus',
            ChatMessageSendStatus.sending,
          ),
          isA<ChatState>().having(
            (s) => s.detailsFor(conversationId)!.messages.last.id,
            'id',
            'm4',
          ),
        ],
        verify: (bloc) {
          final body = sentBody();
          expect(body['body'], 'Супер');
          expect(body['mediaAssetIds'], isEmpty);
          expect(
            body['clientMessageKey'],
            matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-')),
          );
          final messages = bloc.state.detailsFor(conversationId)!.messages;
          expect(messages, hasLength(4));
          expect(messages.last.isPending, isFalse);
          expect(messages.last.isMineFor(buyerId), isTrue);
          expect(messages.last.clientMessageKey, body['clientMessageKey']);
          expect(bloc.state.byId(conversationId)!.previewText, 'Супер');
        },
      );

      blocTest<ChatBloc, ChatState>(
        'a reply without a message just marks it sent',
        build: () => sendingWith({
          sendPath: (200, {'success': true, 'data': null}),
        }),
        seed: () => loaded(status: 'Open'),
        act: (bloc) => bloc.add(
          const ChatMessageSent(conversationId: conversationId, text: 'Да'),
        ),
        wait: blocWait,
        verify: (bloc) {
          final last = bloc.state.detailsFor(conversationId)!.messages.last;
          expect(last.text, 'Да');
          expect(last.sendStatus, ChatMessageSendStatus.sent);
          expect(last.isMineFor(null), isTrue);
        },
      );

      blocTest<ChatBloc, ChatState>(
        'a failed send is marked failed, and a retry sends the same key',
        build: () => sendingWith({}),
        seed: () => loaded(status: 'Open'),
        act: (bloc) async {
          bloc.add(
            const ChatMessageSent(conversationId: conversationId, text: 'Да'),
          );
          await Future<void>.delayed(blocStep);
          final failed = bloc.state.detailsFor(conversationId)!.messages.last;
          expect(failed.sendStatus, ChatMessageSendStatus.failed);
          adapter.responses[sendPath] = (200, {'success': true, 'data': null});
          bloc.add(
            ChatMessageRetried(
              conversationId: conversationId,
              clientMessageKey: failed.clientMessageKey!,
            ),
          );
        },
        wait: blocWait,
        verify: (bloc) {
          final sends = adapter.requests.where((r) => r.path == sendPath);
          expect(sends, hasLength(2));
          final [first, second] = [
            for (final r in sends)
              (r.data as Map<String, Object?>)['clientMessageKey'],
          ];
          expect(second, first);
          final messages = bloc.state.detailsFor(conversationId)!.messages;
          expect(messages, hasLength(4));
          expect(messages.last.sendStatus, ChatMessageSendStatus.sent);
        },
      );

      blocTest<ChatBloc, ChatState>(
        'CHAT_CONVERSATION_NOT_ACTIVE marks it failed and the conversation '
        'closed',
        build: () => sendingWith({
          sendPath: (
            400,
            {
              'success': false,
              'data': null,
              'errors': [
                {
                  'code': 'CHAT_CONVERSATION_NOT_ACTIVE',
                  'message': 'Conversation is not active.',
                  'field': null,
                },
              ],
            },
          ),
        }),
        seed: () => loaded(status: 'Open'),
        act: (bloc) => bloc.add(
          const ChatMessageSent(conversationId: conversationId, text: 'Да'),
        ),
        wait: blocWait,
        verify: (bloc) {
          final conversation = bloc.state.detailsFor(conversationId)!;
          expect(conversation.isOpen, isFalse);
          expect(bloc.state.byId(conversationId)!.isOpen, isFalse);
          expect(
            conversation.messages.last.sendStatus,
            ChatMessageSendStatus.failed,
          );
        },
      );

      blocTest<ChatBloc, ChatState>(
        'nothing is sent to a Closed or Blocked conversation',
        build: () => sendingWith({}),
        seed: () => loaded(status: 'Blocked'),
        act: (bloc) => bloc.add(
          const ChatMessageSent(conversationId: conversationId, text: 'Да'),
        ),
        wait: blocWait,
        expect: () => <ChatState>[],
        verify: (_) => expect(adapter.requests, isEmpty),
      );

      blocTest<ChatBloc, ChatState>(
        'a message still sending survives a reload of the messages',
        build: () => sendingWith({
          '/api/chat/conversations/$conversationId': (
            200,
            {'success': true, 'data': details},
          ),
        }),
        seed: () => loaded(status: 'Open'),
        act: (bloc) async {
          bloc.add(
            const ChatMessageSent(conversationId: conversationId, text: 'Да'),
          );
          await Future<void>.delayed(blocStep);
          bloc.add(const ChatConversationDetailsRequested(conversationId));
        },
        wait: blocWait,
        verify: (bloc) {
          final messages = bloc.state.detailsFor(conversationId)!.messages;
          expect(messages, hasLength(4));
          expect(messages.last.text, 'Да');
          expect(messages.last.isPending, isTrue);
        },
      );
    });

    group('reading', () {
      const readPath = '/api/chat/conversations/$conversationId/read';
      late _FakeAdapter adapter;
      ChatBloc readingWith((int, Object) response) {
        adapter = _FakeAdapter({readPath: response});
        return ChatBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
        );
      }

      ChatState unread() => ChatState(
        conversations: [ChatConversation.fromJson(newer)],
        status: ChatStatus.loaded,
        details: {
          conversationId: ChatConversation.fromJson({
            ...details,
            'unreadCount': 3,
          }),
        },
        detailsStatus: {conversationId: ChatStatus.loaded},
      );

      blocTest<ChatBloc, ChatState>(
        'tells the backend up to the newest message',
        build: () => readingWith((200, {'success': true, 'data': null})),
        seed: unread,
        act: (bloc) => bloc.add(const ConversationRead(conversationId)),
        wait: blocWait,
        verify: (bloc) {
          final request = adapter.requests.single;
          expect(request.path, readPath);
          expect(request.method, 'POST');
          expect(request.data, {'lastReadMessageId': 'm3'});
          expect(bloc.state.totalUnreadMessages, 0);
          expect(bloc.state.detailsFor(conversationId)!.unreadCount, 0);
        },
      );

      blocTest<ChatBloc, ChatState>(
        'if the backend refuses, the unread count comes back',
        build: () => readingWith((500, const {})),
        seed: unread,
        act: (bloc) => bloc.add(const ConversationRead(conversationId)),
        wait: blocWait,
        expect: () => [
          isA<ChatState>().having((s) => s.totalUnreadMessages, 'unread', 0),
          isA<ChatState>().having((s) => s.totalUnreadMessages, 'unread', 3),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'nothing is sent when it\'s already read, or before the messages '
        'load',
        build: () => readingWith((200, {'success': true, 'data': null})),
        seed: () => ChatState(
          conversations: [
            ChatConversation.fromJson(newer),
            ChatConversation.fromJson(older),
          ],
          status: ChatStatus.loaded,
        ),
        act: (bloc) => bloc
          ..add(const ConversationRead(conversationId))
          ..add(ConversationRead(older['id']! as String)),
        wait: blocWait,
        verify: (bloc) {
          expect(adapter.requests, isEmpty);
          // Still cleared on this device straight away.
          expect(bloc.state.totalUnreadMessages, 0);
        },
      );
    });

    blocTest<ChatBloc, ChatState>(
      'a reload by the same user keeps the list (and badge) while loading',
      build: () => chatWith((200, {'success': true, 'data': <Object>[]})),
      seed: () => ChatState(
        conversations: [conversation(unread: 2)],
        status: ChatStatus.loaded,
      ),
      act: (bloc) =>
          bloc.add(const ChatConversationsRequested(keepShown: true)),
      wait: blocWait,
      expect: () => [
        isA<ChatState>()
            .having((s) => s.status, 'status', ChatStatus.loading)
            .having((s) => s.totalUnreadMessages, 'unread', 2),
        isA<ChatState>()
            .having((s) => s.status, 'status', ChatStatus.loaded)
            .having((s) => s.conversations, 'conversations', isEmpty),
      ],
    );

    blocTest<ChatBloc, ChatState>(
      'a sent message is added to the loaded messages too',
      build: () => detailsWith((500, const {})),
      seed: () => ChatState(
        conversations: [
          ChatConversation.fromJson({...newer, 'status': 'Open'}),
        ],
        status: ChatStatus.loaded,
        details: {
          conversationId: ChatConversation.fromJson({
            ...details,
            'status': 'Open',
          }),
        },
        detailsStatus: {conversationId: ChatStatus.loaded},
      ),
      act: (bloc) => bloc.add(
        const ChatMessageSent(conversationId: conversationId, text: 'Супер'),
      ),
      verify: (bloc) {
        final messages = bloc.state.detailsFor(conversationId)!.messages;
        expect(messages, hasLength(4));
        expect(messages.last.text, 'Супер');
        expect(messages.last.isMineFor(null), isTrue);
        expect(bloc.state.byId(conversationId)!.previewText, 'Супер');
      },
    );

    group('starting a conversation with a provider', () {
      const startPath = '/api/chat/conversations';
      const providerId = 'p-1';
      late _FakeAdapter adapter;
      ChatBloc startingWith((int, Object) response) {
        adapter = _FakeAdapter({startPath: response});
        return ChatBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
        );
      }

      Matcher startIs(ChatStartStatus status, {String? conversationId}) =>
          isA<ChatState>()
              .having((s) => s.start.status, 'status', status)
              .having(
                (s) => s.start.providerProfileId,
                'providerProfileId',
                providerId,
              )
              .having(
                (s) => s.start.conversationId,
                'conversationId',
                conversationId,
              );

      for (final (label, data) in [
        ('the conversation', {'id': 'c9', 'providerDisplayName': 'Вила'}),
        ('a conversationId', {'conversationId': 'c9'}),
        ('a bare id', 'c9'),
      ]) {
        blocTest<ChatBloc, ChatState>(
          'posts the provider and reports the id from $label',
          build: () => startingWith((200, {'success': true, 'data': data})),
          act: (bloc) =>
              bloc.add(const ChatConversationStartRequested(providerId)),
          wait: blocWait,
          expect: () => [
            startIs(ChatStartStatus.starting),
            startIs(ChatStartStatus.started, conversationId: 'c9'),
          ],
          verify: (_) {
            final body =
                adapter.requests.singleWhere((r) => r.path == startPath).data
                    as Map<String, Object?>;
            expect(body['providerProfileId'], providerId);
            expect(body['initialMessage'], isNull);
          },
        );
      }

      blocTest<ChatBloc, ChatState>(
        'fails when the backend refuses',
        build: () => startingWith((500, const {'success': false})),
        act: (bloc) =>
            bloc.add(const ChatConversationStartRequested(providerId)),
        wait: blocWait,
        expect: () => [
          startIs(ChatStartStatus.starting),
          startIs(ChatStartStatus.failed),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'fails when the reply has no conversation id',
        build: () => startingWith((200, const {'success': true, 'data': null})),
        act: (bloc) =>
            bloc.add(const ChatConversationStartRequested(providerId)),
        wait: blocWait,
        expect: () => [
          startIs(ChatStartStatus.starting),
          startIs(ChatStartStatus.failed),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'ignores a second tap while starting',
        build: () => startingWith((200, const {'success': true, 'data': 'c9'})),
        seed: () => ChatState(
          start: const ChatStart(
            status: ChatStartStatus.starting,
            providerProfileId: providerId,
          ),
        ),
        act: (bloc) =>
            bloc.add(const ChatConversationStartRequested(providerId)),
        wait: blocWait,
        expect: () => isEmpty,
        verify: (_) => expect(adapter.requests, isEmpty),
      );
    });

    blocTest<ChatBloc, ChatState>(
      'opening a conversation clears its unread count',
      build: () => chatWith((500, const {})),
      seed: () => ChatState(
        conversations: [conversation(unread: 2)],
        status: ChatStatus.loaded,
      ),
      act: (bloc) => bloc.add(const ConversationRead('c1')),
      verify: (bloc) => expect(bloc.state.totalUnreadMessages, 0),
    );

    blocTest<ChatBloc, ChatState>(
      'sending appends a trimmed message and moves it to the top; blank '
      'text is ignored',
      build: () => chatWith((500, const {})),
      seed: () => ChatState(
        conversations: [
          conversation(id: 'c0'),
          conversation(),
        ],
        status: ChatStatus.loaded,
      ),
      act: (bloc) => bloc
        ..add(const ChatMessageSent(conversationId: 'c1', text: '  Да  '))
        ..add(const ChatMessageSent(conversationId: 'c1', text: '   ')),
      verify: (bloc) {
        final top = bloc.state.conversations.first;
        expect(top.id, 'c1');
        expect(top.messages, hasLength(1));
        expect(top.messages.single.text, 'Да');
        expect(top.messages.single.isMine, isTrue);
        expect(top.previewText, 'Да');
      },
    );
  });

  blocTest<FavoritesBloc, FavoritesState>(
    'toggling twice adds then removes a favourite',
    build: FavoritesBloc.new,
    act: (bloc) => bloc
      ..add(const FavoriteToggled('l1'))
      ..add(const FavoriteToggled('l1')),
    verify: (bloc) => expect(bloc.state.isFavorite('l1'), isFalse),
  );

  group('AvailabilityBloc', () {
    final listings = ListingsState([_listing(id: '1', title: 'Куќа')]);
    final reservations = ReservationsState([
      _reservation(
        status: ReservationStatus.accepted,
        start: DateTime(2026, 9, 10),
        end: DateTime(2026, 9, 12),
      ),
    ]);

    blocTest<AvailabilityBloc, AvailabilityState>(
      'block and unblock dates; accepted bookings show as occupied',
      build: AvailabilityBloc.new,
      act: (bloc) => bloc
        ..add(DatesBlocked(listingId: '1', dates: {DateTime(2026, 9, 1, 15)}))
        ..add(DatesUnblocked(listingId: '1', dates: {DateTime(2026, 8, 5)})),
      verify: (bloc) {
        AvailabilityStatus status(DateTime d) => bloc.state.statusFor(
          '1',
          d,
          listings: listings,
          reservations: reservations,
        );
        expect(status(DateTime(2026, 9, 1)), AvailabilityStatus.blocked);
        expect(status(DateTime(2026, 8, 5)), AvailabilityStatus.available);
        expect(status(DateTime(2026, 9, 11)), AvailabilityStatus.occupied);
        // The check-out day is free again.
        expect(status(DateTime(2026, 9, 12)), AvailabilityStatus.available);
      },
    );
  });

  group('listingSearchQuery', () {
    test('an empty filter sends only paging (and the currency)', () {
      expect(listingSearchQuery(ListingSearchFilter(), page: 2, pageSize: 20), {
        'currencyCode': 'MKD',
        'sort': 'newest',
        'page': 2,
        'pageSize': 20,
      });
    });

    test('sends each set filter under the backend\'s name', () {
      final filter = ListingSearchFilter()
        ..keyword = '  rancho '
        ..regionId = 'r1'
        ..categoryId = 'c1'
        ..amenityIds = {'a7', 'a1'}
        ..maxPrice = 5000
        ..minRating = 4.5
        ..minimumGuests = 3
        ..startDate = DateTime(2026, 11, 10)
        ..endDate = DateTime(2026, 11, 12);
      final query = listingSearchQuery(filter, page: 1, pageSize: 20);
      expect(query['q'], 'rancho');
      expect(query['regionId'], 'r1');
      expect(query['categoryId'], 'c1');
      expect(query['amenityIds'], 'a1,a7');
      // Both ends are sent once either is set.
      expect(query['minPrice'], 0);
      expect(query['maxPrice'], 5000);
      // The backend takes whole stars.
      expect(query['minRating'], 4);
      expect(query['guests'], 3);
      expect(
        query['availabilityFromUtc'],
        DateTime(2026, 11, 10).toUtc().toIso8601String(),
      );
      expect(
        query['availabilityToUtc'],
        DateTime(2026, 11, 12, 23, 59, 59, 999).toUtc().toIso8601String(),
      );
    });
  });

  group('PublicListingsBloc', () {
    Map<String, Object?> searchItem(
      String id, {
      double? rating,
      String? cover,
    }) => {
      'id': id,
      'slug': 'slug-$id',
      'title': 'Listing $id',
      'municipalityName': 'Струмица',
      'settlementName': 'Габрово',
      'coverImageUrl': cover,
      'priceAmount': null,
      'ratingSummary': {'averageRating': rating, 'reviewCount': 1},
      'categories': [],
      'amenities': [],
    };

    Map<String, Object> page(
      List<Map<String, Object?>> items, {
      int page = 1,
      int totalPages = 1,
      int? total,
    }) => {
      'success': true,
      'data': {
        'items': items,
        'page': page,
        'pageSize': 20,
        'totalCount': total ?? items.length,
        'totalPages': totalPages,
      },
    };

    late _FakeAdapter adapter;
    PublicListingsBloc listingsWith(Map<String, (int, Object)> responses) {
      adapter = _FakeAdapter(responses);
      return PublicListingsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = adapter,
      );
    }

    blocTest<PublicListingsBloc, PublicListingsState>(
      'finds booked listings by id in the listings list, once',
      build: () => listingsWith({
        '/api/listings': (
          200,
          page([searchItem('1', cover: '/media/a.jpg'), searchItem('2')]),
        ),
      }),
      act: (bloc) async {
        bloc.add(const BookedListingsRequested({'1', 'gone'}));
        await Future<void>.delayed(blocStep);
        bloc.add(const BookedListingsRequested({'1', 'gone'}));
      },
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.byId('1')?.coverImageUrl, endsWith('/media/a.jpg'));
        expect(bloc.state.byId('gone'), isNull);
        // The second request finds nothing new to look for.
        expect(adapter.requests, hasLength(1));
        expect(adapter.requests.single.queryParameters['pageSize'], 100);
      },
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      'loads the recommended (newest) listings',
      build: () => listingsWith({
        '/api/listings': (
          200,
          page([searchItem('1', cover: '/media/a.jpg'), searchItem('2')]),
        ),
      }),
      act: (bloc) => bloc.add(const RecommendedListingsRequested('mk')),
      wait: blocWait,
      verify: (bloc) {
        final state = bloc.state;
        expect(state.recommendedStatus, ListingsLoadStatus.loaded);
        expect(state.recommended.map((l) => l.slug), ['slug-1', 'slug-2']);
        final first = state.recommended.first;
        expect(first.location, 'Габрово, Струмица');
        // Uploaded images come as paths on the API server.
        expect(first.coverImageUrl, endsWith('/media/a.jpg'));
        expect(first.coverImageUrl, startsWith('http'));
        expect(adapter.requests.single.queryParameters['pageSize'], 6);
        expect(state.needsRecommendedFor('mk'), isFalse);
        expect(state.needsRecommendedFor('en'), isTrue);
      },
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      'searches with the filter, then loads more pages',
      build: () => listingsWith({
        '/api/listings': (
          200,
          page([searchItem('1')], totalPages: 2, total: 2),
        ),
      }),
      act: (bloc) async {
        bloc.add(
          ListingSearchRequested(
            ListingSearchFilter()..categoryId = 'c1',
            'mk',
          ),
        );
        await Future<void>.delayed(blocStep);
        // Page 2 has a new listing.
        adapter.responses['/api/listings'] = (
          200,
          page([searchItem('2')], page: 2, totalPages: 2, total: 2),
        );
        bloc.add(const MoreSearchResultsRequested());
      },
      wait: blocWait,
      verify: (bloc) {
        final state = bloc.state;
        expect(state.resultsStatus, ListingsLoadStatus.loaded);
        expect(state.results.map((l) => l.id), ['1', '2']);
        expect(state.resultsTotal, 2);
        expect(state.resultsHasMore, isFalse);
        expect(adapter.requests.first.queryParameters['categoryId'], 'c1');
        expect(adapter.requests.last.queryParameters['page'], 2);
        expect(
          state.needsResultsFor(
            searchKey(ListingSearchFilter()..categoryId = 'c1', 'mk'),
          ),
          isFalse,
        );
      },
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      '"4.5+" also drops listings rated 4.0–4.4 (the backend takes 4)',
      build: () => listingsWith({
        '/api/listings': (
          200,
          page([searchItem('1', rating: 4.8), searchItem('2', rating: 4.2)]),
        ),
      }),
      act: (bloc) => bloc.add(
        ListingSearchRequested(ListingSearchFilter()..minRating = 4.5, 'mk'),
      ),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.results.map((l) => l.id), ['1']);
        expect(bloc.state.resultsTotal, 1);
      },
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      'a failed search ends in failed',
      build: () => listingsWith({}),
      act: (bloc) =>
          bloc.add(ListingSearchRequested(ListingSearchFilter(), 'mk')),
      wait: blocWait,
      verify: (bloc) =>
          expect(bloc.state.resultsStatus, ListingsLoadStatus.failed),
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      'loads details with item prices; only nightly items are bookable',
      build: () => listingsWith({
        '/api/listings/stay': (
          200,
          {
            'success': true,
            'data': {
              ...searchItem('9'),
              'slug': 'stay',
              'description': 'Опис',
              'mode': 'Itemized',
              'provider': {'businessName': 'Домаќин'},
              'images': [
                {'publicUrl': 'https://img/2.jpg', 'sortOrder': 2},
                {
                  'publicUrl': 'https://img/1.jpg',
                  'sortOrder': 1,
                  'isCover': true,
                },
              ],
            },
          },
        ),
        '/api/itemized-listings/stay': (
          200,
          {
            'success': true,
            'data': {
              'items': [
                {
                  'id': 'tour',
                  'kind': 'Experience',
                  'title': 'Тура',
                  'experience': {'priceAmount': 800, 'capacity': 4},
                },
                {
                  'id': 'room',
                  'kind': 'Accommodation',
                  'title': 'Соба',
                  'accommodation': {
                    'nightlyPriceAmount': 1500,
                    'priceBasis': 'PerPerson',
                    'guestCapacity': 3,
                  },
                },
              ],
            },
          },
        ),
      }),
      act: (bloc) => bloc.add(const ListingDetailsRequested('stay', 'mk')),
      wait: blocWait,
      verify: (bloc) {
        final listing = bloc.state.detailsFor('stay')!;
        expect(bloc.state.detailsStatusFor('stay'), ListingsLoadStatus.loaded);
        expect(listing.providerName, 'Домаќин');
        expect(listing.imageUrls, ['https://img/1.jpg', 'https://img/2.jpg']);
        expect(listing.items.map((i) => i.id), ['tour', 'room']);
        expect(listing.lowestItemPrice, 800);
        expect(listing.bookableItem?.id, 'room');
        expect(listing.bookableItem?.perPerson, isTrue);

        final booking = listing.toBookingListing()!;
        expect(booking.id, '9');
        expect(booking.price, 1500);
        expect(booking.guestCapacity, 3);
        // Reservations can find it by id.
        expect(bloc.state.byId('9')?.slug, 'stay');
      },
    );

    blocTest<PublicListingsBloc, PublicListingsState>(
      'an unknown slug ends in notFound',
      build: () => listingsWith({
        '/api/listings/nope': (
          404,
          {
            'success': false,
            'errors': [
              {'code': 'PUBLIC_LISTING_NOT_FOUND'},
            ],
          },
        ),
      }),
      act: (bloc) => bloc.add(const ListingDetailsRequested('nope', 'mk')),
      wait: blocWait,
      verify: (bloc) => expect(
        bloc.state.detailsStatusFor('nope'),
        ListingsLoadStatus.notFound,
      ),
    );
  });

  group('SupportTicketsBloc', () {
    SupportTicketsBloc ticketsWith((int, Object) response) {
      return SupportTicketsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({'/api/me/tickets': response}),
      );
    }

    const older = {
      'id': '11111111-1111-1111-1111-111111111111',
      'ticketNumber': 'TCK-1',
      'type': 'Payment',
      'status': 'Closed',
      'subject': 'Older',
      'createdAtUtc': '2026-01-01T10:00:00Z',
      'closedAtUtc': '2026-01-03T10:00:00Z',
    };
    const newer = {
      'id': '22222222-2222-2222-2222-222222222222',
      'ticketNumber': 'TCK-2',
      'type': 'Technical',
      'status': 'InProgress',
      'subject': 'Newer',
      'createdAtUtc': '2026-02-01T10:00:00Z',
    };

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'loads the tickets, newest first',
      build: () => ticketsWith((
        200,
        {
          'success': true,
          'data': [older, newer],
        },
      )),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      expect: () => [
        isA<SupportTicketsState>().having(
          (s) => s.status,
          'status',
          SupportTicketsStatus.loading,
        ),
        isA<SupportTicketsState>().having(
          (s) => s.status,
          'status',
          SupportTicketsStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final tickets = bloc.state.tickets;
        expect(tickets.map((t) => t.number), ['TCK-2', 'TCK-1']);
        expect(tickets.first.title, 'Newer');
        expect(tickets.first.status, TicketStatus.inProgress);
        expect(tickets.first.updatedAt, tickets.first.createdAt);
        expect(tickets.last.status, TicketStatus.closed);
        expect(tickets.last.updatedAt, DateTime.utc(2026, 1, 3, 10));
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'reads a ticket as the backend sends it',
      build: () => ticketsWith((
        200,
        {
          'success': true,
          'data': [
            {
              'id': '9ffeb922-7c9c-4c15-9672-239849966ba6',
              'ticketNumber': 'HD-20260826190835-9486',
              'type': 'Other',
              'status': 'Closed',
              'priority': 'Normal',
              'subject': 'asdf',
              'description': 'asdfasdfsafsdafasdfasdf',
              'createdAtUtc': '2026-08-26T19:08:35.015267+00:00',
              'closedAtUtc': '2026-09-15T07:53:40.036639+00:00',
              'assignedTo': null,
              'attachments': <Object>[],
              'messages': [
                {'createdAtUtc': '2026-08-26T19:08:35.015267+00:00'},
                {'createdAtUtc': '2026-09-15T07:51:26.750158+00:00'},
              ],
            },
          ],
          'errors': <Object>[],
          'traceId': null,
        },
      )),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, SupportTicketsStatus.loaded);
        final ticket = bloc.state.tickets.single;
        expect(ticket.number, 'HD-20260826190835-9486');
        expect(ticket.title, 'asdf');
        expect(ticket.description, 'asdfasdfsafsdafasdfasdf');
        expect(ticket.status, TicketStatus.closed);
        expect(ticket.createdAt, DateTime.utc(2026, 8, 26, 19, 8, 35, 15, 267));
        expect(ticket.updatedAt, DateTime.utc(2026, 9, 15, 7, 53, 40, 36, 639));
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'a message after the last change counts as the last update',
      build: () => ticketsWith((
        200,
        {
          'success': true,
          'data': [
            {
              ...newer,
              'messages': [
                {'createdAtUtc': '2026-03-01T10:00:00Z'},
                {'createdAtUtc': '2026-02-15T10:00:00Z'},
              ],
            },
          ],
        },
      )),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(
          bloc.state.tickets.single.updatedAt,
          DateTime.utc(2026, 3, 1, 10),
        );
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'data that isn\'t a list ends in failed',
      build: () =>
          ticketsWith((200, {'success': true, 'data': <String, Object>{}})),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, SupportTicketsStatus.failed);
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'a failed request ends in failed',
      build: () => ticketsWith((401, const {'success': false})),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, SupportTicketsStatus.failed);
        expect(bloc.state.tickets, isEmpty);
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'a reload drops the previous list straight away',
      build: () => ticketsWith((500, const {})),
      seed: () => SupportTicketsState(
        tickets: [SupportTicket.fromJson(older)],
        status: SupportTicketsStatus.loaded,
      ),
      act: (bloc) => bloc.add(const SupportTicketsRequested()),
      wait: blocWait,
      expect: () => [
        isA<SupportTicketsState>()
            .having((s) => s.status, 'status', SupportTicketsStatus.loading)
            .having((s) => s.tickets, 'tickets', isEmpty),
        isA<SupportTicketsState>()
            .having((s) => s.status, 'status', SupportTicketsStatus.failed)
            .having((s) => s.tickets, 'tickets', isEmpty),
      ],
    );

    const detailsId = 'b646d4c2-e887-4969-8f24-5c2c9824107d';
    const detailsPath = '/api/me/tickets/$detailsId';
    const details = {
      'id': detailsId,
      'ticketNumber': 'HD-20260821063731-3332',
      'type': 'Booking',
      'status': 'InProgress',
      'priority': 'High',
      'subject': 'E2E тикет',
      'description': 'Реална локална E2E проверка на кориснички тикет.',
      'createdAtUtc': '2026-08-21T06:37:31.405668+00:00',
      'closedAtUtc': null,
      'attachments': [
        {
          'id': 'm1',
          'originalFileName': 'screenshot.png',
          'contentType': 'image/png',
          'publicUrl': 'https://cdn.test/screenshot.png',
        },
        {'id': 'm2', 'fileName': 'invoice.pdf', 'url': '/media/invoice.pdf'},
      ],
      'messages': [
        {'createdAtUtc': '2026-08-21T06:37:31.405668+00:00'},
        {'createdAtUtc': '2026-08-21T06:37:32.267118+00:00'},
      ],
    };

    SupportTicketsBloc detailsWith((int, Object) response) {
      return SupportTicketsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({detailsPath: response}),
      );
    }

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'loads one ticket\'s details with its attachments',
      build: () => detailsWith((200, {'success': true, 'data': details})),
      act: (bloc) => bloc.add(const SupportTicketDetailsRequested(detailsId)),
      wait: blocWait,
      expect: () => [
        isA<SupportTicketsState>().having(
          (s) => s.detailsStatusFor(detailsId),
          'detailsStatus',
          SupportTicketsStatus.loading,
        ),
        isA<SupportTicketsState>().having(
          (s) => s.detailsStatusFor(detailsId),
          'detailsStatus',
          SupportTicketsStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final ticket = bloc.state.detailsFor(detailsId)!;
        expect(ticket.number, 'HD-20260821063731-3332');
        expect(ticket.category, 'Booking');
        expect(ticket.status, TicketStatus.inProgress);
        expect(
          ticket.updatedAt,
          DateTime.utc(2026, 8, 21, 6, 37, 32, 267, 118),
        );
        final [image, document] = ticket.attachments;
        expect(image.type, SupportAttachmentType.image);
        expect(image.fileName, 'screenshot.png');
        expect(image.url, 'https://cdn.test/screenshot.png');
        expect(document.type, SupportAttachmentType.document);
        expect(document.url, endsWith('/media/invoice.pdf'));
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'an unknown ticket ends in notFound',
      build: () => detailsWith((404, const {'success': false})),
      act: (bloc) => bloc.add(const SupportTicketDetailsRequested(detailsId)),
      wait: blocWait,
      verify: (bloc) {
        expect(
          bloc.state.detailsStatusFor(detailsId),
          SupportTicketsStatus.notFound,
        );
        expect(bloc.state.detailsFor(detailsId), isNull);
      },
    );

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'a failed reload keeps the details already shown',
      build: () => detailsWith((500, const {})),
      seed: () => SupportTicketsState(
        details: {detailsId: SupportTicket.fromJson(details)},
        detailsStatus: {detailsId: SupportTicketsStatus.loaded},
      ),
      act: (bloc) => bloc.add(const SupportTicketDetailsRequested(detailsId)),
      wait: blocWait,
      verify: (bloc) {
        expect(
          bloc.state.detailsStatusFor(detailsId),
          SupportTicketsStatus.failed,
        );
        expect(bloc.state.detailsFor(detailsId)?.title, 'E2E тикет');
      },
    );

    group('creating', () {
      late _FakeAdapter adapter;
      SupportTicketsBloc build(Map<String, (int, Object)> responses) {
        adapter = _FakeAdapter(responses);
        return SupportTicketsBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
        );
      }

      const created = {
        'id': '33333333-3333-3333-3333-333333333333',
        'ticketNumber': 'TCK-9',
        'type': 'Booking',
        'status': 'Open',
        'subject': 'Не можам да откажам',
        'description': 'Копчето за откажување не работи.',
        'createdAtUtc': '2026-12-26T10:00:00Z',
      };

      blocTest<SupportTicketsBloc, SupportTicketsState>(
        'sends the ticket as the website does and shows it first',
        wait: blocWait,
        build: () => build({
          '/api/me/tickets': (200, {'success': true, 'data': created}),
        }),
        act: (bloc) => bloc.add(
          const SupportTicketCreated(
            category: 'Booking',
            title: ' Не можам да откажам ',
            description: 'Копчето за откажување не работи.',
          ),
        ),
        verify: (bloc) {
          final request = adapter.requests.single;
          expect(request.method, 'POST');
          final body = request.data as Map<String, Object?>;
          expect(body['type'], 'Booking');
          expect(body['priority'], 'Normal');
          expect(body['subject'], 'Не можам да откажам');
          expect(body['attachmentMediaAssetIds'], isEmpty);
          expect(bloc.state.create.status, TicketCreateStatus.created);
          expect(bloc.state.create.ticketId, created['id']);
          expect(bloc.state.tickets.first.number, 'TCK-9');
          expect(
            bloc.state.detailsStatusFor(created['id']!),
            SupportTicketsStatus.loaded,
          );
        },
      );

      blocTest<SupportTicketsBloc, SupportTicketsState>(
        'a refused ticket keeps the list and reports the error',
        wait: blocWait,
        build: () => build({
          '/api/me/tickets': (
            400,
            {
              'success': false,
              'errors': [
                {'code': 'VALIDATION_ERROR', 'field': 'subject'},
              ],
            },
          ),
        }),
        act: (bloc) => bloc.add(
          const SupportTicketCreated(
            category: 'Other',
            title: 'Ааа',
            description: 'Нешто не е во ред.',
          ),
        ),
        verify: (bloc) {
          expect(bloc.state.create.status, TicketCreateStatus.failed);
          expect(bloc.state.create.error, isNotNull);
          expect(bloc.state.create.attachmentFailed, isFalse);
          expect(bloc.state.tickets, isEmpty);
        },
      );

      blocTest<SupportTicketsBloc, SupportTicketsState>(
        'an attachment that can\'t be read stops before the ticket is sent',
        wait: blocWait,
        build: () => build(const {}),
        act: (bloc) => bloc.add(
          const SupportTicketCreated(
            category: 'Technical',
            title: 'Слика',
            description: 'Види ја сликата во прилог.',
            attachment: SupportAttachment(
              fileName: 'missing.png',
              localPath: 'Z:/does/not/exist.png',
              type: SupportAttachmentType.image,
            ),
          ),
        ),
        verify: (bloc) {
          expect(adapter.requests, isEmpty);
          expect(bloc.state.create.status, TicketCreateStatus.failed);
          expect(bloc.state.create.attachmentFailed, isTrue);
        },
      );
    });
  });

  group('NotificationsBloc', () {
    NotificationsBloc notificationsWith((int, Object) response) {
      return NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({
            '/api/me/notifications': response,
          }),
      );
    }

    const read = {
      'id': '85113d40-b944-44f8-84f0-c854565e7e81',
      'type': 'Booking',
      'title': 'Резервацијата е потврдена',
      'body':
          'Потврдена е резервацијата за Работилница за традиционално сирење.',
      'linkUrl': '/bookings/a3fbcd24-d96d-4aa9-96a3-2b831920b30f',
      'readAtUtc': '2026-10-06T11:27:22.047409+00:00',
      'dismissedAtUtc': null,
      'createdAtUtc': '2026-10-01T16:07:00.846648+00:00',
    };
    const unread = {
      'id': 'n2',
      'type': 'Message',
      'title': 'Нова порака',
      'body': 'Здраво!',
      'linkUrl': null,
      'readAtUtc': null,
      'dismissedAtUtc': null,
      'createdAtUtc': '2026-10-02T09:00:00Z',
    };
    final dismissed = {
      ...unread,
      'id': 'n3',
      'dismissedAtUtc': '2026-10-03T09:00:00Z',
    };

    blocTest<NotificationsBloc, NotificationsState>(
      'loads the notifications, newest first, without dismissed ones',
      build: () => notificationsWith((
        200,
        {
          'success': true,
          'data': [read, unread, dismissed],
          'errors': <Object>[],
          'traceId': null,
        },
      )),
      act: (bloc) => bloc.add(const NotificationsRequested()),
      wait: blocWait,
      expect: () => [
        isA<NotificationsState>().having(
          (s) => s.status,
          'status',
          NotificationsStatus.loading,
        ),
        isA<NotificationsState>().having(
          (s) => s.status,
          'status',
          NotificationsStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final notifications = bloc.state.notifications;
        expect(notifications.map((n) => n.id), ['n2', read['id']]);
        expect(bloc.state.unreadCount, 1);
        final booking = notifications.last;
        expect(booking.title, 'Резервацијата е потврдена');
        expect(booking.message, read['body']);
        expect(booking.isRead, isTrue);
        expect(booking.type, 'Booking');
        expect(booking.linkUrl, read['linkUrl']);
        expect(
          booking.timestamp,
          DateTime.utc(2026, 10, 1, 16, 7, 0, 846, 648),
        );
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'a failed request ends in failed',
      build: () => notificationsWith((401, const {'success': false})),
      act: (bloc) => bloc.add(const NotificationsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, NotificationsStatus.failed);
        expect(bloc.state.notifications, isEmpty);
      },
    );

    test(
      'tapping an unread notification marks it read on the backend',
      () async {
        final adapter = _FakeAdapter({
          '/api/me/notifications/n2/read': (
            200,
            {
              'success': true,
              'data': {
                ...unread,
                'readAtUtc': '2026-10-06T11:27:22.047409+00:00',
              },
              'errors': <Object>[],
              'traceId': null,
            },
          ),
        });
        final bloc = NotificationsBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
        );
        bloc.emit(
          NotificationsState(
            notifications: [NotificationItem.fromJson(unread)],
            status: NotificationsStatus.loaded,
          ),
        );
        bloc.add(const NotificationRead('n2'));
        // Read straight away, before the backend answers.
        final shown = await bloc.stream.first;
        expect(shown.unreadCount, 0);
        await bloc.stream.first;
        expect(bloc.state.notifications.single.isRead, isTrue);
        expect(bloc.state.status, NotificationsStatus.loaded);
        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/api/me/notifications/n2/read');
        await bloc.close();
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'if the backend refuses, it shows as unread again',
      build: () => notificationsWith((500, const {})),
      seed: () => NotificationsState(
        notifications: [NotificationItem.fromJson(unread)],
        status: NotificationsStatus.loaded,
      ),
      act: (bloc) => bloc.add(const NotificationRead('n2')),
      wait: blocWait,
      expect: () => [
        isA<NotificationsState>().having((s) => s.unreadCount, 'unread', 0),
        isA<NotificationsState>().having((s) => s.unreadCount, 'unread', 1),
      ],
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'an already read notification isn\'t sent again',
      build: () => notificationsWith((500, const {})),
      seed: () => NotificationsState(
        notifications: [NotificationItem.fromJson(read)],
        status: NotificationsStatus.loaded,
      ),
      act: (bloc) => bloc.add(NotificationRead(read['id']!)),
      wait: blocWait,
      expect: () => <Object>[],
    );
  });

  group('NotificationsBloc mark all as read', () {
    const readAllPath = '/api/me/notifications/read-all';
    const first = {
      'id': 'a',
      'title': 'A',
      'body': '',
      'readAtUtc': null,
      'createdAtUtc': '2026-10-02T09:00:00Z',
    };
    const second = {
      'id': 'b',
      'title': 'B',
      'body': '',
      'readAtUtc': '2026-10-02T10:00:00Z',
      'createdAtUtc': '2026-10-01T09:00:00Z',
    };
    final seeded = NotificationsState(
      notifications: [
        NotificationItem.fromJson(first),
        NotificationItem.fromJson(second),
      ],
      status: NotificationsStatus.loaded,
      serverUnreadCount: 1,
    );

    test('marks every notification read on the backend', () async {
      final adapter = _FakeAdapter({
        readAllPath: (
          200,
          {
            'success': true,
            'data': {'count': 1},
            'errors': <Object>[],
            'traceId': null,
          },
        ),
      });
      final bloc = NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = adapter,
      );
      bloc.emit(seeded);
      bloc.add(const AllNotificationsRead());
      final shown = await bloc.stream.first;
      expect(shown.notifications.every((n) => n.isRead), isTrue);
      expect(shown.unreadCount, 0);
      await Future<void>.delayed(blocStep);
      expect(bloc.state.unreadCount, 0);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, readAllPath);
      await bloc.close();
    });

    blocTest<NotificationsBloc, NotificationsState>(
      'if the backend refuses, the unread ones show as unread again',
      build: () => NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({readAllPath: (500, const {})}),
      ),
      seed: () => seeded,
      act: (bloc) => bloc.add(const AllNotificationsRead()),
      wait: blocWait,
      expect: () => [
        isA<NotificationsState>().having((s) => s.unreadCount, 'unread', 0),
        isA<NotificationsState>().having((s) => s.unreadCount, 'unread', 1),
      ],
      verify: (bloc) {
        final [a, b] = bloc.state.notifications;
        expect(a.isRead, isFalse);
        expect(b.isRead, isTrue);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'nothing is sent when nothing is unread',
      build: () => NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({}),
      ),
      seed: () => NotificationsState(
        notifications: [NotificationItem.fromJson(second)],
        status: NotificationsStatus.loaded,
        serverUnreadCount: 0,
      ),
      act: (bloc) => bloc.add(const AllNotificationsRead()),
      wait: blocWait,
      expect: () => <Object>[],
    );

    late _FakeAdapter dismissAdapter;
    NotificationsBloc dismissing((int, Object) response) {
      dismissAdapter = _FakeAdapter({'/api/me/notifications/a': response});
      return NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = dismissAdapter,
      );
    }

    blocTest<NotificationsBloc, NotificationsState>(
      'swiping one away removes it and archives it on the backend',
      build: () => dismissing((
        200,
        {'success': true, 'data': null, 'errors': <Object>[]},
      )),
      seed: () => seeded,
      act: (bloc) => bloc.add(const NotificationDismissed('a')),
      wait: blocWait,
      expect: () => [
        isA<NotificationsState>()
            .having((s) => s.notifications.map((n) => n.id), 'ids', ['b'])
            .having((s) => s.unreadCount, 'unread', 0),
      ],
      verify: (_) {
        final request = dismissAdapter.requests.single;
        expect(request.method, 'DELETE');
        expect(request.path, '/api/me/notifications/a');
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'if the backend refuses, it comes back where it was',
      build: () => dismissing((500, const {})),
      seed: () => seeded,
      act: (bloc) => bloc.add(const NotificationDismissed('a')),
      wait: blocWait,
      expect: () => [
        isA<NotificationsState>().having((s) => s.unreadCount, 'unread', 0),
        isA<NotificationsState>()
            .having((s) => s.notifications.map((n) => n.id), 'ids', ['a', 'b'])
            .having((s) => s.unreadCount, 'unread', 1),
      ],
    );
  });

  group('NotificationsBloc unread count', () {
    const countPath = '/api/me/notifications/unread-count';
    const listPath = '/api/me/notifications';
    const unread = {
      'id': 'n1',
      'title': 'Нова порака',
      'body': 'Здраво!',
      'readAtUtc': null,
      'createdAtUtc': '2026-10-02T09:00:00Z',
    };

    NotificationsBloc notificationsWith(Map<String, (int, Object)> responses) {
      return NotificationsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter(responses),
      );
    }

    blocTest<NotificationsBloc, NotificationsState>(
      'the backend\'s count is the unread count',
      build: () => notificationsWith({
        listPath: (
          200,
          {
            'success': true,
            'data': [unread],
          },
        ),
        countPath: (
          200,
          {
            'success': true,
            'data': {'count': 7},
            'errors': <Object>[],
            'traceId': null,
          },
        ),
      }),
      act: (bloc) => bloc
        ..add(const NotificationsRequested())
        ..add(const UnreadNotificationsCountRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, NotificationsStatus.loaded);
        expect(bloc.state.serverUnreadCount, 7);
        expect(bloc.state.unreadCount, 7);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'a failed count falls back to counting the list',
      build: () => notificationsWith({
        listPath: (
          200,
          {
            'success': true,
            'data': [unread],
          },
        ),
        countPath: (500, const {}),
      }),
      act: (bloc) => bloc
        ..add(const NotificationsRequested())
        ..add(const UnreadNotificationsCountRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.serverUnreadCount, isNull);
        expect(bloc.state.unreadCount, 1);
      },
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'reading a notification lowers the backend\'s count',
      build: () => notificationsWith({
        '/api/me/notifications/n1/read': (
          200,
          {
            'success': true,
            'data': {...unread, 'readAtUtc': '2026-10-06T11:27:22Z'},
          },
        ),
      }),
      wait: blocWait,
      seed: () => NotificationsState(
        notifications: [NotificationItem.fromJson(unread)],
        status: NotificationsStatus.loaded,
        serverUnreadCount: 3,
      ),
      act: (bloc) => bloc.add(const NotificationRead('n1')),
      verify: (bloc) => expect(bloc.state.unreadCount, 2),
    );

    blocTest<NotificationsBloc, NotificationsState>(
      'a list reload clears the count from before',
      build: () => notificationsWith({}),
      seed: () => NotificationsState(serverUnreadCount: 3),
      act: (bloc) => bloc.add(const NotificationsRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, NotificationsStatus.failed);
        expect(bloc.state.serverUnreadCount, isNull);
      },
    );
  });

  group('AmenitiesBloc', () {
    blocTest<AmenitiesBloc, AmenitiesState>(
      'loads the amenities in the requested language',
      build: () {
        final dio = Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({
            '/api/amenities': (
              200,
              {
                'success': true,
                'data': [
                  {'id': 'a1', 'code': 'wi-fi', 'name': 'Wi-Fi'},
                  {'id': 'a2', 'code': 'new-thing', 'name': 'Ново'},
                ],
              },
            ),
          });
        return AmenitiesBloc(dio: dio);
      },
      act: (bloc) => bloc.add(const AmenitiesRequested('en')),
      wait: blocWait,
      expect: () => [
        isA<AmenitiesState>().having(
          (s) => s.status,
          'status',
          AmenitiesStatus.loading,
        ),
        isA<AmenitiesState>().having(
          (s) => s.status,
          'status',
          AmenitiesStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final state = bloc.state;
        expect(state.amenities.map((a) => a.code), ['wi-fi', 'new-thing']);
        expect(state.amenities.first.emoji, '📶');
        expect(state.amenities.last.emoji, isNotEmpty);
        expect(state.needsLoadFor('en'), isFalse);
        expect(state.needsLoadFor('mk'), isTrue);
      },
    );

    blocTest<AmenitiesBloc, AmenitiesState>(
      'a failed request ends in failed',
      build: () => AmenitiesBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = _FakeAdapter({}),
      ),
      act: (bloc) => bloc.add(const AmenitiesRequested('mk')),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.status, AmenitiesStatus.failed);
        expect(bloc.state.needsLoadFor('mk'), isTrue);
      },
    );
  });

  group('CategoriesBloc', () {
    CategoriesBloc categoriesWith(Map<String, (int, Object)> responses) {
      final dio = Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = _FakeAdapter(responses);
      return CategoriesBloc(dio: dio);
    }

    const categoriesResponse = {
      'success': true,
      'data': [
        {
          'id': 'stay',
          'parentCategoryId': null,
          'code': 'rural-stay',
          'name': 'Сместување',
        },
        {
          'id': 'rooms',
          'parentCategoryId': 'stay',
          'code': 'rooms',
          'name': 'Соби',
        },
        {
          'id': 'new',
          'parentCategoryId': null,
          'code': 'something-new',
          'name': 'Ново',
        },
      ],
    };

    blocTest<CategoriesBloc, CategoriesState>(
      'loads the categories; Home shows only the top-level ones',
      build: () =>
          categoriesWith({'/api/categories': (200, categoriesResponse)}),
      act: (bloc) => bloc.add(const CategoriesRequested('mk')),
      wait: blocWait,
      expect: () => [
        isA<CategoriesState>().having(
          (s) => s.status,
          'status',
          CategoriesStatus.loading,
        ),
        isA<CategoriesState>().having(
          (s) => s.status,
          'status',
          CategoriesStatus.loaded,
        ),
      ],
      verify: (bloc) {
        final state = bloc.state;
        expect(state.languageCode, 'mk');
        expect(state.categories, hasLength(3));
        expect(state.topLevel.map((c) => c.name), ['Сместување', 'Ново']);
        expect(state.topLevel.first.emoji, '🏠');
        // Unknown codes still get an emoji.
        expect(state.topLevel.last.emoji, isNotEmpty);
        expect(state.needsLoadFor('mk'), isFalse);
        expect(state.needsLoadFor('en'), isTrue);
      },
    );

    blocTest<CategoriesBloc, CategoriesState>(
      'a failed request ends in failed and can be retried',
      build: () => categoriesWith({}),
      act: (bloc) => bloc.add(const CategoriesRequested('mk')),
      wait: blocWait,
      expect: () => [
        isA<CategoriesState>().having(
          (s) => s.status,
          'status',
          CategoriesStatus.loading,
        ),
        isA<CategoriesState>()
            .having((s) => s.status, 'status', CategoriesStatus.failed)
            .having((s) => s.error, 'error', isNotNull),
      ],
      verify: (bloc) {
        expect(bloc.state.needsLoadFor('mk'), isTrue);
      },
    );
  });

  group('AuthBloc', () {
    late _FakeTokenStorage tokens;
    setUp(() => tokens = _FakeTokenStorage());

    AuthBloc authWith(Map<String, (int, Object)> responses) {
      final dio = Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = _FakeAdapter(responses);
      return AuthBloc(dio: dio, tokenStorage: tokens);
    }

    const userJson = {
      'id': 'u1',
      'email': 'ana@example.com',
      'roles': ['Provider'],
    };

    blocTest<AuthBloc, AuthState>(
      'login stores the tokens and signs the user in',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/login': (
          200,
          {
            'success': true,
            'data': {
              'accessToken': 'access',
              'refreshToken': 'refresh',
              'user': userJson,
            },
          },
        ),
      }),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: ' ana@example.com ', password: 'pw'),
      ),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.succeeded);
        expect(bloc.state.user!.role, UserRole.owner);
        expect(tokens.access, 'access');
        expect(tokens.refresh, 'refresh');
      },
    );

    group('profile and language', () {
      late _FakeAdapter adapter;
      final signedIn = AuthUser.fromJson(const {
        'id': 'u1',
        'email': 'ana@example.com',
        'roles': ['Buyer'],
        'firstName': 'Ана',
        'lastName': 'Петрова',
        'phone': '070111222',
        'preferredCurrencyCode': 'EUR',
        'preferredLanguage': 'mk',
        'city': {
          'settlementId': 's9',
          'name': 'Охрид',
          'municipalityName': 'Охрид',
        },
      });
      Map<String, Object?> body(int i) =>
          adapter.requests[i].data as Map<String, Object?>;

      AuthBloc build(Map<String, (int, Object)> responses) {
        adapter = _FakeAdapter(responses);
        return AuthBloc(
          dio: Dio(BaseOptions(baseUrl: 'https://test'))
            ..httpClientAdapter = adapter,
          tokenStorage: tokens,
        );
      }

      blocTest<AuthBloc, AuthState>(
        'saving the profile sends the split name and keeps the rest',
        wait: blocWait,
        build: () => build({
          '/api/users/me': (
            200,
            {
              'success': true,
              'data': {
                'id': 'u1',
                'email': 'ana@example.com',
                'roles': ['Buyer'],
                'firstName': 'Ана',
                'lastName': 'Петрова Николова',
                'phone': '070999888',
              },
            },
          ),
        }),
        seed: () => AuthState(user: signedIn),
        act: (bloc) => bloc.add(
          const AuthProfileUpdateRequested(
            fullName: ' Ана  Петрова Николова ',
            phone: ' 070999888 ',
          ),
        ),
        verify: (bloc) {
          expect(adapter.requests.single.method, 'PUT');
          expect(body(0), {
            'firstName': 'Ана',
            'lastName': 'Петрова Николова',
            'displayName': null,
            'phone': '070999888',
            'preferredCurrencyCode': 'EUR',
            'settlementId': 's9',
          });
          expect(bloc.state.operation, AuthOperation.updateProfile);
          expect(bloc.state.status, AuthOperationStatus.succeeded);
          expect(bloc.state.user!.lastName, 'Петрова Николова');
          expect(bloc.state.user!.phone, '070999888');
        },
      );

      blocTest<AuthBloc, AuthState>(
        'a refused profile save keeps the user and reports the error',
        wait: blocWait,
        build: () => build({
          '/api/users/me': (
            400,
            {
              'success': false,
              'errors': [
                {'code': 'VALIDATION_ERROR', 'field': 'phone'},
              ],
            },
          ),
        }),
        seed: () => AuthState(user: signedIn),
        act: (bloc) => bloc.add(
          const AuthProfileUpdateRequested(fullName: 'Ана', phone: 'x'),
        ),
        verify: (bloc) {
          expect(bloc.state.status, AuthOperationStatus.failed);
          expect(bloc.state.error, isNotNull);
          expect(bloc.state.user!.phone, '070111222');
        },
      );

      blocTest<AuthBloc, AuthState>(
        'a new language is saved on the backend',
        wait: blocWait,
        build: () => build({
          '/api/users/me/language': (
            200,
            {
              'success': true,
              'data': {
                'id': 'u1',
                'email': 'ana@example.com',
                'roles': ['Buyer'],
                'preferredLanguage': 'en',
              },
            },
          ),
        }),
        seed: () => AuthState(user: signedIn),
        act: (bloc) => bloc.add(const AuthPreferredLanguageChanged('en')),
        verify: (bloc) {
          expect(adapter.requests.single.method, 'PUT');
          expect(body(0), {'languageCode': 'en'});
          expect(bloc.state.user!.preferredLanguage, 'en');
        },
      );

      blocTest<AuthBloc, AuthState>(
        'the same language, Albanian, or nobody signed in sends nothing',
        wait: blocWait,
        build: () => build(const {}),
        seed: () => AuthState(user: signedIn),
        act: (bloc) => bloc
          ..add(const AuthPreferredLanguageChanged('mk'))
          ..add(const AuthPreferredLanguageChanged('sq')),
        verify: (_) => expect(adapter.requests, isEmpty),
      );

      blocTest<AuthBloc, AuthState>(
        'signed out: no language request',
        wait: blocWait,
        build: () => build(const {}),
        act: (bloc) => bloc.add(const AuthPreferredLanguageChanged('en')),
        verify: (_) => expect(adapter.requests, isEmpty),
      );
    });

    blocTest<AuthBloc, AuthState>(
      'admin accounts are refused and their tokens are not stored',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/login': (
          200,
          {
            'success': true,
            'data': {
              'accessToken': 'access',
              'refreshToken': 'refresh',
              'user': {
                'id': 'a1',
                'email': 'admin@example.com',
                'roles': ['Admin'],
              },
            },
          },
        ),
        '/api/auth/logout': (200, {'success': true}),
      }),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'admin@example.com', password: 'pw'),
      ),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(bloc.state.isLoggedIn, isFalse);
        expect(tokens.access, isNull);
        expect(tokens.refresh, isNull);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'a saved admin session is not restored',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/users/me': (
          200,
          {
            'success': true,
            'data': {
              'id': 'a1',
              'email': 'admin@example.com',
              'roles': ['Admin'],
            },
          },
        ),
        '/api/auth/logout': (200, {'success': true}),
      }),
      setUp: () {
        tokens.access = 'access';
        tokens.refresh = 'refresh';
      },
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(bloc.state.isLoggedIn, isFalse);
        expect(tokens.refresh, isNull);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'wrong credentials fail with an unauthorized error',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/login': (
          401,
          {
            'success': false,
            'errors': [
              {'code': 'AUTH_INVALID_CREDENTIALS', 'message': 'Invalid.'},
            ],
          },
        ),
      }),
      act: (bloc) =>
          bloc.add(const AuthLoginRequested(email: 'a@b.c', password: 'x')),
      verify: (bloc) {
        expect(bloc.state.operation, AuthOperation.login);
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(bloc.state.error!.kind, ApiErrorKind.unauthorized);
        expect(bloc.state.isLoggedIn, isFalse);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'registration reports whether email verification is needed',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/register/buyer': (
          200,
          {
            'success': true,
            'data': {'userId': 'u2', 'emailVerificationRequired': true},
          },
        ),
      }),
      act: (bloc) => bloc.add(
        const AuthRegistrationRequested(
          role: UserRole.buyer,
          firstName: 'Ана',
          lastName: 'Трајковска',
          email: 'ana@example.com',
          phone: '+38970123456',
          password: 'Secret1!',
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.succeeded);
        expect(bloc.state.emailVerificationRequired, isTrue);
        expect(bloc.state.isLoggedIn, isFalse);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'restoring a saved session loads the user',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/users/me': (200, {'success': true, 'data': userJson}),
      }),
      setUp: () {
        tokens.access = 'access';
        tokens.refresh = 'refresh';
      },
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.succeeded);
        expect(bloc.state.user!.role, UserRole.owner);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'restoring without saved tokens fails without a request',
      build: () => authWith({}),
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      verify: (bloc) {
        expect(bloc.state.operation, AuthOperation.restoreSession);
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(bloc.state.isLoggedIn, isFalse);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'forgot password and reset password succeed',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/forgot-password': (200, {'success': true}),
        '/api/auth/reset-password': (200, {'success': true}),
      }),
      act: (bloc) async {
        // Wait for each request to finish, not a fixed time: a fixed
        // delay made this test fail on slower runs.
        Future<void> finished(AuthOperation operation) => bloc.stream
            .firstWhere(
              (s) =>
                  s.operation == operation &&
                  s.status != AuthOperationStatus.inProgress,
            )
            .timeout(const Duration(seconds: 5));

        final codeSent = finished(AuthOperation.requestPasswordReset);
        bloc.add(const AuthPasswordResetCodeRequested('ana@example.com'));
        await codeSent;
        expect(bloc.state.operation, AuthOperation.requestPasswordReset);
        expect(bloc.state.status, AuthOperationStatus.succeeded);

        final reset = finished(AuthOperation.resetPassword);
        bloc.add(
          const AuthPasswordResetRequested(
            email: 'ana@example.com',
            code: '123456',
            newPassword: 'Secret1!',
          ),
        );
        await reset;
      },
      verify: (bloc) {
        expect(bloc.state.operation, AuthOperation.resetPassword);
        expect(bloc.state.status, AuthOperationStatus.succeeded);
        expect(bloc.state.isLoggedIn, isFalse);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'an unverified email is reported by its error code',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({
        '/api/auth/login': (
          403,
          {
            'success': false,
            'errors': [
              {'code': 'AUTH_EMAIL_NOT_VERIFIED', 'message': 'Not verified.'},
            ],
          },
        ),
      }),
      act: (bloc) =>
          bloc.add(const AuthLoginRequested(email: 'a@b.c', password: 'x')),
      verify: (bloc) {
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(
          bloc.state.error!.hasErrorCode('AUTH_EMAIL_NOT_VERIFIED'),
          isTrue,
        );
      },
    );

    blocTest<AuthBloc, AuthState>(
      'logout clears the user and the tokens, even if the request fails',
      // The handlers await the (fake) HTTP request.
      wait: blocWait,
      build: () => authWith({}),
      seed: () => AuthState(user: _user()),
      setUp: () => tokens.refresh = 'refresh',
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      verify: (bloc) {
        expect(bloc.state.isLoggedIn, isFalse);
        expect(tokens.refresh, isNull);
      },
    );
  });
}

AuthUser _user() => AuthUser.fromJson(const {
  'id': 'u1',
  'email': 'ana@example.com',
  'roles': ['Buyer'],
});

class _FakeTokenStorage implements TokenStorage {
  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

/// Answers each path with a fixed (status, JSON body); unknown paths 500.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final Map<String, (int, Object)> responses;

  /// Every request made, in order.
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = responses[options.path] ?? (500, const {});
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
