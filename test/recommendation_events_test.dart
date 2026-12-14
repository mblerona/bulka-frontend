import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/app_bloc_providers.dart';
import 'package:bulka_frontend/core/network/recommendation_events.dart';
import 'package:bulka_frontend/core/theme/app_theme.dart';
import 'package:bulka_frontend/models/public_listing.dart';
import 'package:bulka_frontend/screens/listing_details_screen/listing_details_screen.dart';

import 'test_helpers.dart';
import 'bloc_timing.dart';

/// Answers every request with [status] and keeps what was sent.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.status);

  final int status;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'success': status == 200, 'data': null}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _RecordingAdapter adapter;

  RecommendationEvents events({int status = 200}) {
    adapter = _RecordingAdapter(status);
    return RecommendationEvents(
      Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = adapter,
    );
  }

  Future<void> settle() =>
      Future<void>.delayed(blocStep);

  test('a listing view posts the listing id', () async {
    events().listingViewed('l1');
    await settle();
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, RecommendationEvents.listingViewPath);
    expect(request.data, {'listingId': 'l1'});
  });

  test('a search posts the trimmed text and the filters', () async {
    events().searched(query: '  сирење  ', categoryId: 'c2');
    await settle();
    final request = adapter.requests.single;
    expect(request.path, RecommendationEvents.searchPath);
    expect(request.data, {
      'query': 'сирење',
      'categoryId': 'c2',
      'regionId': null,
      'municipalityId': null,
    });
  });

  test('a search with only text, or nothing, sends nothing', () async {
    // The backend refuses the text alone (it counts as sensitive).
    final recommendations = events();
    recommendations.searched(query: 'сирење');
    recommendations.searched(query: '   ');
    recommendations.searched();
    await settle();
    expect(adapter.requests, isEmpty);
  });

  test('a failed event is ignored', () async {
    // Would fail the test if the error escaped.
    events(status: 500).listingViewed('l1');
    await settle();
    expect(adapter.requests, hasLength(1));
  });

  testWidgets('a signed-out visitor opening a listing sends nothing', (
    tester,
  ) async {
    await loadAppFonts();
    await usePhoneScreen(tester);
    FakeBackendAdapter.requests.clear();
    await tester.pumpWidget(
      AppBlocProviders(
        initialLocale: const Locale('mk'),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: ListingDetailsScreen(
            listing: PublicListing.fromSearchJson(
              Map<String, dynamic>.from(FakeBackendAdapter.fakeFarmStay),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      FakeBackendAdapter.requests.where(
        (r) => r.path.startsWith('/api/me/recommendation-events'),
      ),
      isEmpty,
    );
  });
}
