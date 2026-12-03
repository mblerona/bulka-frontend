import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/blocs/listing_reviews/listing_reviews_mock_data.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/public_api.dart';
import 'package:bulka_frontend/models/listing_review.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/models/reservation.dart';

part 'listing_reviews_event.dart';
part 'listing_reviews_state.dart';

/// Tourists' reviews of listings: a backend listing's published reviews
/// (`GET /api/listings/{slug}/reviews`), plus reviews left in the app,
/// which stay local (and sample data) until Leave Review moves to
/// `/api/bookings/{id}/review`.
class ListingReviewsBloc
    extends Bloc<ListingReviewsEvent, ListingReviewsState> {
  ListingReviewsBloc({List<ListingReview>? initialReviews, Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(ListingReviewsState(initialReviews ?? mockReviews())) {
    on<ListingReviewsRequested>(_onReviewsRequested);
    on<ListingReviewSubmitted>(_onReviewSubmitted);
  }

  final Dio _dio;

  int _nextReviewId = 100;

  /// Only the first page (the backend's default size): Listing Details
  /// shows a few reviews, not all of them. A failed request leaves the
  /// reviews already shown, so the section just stays as it was.
  Future<void> _onReviewsRequested(
    ListingReviewsRequested event,
    Emitter<ListingReviewsState> emit,
  ) async {
    try {
      final data = await getPublicData(
        _dio,
        '/api/listings/${Uri.encodeComponent(event.slug)}/reviews',
      );
      final items = data is Map<String, dynamic> ? data['items'] : data;
      if (items is! List) return;
      final reviews = [
        for (final item in items)
          if (item is Map<String, dynamic>)
            ListingReview.fromJson(item, listingId: event.listingId),
      ].where((r) => r.rating >= 1).toList();
      emit(
        state.copyWith(fetched: {...state.fetched, event.listingId: reviews}),
      );
    } on ApiException {
      return;
    }
  }

  /// Re-checks the rules itself, whatever the screen already checked: only
  /// completed reservations, a 1–5 rating, and one review per reservation.
  void _onReviewSubmitted(
    ListingReviewSubmitted event,
    Emitter<ListingReviewsState> emit,
  ) {
    if (event.reservation.status != ReservationStatus.completed) return;
    if (event.rating < 1 || event.rating > 5) return;
    if (state.hasReviewForReservation(event.reservation.id)) return;
    final review = ListingReview(
      id: '${_nextReviewId++}',
      listingId: event.listing.id,
      authorName: event.authorName,
      rating: event.rating,
      comment: event.comment?.trim() ?? '',
      createdAt: DateTime.now(),
      reservationId: event.reservation.id,
    );
    emit(state.copyWith(reviews: [review, ...state.reviews]));
  }
}
