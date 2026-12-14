import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/api_response.dart';
import 'package:bulka_frontend/models/provider_listing.dart';

part 'provider_listings_event.dart';
part 'provider_listings_state.dart';

/// The signed-in Provider's own listings, for My Offers, the Dashboard's
/// "Активни понуди"/"На преглед" counters and the Provider profile:
/// `GET /api/provider/itemized-listings/page`, the website's listings page.
/// The website shows `view=active` and `view=archive` as two tabs; the app
/// loads both and shows them in one list. Statuses are read with
/// [ListingStatus.fromApi]; the ones seen are printed in debug builds.
class ProviderListingsBloc
    extends Bloc<ProviderListingsEvent, ProviderListingsState> {
  ProviderListingsBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(ProviderListingsState()) {
    on<ProviderListingsRequested>(_onRequested);
  }

  static const path = '/api/provider/itemized-listings/page';

  /// Enough for any host on one page.
  static const pageSize = 100;

  final Dio _dio;
  int _latest = 0;

  Future<void> _onRequested(
    ProviderListingsRequested event,
    Emitter<ProviderListingsState> emit,
  ) async {
    final request = ++_latest;
    // Another account's listings aren't shown while this one's load.
    final same = state.fetchedFor == event.userId;
    emit(
      ProviderListingsState(
        listings: same ? state.listings : const [],
        fetchedFor: event.userId,
        status: ProviderListingsStatus.loading,
        hasLoaded: same && state.hasLoaded,
      ),
    );
    try {
      final active = await _page('active');
      // The archive is extra: if only it fails, the active ones still show.
      List<Object?> archived;
      try {
        archived = await _page('archive');
      } on ApiException {
        archived = const [];
      }
      if (request != _latest) return;
      final listings = [
        for (final item in [...active, ...archived])
          if (item is Map<String, dynamic>)
            ?ProviderListing.fromProviderSummaryJson(item),
      ];
      if (kDebugMode) {
        final statuses = {
          for (final item in [...active, ...archived])
            if (item is Map<String, dynamic>) '${item['status']}',
        };
        debugPrint('[API] Provider listing statuses: $statuses');
      }
      emit(
        ProviderListingsState(
          listings: listings,
          fetchedFor: event.userId,
          status: ProviderListingsStatus.loaded,
          hasLoaded: true,
        ),
      );
    } on ApiException {
      if (request != _latest) return;
      emit(
        ProviderListingsState(
          listings: state.listings,
          fetchedFor: event.userId,
          status: ProviderListingsStatus.failed,
          hasLoaded: state.hasLoaded,
        ),
      );
    }
  }

  /// One tab of the listings page.
  Future<List<Object?>> _page(String view) async =>
      _items(
        await _send(
          () => _dio.get(
            path,
            queryParameters: {'page': 1, 'pageSize': pageSize, 'view': view},
          ),
        ),
      );

  /// The listings in the response: `data.page.items` (as the website reads
  /// it), `data.items`, or `data` itself.
  static List<Object?> _items(Object? data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final page = data['page'];
      if (page is Map<String, dynamic> && page['items'] is List) {
        return page['items'] as List;
      }
      if (data['items'] is List) return data['items'] as List;
    }
    throw const ApiException(kind: ApiErrorKind.unknown);
  }

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }
}
