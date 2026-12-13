import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/api_response.dart';

part 'provider_listing_counts_event.dart';
part 'provider_listing_counts_state.dart';

/// The Dashboard's "Активни понуди" and "На преглед" counters for the
/// signed-in Provider, counted from their listings:
/// `GET /api/provider/itemized-listings/page` (the website's listings page;
/// `view=active` leaves out archived ones). A `Published` listing is
/// active; one waiting for a moderator (`PendingModeration`, or another
/// status about review/submission) is "under review". Status names taken
/// from the website; the ones seen are printed in debug builds.
class ProviderListingCountsBloc
    extends Bloc<ProviderListingCountsEvent, ProviderListingCountsState> {
  ProviderListingCountsBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const ProviderListingCountsState()) {
    on<ProviderListingCountsRequested>(_onRequested);
  }

  static const path = '/api/provider/itemized-listings/page';

  /// Enough for any host on one page.
  static const pageSize = 100;

  final Dio _dio;
  int _latest = 0;

  Future<void> _onRequested(
    ProviderListingCountsRequested event,
    Emitter<ProviderListingCountsState> emit,
  ) async {
    final request = ++_latest;
    // Another account's counts aren't shown while this one's load.
    if (state.countedFor != event.userId) {
      emit(ProviderListingCountsState(countedFor: event.userId));
    }
    try {
      final data = await _send(
        () => _dio.get(
          path,
          queryParameters: {'page': 1, 'pageSize': pageSize, 'view': 'active'},
        ),
      );
      if (request != _latest) return;
      final statuses = [
        for (final item in _items(data))
          if (item is Map<String, dynamic>) '${item['status'] ?? ''}',
      ];
      if (kDebugMode) {
        debugPrint('[API] Provider listing statuses: ${statuses.toSet()}');
      }
      emit(
        ProviderListingCountsState(
          countedFor: event.userId,
          active: statuses.where(isActive).length,
          underReview: statuses.where(isUnderReview).length,
        ),
      );
    } on ApiException {
      // The counters stay as they were (or empty).
    }
  }

  static bool isActive(String status) => status.toLowerCase() == 'published';

  static bool isUnderReview(String status) {
    final s = status.toLowerCase();
    return s.contains('moderation') ||
        s.contains('review') ||
        s.contains('submitted');
  }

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
