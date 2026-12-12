import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/public_api.dart';

part 'listing_availability_event.dart';
part 'listing_availability_state.dart';

/// The open nights of backend listings, from
/// `GET /api/itemized-listings/{slug}/availability` (public). Booking
/// Request uses them so the date picker only offers open nights. Not the
/// Provider's own calendar, which is `AvailabilityBloc` (still local).
class ListingAvailabilityBloc
    extends Bloc<ListingAvailabilityEvent, ListingAvailabilityState> {
  ListingAvailabilityBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const ListingAvailabilityState()) {
    on<ListingAvailabilityRequested>(_onRequested);
  }

  final Dio _dio;

  Future<void> _onRequested(
    ListingAvailabilityRequested event,
    Emitter<ListingAvailabilityState> emit,
  ) async {
    final slug = event.slug;
    // Nights fill up, so this is asked again every time; what's shown
    // stays until the new answer arrives.
    emit(state.withStatus(slug, ListingAvailabilityStatus.loading));
    try {
      final data = await getPublicData(
        _dio,
        '/api/itemized-listings/${Uri.encodeComponent(slug)}/availability',
      );
      final nights = data is Map<String, dynamic> ? data['nights'] : null;
      if (nights is! List) throw const ApiException(kind: ApiErrorKind.unknown);
      emit(
        state.withNights(slug, [
          for (final night in nights)
            if (night is Map<String, dynamic>) ?OpenNight.fromJson(night),
        ]),
      );
    } on ApiException {
      emit(state.withStatus(slug, ListingAvailabilityStatus.failed));
    }
  }
}
