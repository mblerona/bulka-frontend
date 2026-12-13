import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/api_response.dart';
import 'package:bulka_frontend/models/reservation.dart';

part 'provider_bookings_event.dart';
part 'provider_bookings_state.dart';

/// The signed-in Provider's bookings (requests for their listings), from
/// `GET /api/provider/bookings`. A pending one is confirmed with
/// `POST /api/provider/bookings/{id}/confirm` or rejected with
/// `POST /api/provider/bookings/{id}/reject` (`{ reason }`). Paths and
/// rules taken from the website: confirm only before the start, neither
/// for a booking that's part of a rural trip.
class ProviderBookingsBloc
    extends Bloc<ProviderBookingsEvent, ProviderBookingsState> {
  ProviderBookingsBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(ProviderBookingsState()) {
    on<ProviderBookingsRequested>(_onRequested);
    on<ProviderBookingConfirmed>(
      (event, emit) => _act(event.bookingId, 'confirm', null, emit),
    );
    on<ProviderBookingRejected>(
      (event, emit) =>
          _act(event.bookingId, 'reject', {'reason': event.reason}, emit),
    );
  }

  final Dio _dio;

  // A newer list request makes an older response stale.
  int _latest = 0;

  Future<void> _onRequested(
    ProviderBookingsRequested event,
    Emitter<ProviderBookingsState> emit,
  ) async {
    final request = ++_latest;
    // Another account's bookings aren't shown while this one's load.
    final same = state.fetchedFor == event.userId;
    emit(
      state.copyWith(
        bookings: same ? state.bookings : const [],
        fetchedFor: event.userId,
        status: same && state.status == ProviderBookingsStatus.loaded
            ? ProviderBookingsStatus.loaded
            : ProviderBookingsStatus.loading,
      ),
    );
    try {
      final data = await _send(() => _dio.get('/api/provider/bookings'));
      if (request != _latest) return;
      final list = data is List
          ? data
          : data is Map<String, dynamic> && data['items'] is List
          ? data['items'] as List
          : throw const ApiException(kind: ApiErrorKind.unknown);
      emit(
        state.copyWith(
          bookings: [
            for (final item in list)
              if (item is Map<String, dynamic>)
                ?Reservation.fromBookingJson(item),
          ],
          status: ProviderBookingsStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latest) return;
      emit(
        state.copyWith(
          status: state.status == ProviderBookingsStatus.loaded
              ? ProviderBookingsStatus.loaded
              : ProviderBookingsStatus.failed,
        ),
      );
    }
  }

  /// Sends [action] for [id]. On success the backend's copy of the booking
  /// replaces it (or, if the response isn't a booking, its status is
  /// updated); on failure the error is kept for the screen to show.
  Future<void> _act(
    String id,
    String action,
    Map<String, Object?>? body,
    Emitter<ProviderBookingsState> emit,
  ) async {
    if (state.busy.contains(id)) return;
    emit(state.copyWith(busy: {...state.busy, id}, clearError: true));
    try {
      final data = await _send(
        () => _dio.post(
          '/api/provider/bookings/${Uri.encodeComponent(id)}/$action',
          data: body,
        ),
      );
      final updated = data is Map<String, dynamic>
          ? Reservation.fromBookingJson(data)
          : null;
      final status = action == 'confirm'
          ? ReservationStatus.accepted
          : ReservationStatus.rejected;
      emit(
        state.copyWith(
          bookings: [
            for (final b in state.bookings)
              b.id == id ? (updated ?? b.copyWith(status: status)) : b,
          ],
          busy: {...state.busy}..remove(id),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          busy: {...state.busy}..remove(id),
          actionError: ProviderBookingActionError(id, e),
        ),
      );
    }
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
