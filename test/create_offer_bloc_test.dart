import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/create_offer/create_offer_bloc.dart';
import 'package:agroekoturizam/models/create_offer.dart';
import 'bloc_timing.dart';

/// Answers by "METHOD path" (a list is answered in turn) and records
/// every request.
class _Backend implements HttpClientAdapter {
  _Backend(this.responses);

  final Map<String, List<(int, Object)>> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final queue = responses['${options.method} ${options.path}'];
    final (status, body) = queue == null || queue.isEmpty
        ? (404, const {'success': false})
        : (queue.length > 1 ? queue.removeAt(0) : queue.first);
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
Map<String, Object?> _listing(int version) => {'id': 'new', 'version': version};

const _base = '/api/provider/itemized-listings';

void main() {
  late _Backend backend;
  late Directory dir;
  late List<OfferPhoto> photos;

  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('offer_photos');
    photos = [
      for (var i = 0; i < 2; i++)
        OfferPhoto(
          path: (File('${dir.path}/p$i.jpg')..writeAsBytesSync([1, 2, 3])).path,
          name: 'p$i.jpg',
        ),
    ];
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  CreateOfferRequest request() => CreateOfferRequest(
    title: ' Куќа кај Мила ',
    description: 'Мирно место.',
    categoryId: 'cat-house',
    regionId: 'r1',
    municipalityId: 'm1',
    settlementId: null,
    addressLine: 'Ул. 1',
    latitude: 41.7,
    longitude: 21.8,
    propertyTypeId: 'pt1',
    guestCapacity: 4,
    bedroomCount: 2,
    nightlyPrice: 2500,
    amenityIds: const ['wifi'],
    photos: photos,
    refundDaysBefore: 7,
    refundPercentage: 100,
  );

  CreateOfferBloc blocWith(Map<String, List<(int, Object)>> responses) {
    backend = _Backend(responses);
    return CreateOfferBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
      random: Random(1),
    );
  }

  Map<String, List<(int, Object)>> happy() => {
    'POST $_base': [(200, _ok(_listing(1)))],
    'POST $_base/new/items': [(200, _ok(_listing(2)))],
    'POST /api/media': [
      (200, _ok({'id': 'media-1'})),
      (200, _ok({'id': 'media-2'})),
    ],
    'POST $_base/new/media': [(200, _ok(_listing(3))), (200, _ok(_listing(4)))],
    'PUT $_base/new/cancellation-policy': [(200, _ok(_listing(5)))],
    'POST $_base/new/submit': [(200, _ok(_listing(6)))],
  };

  blocTest<CreateOfferBloc, CreateOfferState>(
    'publishing creates, fills and submits the listing, passing versions on',
    wait: blocWait,
    build: () => blocWith(happy()),
    act: (bloc) => bloc.add(CreateOfferPublished(request())),
    verify: (bloc) {
      expect(bloc.state.publish.status, PublishStatus.done);
      final calls = [for (final r in backend.requests) '${r.method} ${r.path}'];
      expect(calls, [
        'POST $_base',
        'POST $_base/new/items',
        'POST /api/media',
        'POST $_base/new/media',
        'POST /api/media',
        'POST $_base/new/media',
        'PUT $_base/new/cancellation-policy',
        'POST $_base/new/submit',
      ]);
      final create = backend.requests[0].data as Map<String, Object?>;
      expect(create['categoryIds'], ['cat-house']);
      expect(create['municipalityId'], 'm1');
      expect(create['exactLocation'], {'latitude': 41.7, 'longitude': 21.8});
      expect(create['propertyDeclarations'], [
        {'amenityId': 'wifi', 'state': 'Present'},
      ]);
      final translation = (create['translations'] as List).single as Map;
      expect(translation['languageCode'], 'mk');
      expect(translation['title'], 'Куќа кај Мила');
      expect(
        create['clientDraftId'],
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-')),
      );

      final item = backend.requests[1].data as Map<String, Object?>;
      expect(item['expectedVersion'], 1);
      final stay = item['accommodation'] as Map<String, Object?>;
      expect(stay['guestCapacity'], 4);
      expect(stay['bedroomCount'], 2);
      expect(stay['nightlyPriceAmount'], 2500.0);
      expect(stay['propertyTypeId'], 'pt1');

      final cover = backend.requests[3].data as Map<String, Object?>;
      expect(cover, {
        'expectedVersion': 2,
        'mediaAssetId': 'media-1',
        'isCover': true,
        'sortOrder': 0,
        'altText': null,
      });
      final second = backend.requests[5].data as Map<String, Object?>;
      expect(second['expectedVersion'], 3);
      expect(second['isCover'], isFalse);

      expect(backend.requests[6].data, {
        'expectedVersion': 4,
        'cancellationPolicyId': null,
        'refundDaysBefore': 7,
        'refundPercentage': 100.0,
      });
      expect(backend.requests[7].data, {'expectedVersion': 5});
    },
  );

