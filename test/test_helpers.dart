import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests draw text in a placeholder font where every letter is a full
/// square, which makes everything look far too wide. Call once (in
/// `setUpAll`) to use the app's real font so text widths match the phone.
Future<void> loadAppFonts() async {
  final montserrat = FontLoader('Montserrat');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('fonts/Montserrat-$weight.ttf').readAsBytesSync();
    montserrat.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await montserrat.load();
}

/// Answers the app's API calls in tests (see `flutter_test_config.dart`).
/// Unknown paths get a 404.
class FakeBackendAdapter implements HttpClientAdapter {
  static const Map<String, Object> responses = {
    '/api/provider-profile/me': {
      'success': true,
      'data': {
        'status': 'Rejected',
        'rejectionReason': 'Недостасува телефон.',
        'businessName': 'Куќа Марко',
        'slug': 'kuka-marko',
        'translations': [],
        'legalType': 'Individual',
        'responsiblePerson': 'Марко Стојанов',
        'contactEmail': 'marko@example.com',
        'contactPhone': '',
        'companyAddress': 'Маврово',
        'additionalContacts': [],
      },
    },
    '/api/me/tickets/ticket-1': {
      'success': true,
      'data': {
        'id': 'ticket-1',
        'ticketNumber': 'TCK-1',
        'type': 'Booking',
        'status': 'Open',
        'subject': 'Прашање за резервација',
        'description': 'Дали може доцна пристигнување?',
        'createdAtUtc': '2026-12-20T09:00:00Z',
        'attachments': [],
        'messages': [],
      },
    },
    '/api/me/tickets': {
      'success': true,
      'data': [
        {
          'id': 'ticket-1',
          'ticketNumber': 'TCK-1',
          'type': 'Booking',
          'status': 'Open',
          'subject': 'Прашање за резервација',
          'description': 'Дали може доцна пристигнување?',
          'createdAtUtc': '2026-12-20T09:00:00Z',
        },
      ],
    },
    // Figma's three example banners (one with a listing link).
    '/api/banners': {
      'success': true,
      'data': [
        {
          'id': 'b1',
          'title': 'До 20% попуст на избрани понуди',
          'ctaLabel': 'Погледни ги →',
          'ctaUrl': '/listings',
        },
        {
          'id': 'b2',
          'title': 'Нови понуди оваа недела',
          'text': 'Истражете ги новите места.',
        },
        {
          'id': 'b3',
          'title': 'Омилено на гостите: Villa Zdravkovski',
          'ctaLabel': 'Резервирај →',
          'ctaUrl': '/listings/villa-zdravkovski',
        },
      ],
    },
    '/api/categories': {
      'success': true,
      'data': [
        {'id': 'c1', 'code': 'rural-stay', 'name': 'Сместување'},
        {'id': 'c2', 'code': 'gastronomy', 'name': 'Гастрономија'},
        {'id': 'c3', 'code': 'food-tasting', 'name': 'Понуда на храна'},
        {'id': 'c4', 'code': 'nature-activities', 'name': 'Активности'},
        {'id': 'c5', 'code': 'svc-0050', 'name': 'Продавница'},
        {'id': 'c6', 'parentCategoryId': 'c1', 'code': 'rooms', 'name': 'Соби'},
      ],
    },
    '/api/amenities': {
      'success': true,
      'data': [
        {'id': 'a1', 'code': 'parking', 'name': 'Паркинг'},
        {'id': 'a2', 'code': 'family-friendly', 'name': 'Погодно за семејства'},
        {
          'id': 'a3',
          'code': 'pets-allowed',
          'name': 'Домашни миленици дозволени',
        },
        {'id': 'a4', 'code': 'guide', 'name': 'Водич'},
        {'id': 'a5', 'code': 'meal-included', 'name': 'Оброк вклучен'},
        {
          'id': 'a6',
          'code': 'accessible',
          'name': 'Пристапно за лица со попреченост',
        },
        {'id': 'a7', 'code': 'wi-fi', 'name': 'Wi-Fi'},
        {'id': 'a8', 'code': 'toilet', 'name': 'Тоалет'},
      ],
    },
    '/api/chat/conversations': {
      'success': true,
      'data': [
        {
          'id': 'conv-1',
          'buyerUserId': 'buyer-1',
          'providerProfileId': 'provider-1',
          'bookingId': null,
          'title': 'Убав локален бизнис',
          'buyerDisplayName': 'Local Buyer',
          'providerDisplayName': 'Local Provider',
          'status': 'Open',
          'startedAtUtc': '2026-07-22T13:56:19.913761+00:00',
          'lastMessageAtUtc': '2026-09-16T21:39:25.265009+00:00',
          'unreadCount': 2,
          'lastMessageBody':
              'До каде сте, ако треба нешто слободно може да пишете.',
          'bookingContexts': [],
        },
      ],
    },
    '/api/chat/conversations/conv-1': {
      'success': true,
      'data': {
        'id': 'conv-1',
        'buyerUserId': 'buyer-1',
        'title': 'Убав локален бизнис',
        'buyerDisplayName': 'Local Buyer',
        'providerDisplayName': 'Local Provider',
        'status': 'Open',
        'startedAtUtc': '2026-07-22T13:56:19.913761+00:00',
        'lastMessageAtUtc': '2026-09-16T21:39:25.265009+00:00',
        'unreadCount': 2,
        'messages': {
          'items': [
            {
              'id': 'm2',
              'conversationId': 'conv-1',
              'senderUserId': 'provider-user-1',
              'body':
                  'До каде сте, ако треба нешто слободно може да пишете. '
                  'Имаме и паркинг и појадок вклучен во цената.',
              'createdAtUtc': '2026-09-16T21:39:25.265009+00:00',
              'deletedAtUtc': null,
            },
            {
              'id': 'm1',
              'conversationId': 'conv-1',
              'senderUserId': 'buyer-1',
              'body': 'Здраво, дали има слободно за викендов?',
              'createdAtUtc': '2026-09-16T21:37:16.185131+00:00',
              'deletedAtUtc': '2026-09-16T21:38:00Z',
            },
          ],
          'page': 1,
          'pageSize': 20,
          'totalCount': 2,
          'totalPages': 1,
        },
      },
    },
    '/api/me/notifications/unread-count': {
      'success': true,
      'data': {'count': 3},
    },
    '/api/regions': {
      'success': true,
      'data': [
        // All 8, like the real backend: together they're taller than a
        // bottom sheet may be.
        {'id': 'r1', 'name': 'Пелагониски Регион'},
        {'id': 'r2', 'name': 'Југоисточен Регион'},
        {'id': 'r3', 'name': 'Скопски Регион'},
        {'id': 'r4', 'name': 'Југозападен Регион'},
        {'id': 'r5', 'name': 'Вардарски Регион'},
        {'id': 'r6', 'name': 'Источен Регион'},
        {'id': 'r7', 'name': 'Полошки Регион'},
        {'id': 'r8', 'name': 'Североисточен Регион'},
      ],
    },
    '/api/listings': {
      'success': true,
      'data': {
        'items': [fakeFarmStay, fakeWorkshop],
        'page': 1,
        'pageSize': 20,
        'totalCount': 2,
        'totalPages': 1,
      },
    },
    '/api/listings/test-farm-stay': {
      'success': true,
      'data': {
        ...fakeFarmStay,
        'description': 'Рустикално сместување со домашна храна.',
        'mode': 'Itemized',
        'provider': {'businessName': 'Ранчо Тест'},
        'images': [],
      },
    },
    // The signed-in Provider's bookings: one request waiting, one completed.
    '/api/provider/bookings': {
      'success': true,
      'data': [
        {
          'id': 'pb-1',
          'listingId': 'lx-1',
          'listingTitle': 'Куќа кај Мирка',
          'status': 'Pending',
          'mode': 'Itemized',
          'participantSnapshot': {'buyerDisplayName': 'Ана Петрова'},
          'priceAmountSnapshot': 2000,
          'createdAtUtc': '2027-04-01T10:00:00Z',
          'items': [
            {
              'kind': 'Accommodation',
              'arrivalDate': '2027-05-01',
              'departureDate': '2027-05-03',
              'participantCount': 2,
            },
          ],
        },
        {
          'id': 'pb-3',
          'listingId': 'lx-1',
          'listingTitle': 'Куќа кај Мирка',
          'status': 'Confirmed',
          'mode': 'Itemized',
          'participantSnapshot': {'buyerDisplayName': 'Јана Трајкова'},
          'createdAtUtc': '2027-04-02T10:00:00Z',
          'items': [
            {
              'kind': 'Accommodation',
              'arrivalDate': '2099-06-01',
              'departureDate': '2099-06-04',
              'participantCount': 3,
            },
          ],
        },
        {
          'id': 'pb-4',
          'listingId': 'lx-1',
          'listingTitle': 'Куќа кај Мирка',
          'status': 'Confirmed',
          'mode': 'Itemized',
          'version': 3,
          'participantSnapshot': {'buyerDisplayName': 'Стефан Ристов'},
          'createdAtUtc': '2026-08-01T10:00:00Z',
          'items': [
            {
              'id': 'pb-4-i1',
              'version': 1,
              'outcome': null,
              'kind': 'Accommodation',
              'arrivalDate': '2026-09-10',
              'departureDate': '2026-09-12',
              'endUtc': '2026-09-12T10:00:00Z',
              'participantCount': 2,
            },
          ],
        },
        {
          'id': 'pb-2',
          'listingId': 'lx-1',
          'listingTitle': 'Куќа кај Мирка',
          'status': 'Completed',
          'mode': 'Itemized',
          'participantSnapshot': {'buyerDisplayName': 'Петар Илиев'},
          'createdAtUtc': '2026-09-01T10:00:00Z',
          'items': [
            {
              'id': 'pb-2-i1',
              'outcome': 'Completed',
              'reviewDeadlineUtc': '2099-01-01T00:00:00Z',
              'providerGuestReview': null,
              'kind': 'Accommodation',
              'arrivalDate': '2026-10-01',
              'departureDate': '2026-10-03',
              'participantCount': 1,
            },
          ],
        },
      ],
    },
    // The signed-in Provider's listings (`view=active`): 2 published,
    // 1 sent for review, 1 draft.
    '/api/provider/itemized-listings/page': {
      'success': true,
      'data': {
        'page': {
          'items': [
            {
              'id': 'pl-1',
              'title': 'Куќа кај Ристови',
              'status': 'Published',
              'regionId': 'r1',
              'createdAtUtc': '2026-11-01T10:00:00Z',
            },
            {
              'id': 'pl-2',
              'title': 'Јавање низ Шар Планина',
              'status': 'Published',
              'regionId': 'r1',
              'createdAtUtc': '2026-11-01T10:00:00Z',
            },
            {
              'id': 'pl-3',
              'title': 'Дегустација на сирење',
              'status': 'Draft',
              'regionId': 'r1',
              'createdAtUtc': '2026-11-01T10:00:00Z',
              'submittedForApprovalAtUtc': '2026-12-01T10:00:00Z',
            },
            {
              'id': 'pl-4',
              'title': 'Берба на јаболка',
              'status': 'Draft',
              'regionId': 'r1',
              'createdAtUtc': '2026-11-01T10:00:00Z',
            },
          ],
          'page': 1,
          'pageSize': 100,
          'totalCount': 4,
          'totalPages': 1,
        },
        'activeCount': 4,
        'archiveCount': 1,
      },
    },
    // ...and the archived ones (`view=archive`).
    '/api/provider/itemized-listings/page?view=archive': {
      'success': true,
      'data': {
        'page': {
          'items': [
            {
              'id': 'pl-5',
              'title': 'Стара воденица',
              'status': 'Archived',
              'regionId': 'r1',
              'createdAtUtc': '2026-11-01T10:00:00Z',
            },
          ],
          'page': 1,
          'pageSize': 100,
          'totalCount': 1,
          'totalPages': 1,
        },
        'activeCount': 4,
        'archiveCount': 1,
      },
    },
    // The signed-in Tourist's bookings; their listings aren't loaded.
    '/api/bookings': {
      'success': true,
      'data': [
        {
          'id': 'b1c2d3e4-0000-4000-8000-000000000001',
          'listingId': 'lx-1',
          'buyerUserId': 'u1',
          'status': 'Confirmed',
          'participantCount': 2,
          'startUtc': '2027-07-10T12:00:00Z',
          'endUtc': '2027-07-12T10:00:00Z',
          'priceAmountSnapshot': 6000,
          'listingTitle': 'Куќа кај Мирка',
          'providerBusinessName': 'Мирка',
          'addressLine': 'Маврово',
          'mode': 'Itemized',
          'items': [],
        },
        {
          'id': 'b1c2d3e4-0000-4000-8000-000000000002',
          'listingId': 'lx-2',
          'buyerUserId': 'u1',
          'status': 'Completed',
          'participantCount': 1,
          'startUtc': '2026-08-01T12:00:00Z',
          'endUtc': '2026-08-03T10:00:00Z',
          'priceAmountSnapshot': 2400,
          'listingTitle': 'Винарија Попов',
          'addressLine': 'Кавадарци',
          'items': [],
        },
        {
          'id': 'b1c2d3e4-0000-4000-8000-000000000003',
          'listingId': 'lx-3',
          'buyerUserId': 'u1',
          'status': 'CancelledByBuyer',
          'startUtc': '2027-01-05T12:00:00Z',
          'endUtc': '2027-01-06T10:00:00Z',
          'listingTitle': 'Откажана куќа',
          'addressLine': 'Охрид',
          'items': [],
        },
      ],
    },
    // Not in the list above: only reachable by its id.
    '/api/bookings/b1c2d3e4-0000-4000-8000-000000000009': {
      'success': true,
      'data': {
        'id': 'b1c2d3e4-0000-4000-8000-000000000009',
        'listingId': 'lx-9',
        'buyerUserId': 'u1',
        'status': 'Pending',
        'mode': 'Itemized',
        'priceAmountSnapshot': 3000,
        'listingTitle': 'Соба во Галичник',
        'addressLine': 'Галичник',
        'items': [
          {
            'id': 'bi1',
            'kind': 'Accommodation',
            'participantCount': 3,
            'arrivalDate': '2027-05-01',
            'departureDate': '2027-05-04',
          },
        ],
      },
    },
    // An experience (a time slot, not nights) that can still be cancelled.
    '/api/bookings/b1c2d3e4-0000-4000-8000-000000000010': {
      'success': true,
      'data': {
        'id': 'b1c2d3e4-0000-4000-8000-000000000010',
        'listingId': 'lx-10',
        'buyerUserId': 'u1',
        'status': 'Confirmed',
        'mode': 'Itemized',
        'participantCount': 2,
        'priceAmountSnapshot': 2600,
        'listingTitle': 'Работилница за сирење',
        'addressLine': 'Битола',
        'canSelfCancel': true,
        'selfCancellationDeadlineUtc': '2027-07-09T08:00:00Z',
        'items': [
          {
            'id': 'bi2',
            'kind': 'Experience',
            'participantCount': 2,
            'startUtc': '2027-07-10T08:00:00Z',
            'endUtc': '2027-07-10T10:30:00Z',
          },
        ],
      },
    },
    '/api/bookings/b1c2d3e4-0000-4000-8000-000000000010/cancel': {
      'success': true,
      'data': null,
    },
    '/api/listings/test-farm-stay/reviews': {
      'success': true,
      'data': {
        'items': [
          {
            'id': 'rv1',
            'rating': 5,
            'reviewText': 'Прекрасен викенд, домаќините се одлични.',
            'submittedAtUtc': '2026-09-20T10:00:00Z',
            'authorDisplayName': 'Ана К.',
          },
          {'id': 'rv2', 'rating': 4, 'submittedAtUtc': '2026-09-01T10:00:00Z'},
        ],
        'page': 1,
        'pageSize': 10,
        'totalCount': 2,
        'totalPages': 1,
      },
    },
    '/api/itemized-listings/test-farm-stay': {
      'success': true,
      'data': {
        'items': [
          {
            'id': 'i1',
            'kind': 'Accommodation',
            'title': 'Куќа за 6 гости',
            'accommodation': {
              'nightlyPriceAmount': 3000,
              'priceBasis': 'PerUnit',
              'guestCapacity': 6,
            },
          },
          {
            'id': 'i2',
            'kind': 'Experience',
            'title': 'Пешачење до водопадите',
            'experience': {
              'priceAmount': 1200,
              'pricingModel': 'FixedPrice',
              'capacity': 6,
            },
          },
        ],
      },
    },
    '/api/listings/test-cheese-workshop': {
      'success': true,
      'data': {
        ...fakeWorkshop,
        'description': 'Научете како се прави сирење.',
        'mode': 'Itemized',
        'images': [],
      },
    },
    '/api/itemized-listings/test-cheese-workshop': {
      'success': true,
      'data': {
        'items': [
          {
            'id': 'i3',
            'kind': 'Experience',
            'title': 'Работилница',
            'experience': {'priceAmount': 1300, 'capacity': 10},
          },
        ],
      },
    },
  };

