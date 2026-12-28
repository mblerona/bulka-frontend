import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/banners/banners_bloc.dart';
import 'package:agroekoturizam/models/promo_banner.dart';
import 'bloc_timing.dart';

class _Backend implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = options.path == '/api/banners'
        ? {
            'success': true,
            'data': [
              {
                'id': 'b1',
                'title': 'Зимски попуст',
                'text': 'До 20%',
                'imageUrl': '/media/b1.jpg',
                'ctaLabel': '',
                'ctaUrl': '/listings/kuka',
              },
              {'id': 'b2', 'title': 'Нови понуди'},
            ],
          }
        : {'success': true, 'data': null};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Backend backend;

  BannersBloc build() {
    backend = _Backend();
    return BannersBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  List<String> calls() => [
    for (final r in backend.requests) '${r.method} ${r.path}',
  ];

  blocTest<BannersBloc, BannersState>(
    'loads the Home banners and counts each impression once per session',
    wait: blocWait,
    build: build,
    act: (bloc) async {
      bloc.add(const BannersRequested('mk'));
      await Future<void>.delayed(blocStep);
      bloc.add(const BannersRequested('en'));
      await Future<void>.delayed(blocStep);
      bloc.add(const BannerClicked('b2'));
    },
    verify: (bloc) {
      final first = bloc.state.banners.first;
      expect(first.title, 'Зимски попуст');
      expect(first.imageUrl, endsWith('/media/b1.jpg'));
      expect(first.ctaLabel, isNull);
      expect(backend.requests.first.queryParameters, {
        'placement': 'Homepage',
        'lang': 'mk',
      });
      expect(calls(), [
        'GET /api/banners',
        'POST /api/banners/b1/impression',
        'POST /api/banners/b2/impression',
        'GET /api/banners',
        'POST /api/banners/b2/click',
      ]);
    },
  );

  test('a banner link opens a listing, a filtered search or Search', () {
    PromoBanner withUrl(String? url) =>
        PromoBanner(id: 'x', title: 't', ctaUrl: url);
    expect(withUrl('/listings/kuka').target.listingSlug, 'kuka');
    final search = withUrl('/listings?regionId=r1&categoryId=c2').target;
    expect(search.listingSlug, isNull);
    expect(search.regionId, 'r1');
    expect(search.categoryId, 'c2');
    for (final url in [null, '/events/sajam', 'https://example.mk', '//x']) {
      final target = withUrl(url).target;
      expect(target.listingSlug, isNull);
      expect(target.regionId, isNull);
    }
  });
}