  blocTest<CreateOfferBloc, CreateOfferState>(
    'an experience is added with its time slots, versions passed on',
    wait: blocWait,
    build: () => blocWith({
      ...happy(),
      'POST $_base/new/items': [
        (
          200,
          _ok({
            'id': 'new',
            'version': 2,
            'items': [
              {'id': 'exp-1', 'version': 1},
            ],
          }),
        ),
      ],
      'POST $_base/new/items/exp-1/availability/slots': [
        (200, _ok({'listingVersion': 7, 'itemVersion': 2})),
        (200, _ok({'listingVersion': 8, 'itemVersion': 3})),
      ],
      'POST $_base/new/media': [
        (200, _ok(_listing(9))),
        (200, _ok(_listing(10))),
      ],
    }),
    act: (bloc) {
      final base = request();
      bloc.add(
        CreateOfferPublished(
          CreateOfferRequest(
            kind: OfferKind.experience,
            title: base.title,
            description: base.description,
            categoryId: 'cat-workshop',
            regionId: base.regionId,
            municipalityId: base.municipalityId,
            settlementId: null,
            addressLine: base.addressLine,
            latitude: base.latitude,
            longitude: base.longitude,
            propertyTypeId: null,
            guestCapacity: 12,
            bedroomCount: 1,
            nightlyPrice: 0,
            amenityIds: const [],
            photos: photos,
            refundDaysBefore: 1,
            refundPercentage: 50,
            minimumGuests: 2,
            durationMinutes: 90,
            advanceNoticeHours: 12,
            pricing: ExperiencePricing.perSlot,
            slotStarts: [
              DateTime.utc(2027, 3, 1, 9),
              DateTime.utc(2027, 3, 2, 9),
            ],
          ),
        ),
      );
    },
    verify: (bloc) {
      expect(bloc.state.publish.status, PublishStatus.done);
      final item = backend.requests[1].data as Map<String, Object?>;
      expect(item['kind'], 'Experience');
      expect(item['accommodation'], isNull);
      expect(item['experience'], {
        'capacity': 12,
        'minimumGuests': 2,
        'durationMinutes': 90,
        'advanceNoticeHours': 12,
        'priceAmount': 0.0,
        'pricingModel': 'PricePerTerm',
      });
      final slots = [
        for (final r in backend.requests)
          if (r.path.endsWith('/slots')) r.data as Map<String, Object?>,
      ];
      expect(slots.first, {
        'startUtc': '2027-03-01T09:00:00.000Z',
        'endUtc': '2027-03-01T10:30:00.000Z',
        'capacity': 12,
        'priceAmountOverride': null,
        'isClosed': false,
        'isHidden': false,
        'hiddenCapacity': 0,
        'expectedVersion': 2,
        'expectedItemVersion': 1,
      });
      expect(slots.last['expectedVersion'], 7);
      expect(slots.last['expectedItemVersion'], 2);
      final cover = backend.requests.firstWhere(
        (r) => r.path.endsWith('/media') && r.path.contains('/new/'),
      );
      expect((cover.data as Map)['expectedVersion'], 8);
    },
  );

  blocTest<CreateOfferBloc, CreateOfferState>(
    'after a failed step, trying again carries on from that step',
    wait: blocWait,
    build: () => blocWith(
      happy()
        ..['PUT $_base/new/cancellation-policy'] = [
          (
            409,
            {
              'success': false,
              'errors': [
                {'code': 'SOMETHING'},
              ],
            },
          ),
          (200, _ok(_listing(5))),
        ],
    ),
    act: (bloc) async {
      bloc.add(CreateOfferPublished(request()));
      await Future<void>.delayed(blocStep);
      expect(bloc.state.publish.status, PublishStatus.failed);
      expect(bloc.state.publish.savedAsDraft, isTrue);
      expect(bloc.state.publish.progress.photosAttached, 2);
      backend.requests.clear();
      bloc.add(CreateOfferPublished(request()));
    },
    verify: (bloc) {
      expect(bloc.state.publish.status, PublishStatus.done);
      expect(
        [for (final r in backend.requests) '${r.method} ${r.path}'],
        ['PUT $_base/new/cancellation-policy', 'POST $_base/new/submit'],
      );
    },
  );

  blocTest<CreateOfferBloc, CreateOfferState>(
    'loads property types, a region\'s municipalities and their settlements',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/property-types': [
        (
          200,
          _ok([
            {'id': 'pt1', 'name': 'Куќа'},
          ]),
        ),
      ],
      'GET /api/regions/r1/municipalities': [
        (
          200,
          _ok([
            {
              'id': 'm2',
              'name': 'Струга',
              'centroid': {'latitude': 41.1, 'longitude': 20.6},
            },
            {'id': 'm1', 'name': 'Охрид'},
          ]),
        ),
      ],
      'GET /api/municipalities/m1/settlements': [
        (
          200,
          _ok([
            {'id': 's1', 'name': 'Велгошти'},
          ]),
        ),
      ],
    }),
    act: (bloc) async {
      bloc.add(const CreateOfferStarted('mk'));
      await Future<void>.delayed(blocStep);
      bloc.add(const CreateOfferRegionSelected('r1'));
      await Future<void>.delayed(blocStep);
      bloc.add(const CreateOfferMunicipalitySelected('m1'));
    },
    verify: (bloc) {
      final state = bloc.state;
      expect(state.propertyTypes.single.name, 'Куќа');
      expect(state.municipalities.map((m) => m.name), ['Охрид', 'Струга']);
      expect(state.municipalities.last.latitude, 41.1);
      expect(state.settlements.single.id, 's1');
      expect(backend.requests.first.queryParameters, {'lang': 'mk'});
    },
  );
}