  /// A listing with a bookable (nightly) item.
  static const Map<String, Object?> fakeFarmStay = {
    'id': 'l1',
    'slug': 'test-farm-stay',
    'title': 'Ранчо на Ката',
    'shortDescription': 'Рустикално сместување',
    'municipalityName': 'Чашка',
    'regionName': 'Вардарски Регион',
    'coverImageUrl': null,
    'priceAmount': null,
    'ratingSummary': {'averageRating': 4.6, 'reviewCount': 3},
    'categories': [
      {'id': 'c1', 'code': 'rural-stay', 'name': 'Сместување'},
    ],
    'amenities': [
      {'id': 'a7', 'code': 'wi-fi', 'name': 'Wi-Fi'},
    ],
  };

  /// A listing with only an experience (not bookable in the app yet).
  static const Map<String, Object?> fakeWorkshop = {
    'id': 'l2',
    'slug': 'test-cheese-workshop',
    'title': 'Работилница за сирење',
    'settlementName': 'Битола',
    'municipalityName': 'Битола',
    'coverImageUrl': null,
    'priceAmount': null,
    'ratingSummary': {'averageRating': null, 'reviewCount': 0},
    'categories': [],
    'amenities': [],
  };

  /// Every request this fake backend received, oldest first. Clear it in
  /// `setUp` (or at the start of a test) before checking what was sent.
  static final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // A view other than the default has its own answer, if any.
    final view = options.queryParameters['view'];
    final body =
        (view != null && view != 'active'
            ? responses['${options.path}?view=$view']
            : null) ??
        responses[options.path];
    return ResponseBody.fromString(
      jsonEncode(body ?? const {'success': false}),
      body == null ? 404 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A typical phone screen (360×740) instead of the 800×600 test default.
Future<void> usePhoneScreen(WidgetTester tester) async {
  const size = Size(360, 740);
  await tester.binding.setSurfaceSize(size);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
