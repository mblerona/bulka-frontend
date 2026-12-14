import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'bloc_timing.dart';

void main() {
  group('ListingStatus.fromApi (the website\'s rules)', () {
    ListingStatus status(
      String value, {
      bool submitted = false,
      String? reason,
    }) => ListingStatus.fromApi(
      value,
      submitted: submitted,
      rejectionReason: reason,
    );

    test('a published listing is active', () {
      expect(status('Published'), ListingStatus.active);
    });

    test('a draft or withdrawn listing sent for review is under review', () {
      expect(status('Draft', submitted: true), ListingStatus.pendingReview);
      expect(
        status('Unpublished', submitted: true),
        ListingStatus.pendingReview,
      );
    });

    test('a draft sent back with a reason is rejected, else a draft', () {
      expect(status('Draft', reason: 'Нема слики'), ListingStatus.rejected);
      expect(status('Draft', reason: '  '), ListingStatus.draft);
      expect(status('Draft'), ListingStatus.draft);
    });

    test('withdrawn, suspended and archived listings are archived', () {
      expect(status('Unpublished'), ListingStatus.archived);
      expect(status('Suspended'), ListingStatus.archived);
      expect(status('Archived'), ListingStatus.archived);
    });
  });

  test('reads a listing summary', () {
    final listing = ProviderListing.fromProviderSummaryJson(
      summary(
        'l1',
        'Draft',
        submitted: '2026-12-01T10:00:00Z',
        cover: '/media/a.jpg',
      ),
    )!;
    expect(listing.title, 'Куќа l1');
    expect(listing.status, ListingStatus.pendingReview);
    expect(listing.regionId, 'r1');
    expect(listing.imageUrl, endsWith('/media/a.jpg'));
    expect(listing.updatedAt, DateTime.utc(2026, 12, 1, 10).toLocal());
    expect(listing.isFromBackend, isTrue);
    expect(ProviderListing.fromProviderSummaryJson({'title': 'x'}), isNull);
  });

  late _Backend backend;
  ProviderListingsBloc blocWith(Map<String, (int, Object)> answers) {
    backend = _Backend(answers);
    return ProviderListingsBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  Map<String, Object?> page(List<Object?> items) => {
    'success': true,
    'data': {
      'page': {'items': items, 'page': 1, 'pageSize': 100, 'totalCount': 1},
      'activeCount': 0,
      'archiveCount': 0,
    },
  };

  blocTest<ProviderListingsBloc, ProviderListingsState>(
    'loads the active and archived listings and counts them',
    build: () => blocWith({
      'active': (
        200,
        page([
          summary('l1', 'Published'),
          summary('l2', 'Draft', submitted: '2026-12-01T10:00:00Z'),
          summary('l3', 'Draft'),
        ]),
      ),
      'archive': (200, page([summary('l4', 'Archived')])),
    }),
    act: (bloc) => bloc.add(const ProviderListingsRequested('host')),
    wait: blocWait,
    verify: (bloc) {
      expect(bloc.state.status, ProviderListingsStatus.loaded);
      expect(bloc.state.forProvider('host').map((l) => l.status), [
        ListingStatus.active,
        ListingStatus.pendingReview,
        ListingStatus.draft,
        ListingStatus.archived,
      ]);
      expect(bloc.state.countsFor('host'), (1, 1));
      expect(bloc.state.forProvider('other'), isEmpty);
      expect(bloc.state.countsFor('other'), (null, null));
      expect(
        backend.requests.map((r) => r.queryParameters['view']),
        containsAll(['active', 'archive']),
      );
    },
  );

  blocTest<ProviderListingsBloc, ProviderListingsState>(
    'if only the archive fails, the active listings still show',
    build: () => blocWith({
      'active': (200, page([summary('l1', 'Published')])),
    }),
    act: (bloc) => bloc.add(const ProviderListingsRequested('host')),
    wait: blocWait,
    verify: (bloc) {
      expect(bloc.state.status, ProviderListingsStatus.loaded);
      expect(bloc.state.forProvider('host'), hasLength(1));
    },
  );

  blocTest<ProviderListingsBloc, ProviderListingsState>(
    'a failed load has no counts yet',
    build: () => blocWith({}),
    act: (bloc) => bloc.add(const ProviderListingsRequested('host')),
    wait: blocWait,
    verify: (bloc) {
      expect(bloc.state.status, ProviderListingsStatus.failed);
      expect(bloc.state.countsFor('host'), (null, null));
    },
  );
}

Map<String, Object?> summary(
  String id,
  String status, {
  String? submitted,
  String? cover,
}) => {
  'id': id,
  'title': 'Куќа $id',
  'status': status,
  'regionId': 'r1',
  'municipalityId': 'm1',
  'createdAtUtc': '2026-11-01T10:00:00Z',
  'submittedForApprovalAtUtc': submitted,
  'coverImageUrl': cover,
  'rejectionReason': null,
};

/// Answers by the `view` query parameter (`active` / `archive`); a view
/// without an answer gets a 404.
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
    final view = '${options.queryParameters['view']}';
    final (status, body) = answers[view] ?? (404, const {'success': false});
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
