import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:agroekoturizam/core/network/api_client.dart';

/// Tells the backend what the signed-in Tourist opens and searches for, so
/// it can recommend listings (`GET /api/me/recommendations`).
///
/// Sent in the background: the caller doesn't wait, and a failure is only
/// printed in debug builds — the Tourist never sees it. Callers send these
/// only while someone is signed in (they're `/api/me/...` endpoints).
class RecommendationEvents {
  RecommendationEvents(this._dio);

  static RecommendationEvents? _instance;

  /// Uses the app's [ApiClient], which adds the signed-in user's token.
  static RecommendationEvents get instance =>
      _instance ??= RecommendationEvents(ApiClient.instance.dio);

  final Dio _dio;

  static const listingViewPath = '/api/me/recommendation-events/listing-view';
  static const searchPath = '/api/me/recommendation-events/search';

  /// The Tourist opened the listing [listingId] (`PublicListing.id`).
  void listingViewed(String listingId) =>
      _send(listingViewPath, {'listingId': listingId});

  /// The Tourist searched. Sent only with a category, region or
  /// municipality: the backend counts the search text as sensitive and
  /// refuses it on its own (400 VALIDATION_INVALID, "At least one
  /// non-sensitive search signal is required").
  void searched({
    String? query,
    String? categoryId,
    String? regionId,
    String? municipalityId,
  }) {
    if (categoryId == null && regionId == null && municipalityId == null) {
      return;
    }
    final text = query?.trim();
    _send(searchPath, {
      'query': text == null || text.isEmpty ? null : text,
      'categoryId': categoryId,
      'regionId': regionId,
      'municipalityId': municipalityId,
    });
  }

  void _send(String path, Map<String, Object?> body) {
    unawaited(
      _dio
          .post<Object?>(path, data: body)
          .then<void>(
            (_) {},
            onError: (Object error) =>
                debugPrint('Recommendation event $path failed: $error'),
          ),
    );
  }
}
