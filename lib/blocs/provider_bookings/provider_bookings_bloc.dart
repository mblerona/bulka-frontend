import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/models/booking_follow_up.dart';
import 'package:agroekoturizam/models/reservation.dart';

part 'provider_bookings_event.dart';
part 'provider_bookings_state.dart';

/// The signed-in Provider's bookings (requests for their listings), from
/// `GET /api/provider/bookings`. A pending one is confirmed with
/// `POST /api/provider/bookings/{id}/confirm` or rejected with
/// `POST /api/provider/bookings/{id}/reject` (`{ reason }`). Paths and
/// rules taken from the website: confirm only before the start, neither
/// for a booking that's part of a rural trip.
///
/// After the guest's time, the host records how it went
/// ([ProviderBookingOutcomeRecorded]) and rates the guest
/// ([ProviderGuestReviewSubmitted]); see `BookingFollowUp` for the rules.
/// Each such action sends the booking's (and item's) `version`, so the
/// booking is fetched again afterwards (`GET /api/provider/bookings/{id}`)
/// for the new versions.
///
/// The host can also cancel a booking ([ProviderBookingCancelled]) and
/// answer the guest's review ([ProviderReviewReplied]); rules in
/// `BookingFollowUp` and `GuestBookingReview`.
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
    on<ProviderBookingOutcomeRecorded>(_onOutcomeRecorded);
    on<ProviderGuestReviewSubmitted>(_onGuestReviewSubmitted);
    on<ProviderBookingCancelled>(_onCancelled);
    on<ProviderReviewReplied>(_onReviewReplied);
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

  String _path(String id, [String rest = '']) =>
      '/api/provider/bookings/${Uri.encodeComponent(id)}$rest';

  Future<Object?> _post(String path, [Object? body]) =>
      _send(() => _dio.post(path, data: body));

  /// The booking as the backend has it now, or null if it can't be read.
  Future<Reservation?> _fetch(String id) async {
    try {
      final data = await _send(() => _dio.get(_path(id)));
      return data is Map<String, dynamic>
          ? Reservation.fromBookingJson(data)
          : null;
    } on ApiException {
      return null;
    }
  }

  /// [id] replaced by [updated] (kept as it was if null).
  List<Reservation> _replaced(String id, Reservation? updated) => [
    for (final b in state.bookings)
      if (b.id == id) updated ?? b else b,
  ];

  Future<void> _onOutcomeRecorded(
    ProviderBookingOutcomeRecorded event,
    Emitter<ProviderBookingsState> emit,
  ) async {
    final id = event.bookingId;
    var booking = state.byId(id);
    if (booking?.followUp == null || state.busy.contains(id)) return;
    emit(state.copyWith(busy: {...state.busy, id}, clearError: true));
    final outcome = event.completed ? 'Completed' : 'NoShow';
    try {
      final now = DateTime.now();
      if (booking!.followUp!.itemized) {
        // One item at a time: each changes the booking's version.
        var pending = booking.followUp!.itemsAwaitingOutcome(now);
        while (pending.isNotEmpty) {
          final item = pending.first;
          await _post(
            _path(id, '/items/${Uri.encodeComponent(item.id)}/outcome'),
            {
              'outcome': outcome,
              'expectedVersion': booking!.followUp!.version,
              'expectedItemVersion': item.version,
            },
          );
          final refreshed = await _fetch(id);
          if (refreshed?.followUp == null) break;
          booking = refreshed;
          pending = refreshed!.followUp!
              .itemsAwaitingOutcome(now)
              .where((i) => i.id != item.id)
              .toList();
        }
      } else {
        await _post(_path(id, event.completed ? '/complete' : '/no-show'));
      }
      final refreshed = await _fetch(id);
      emit(
        state.copyWith(
          bookings: _replaced(id, refreshed ?? booking),
          busy: {...state.busy}..remove(id),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          bookings: _replaced(id, booking),
          busy: {...state.busy}..remove(id),
          actionError: ProviderBookingActionError(id, e),
        ),
      );
    }
  }

  /// Rates the guest for every item that can be rated (the same rating),
  /// or for the whole booking if it isn't itemized.
  Future<void> _onGuestReviewSubmitted(
    ProviderGuestReviewSubmitted event,
    Emitter<ProviderBookingsState> emit,
  ) async {
    final id = event.bookingId;
    final followUp = state.byId(id)?.followUp;
    if (followUp == null) return;
    final text = event.reviewText?.trim();
    final body = {
      'rating': event.rating,
      'reviewText': text == null || text.isEmpty ? null : text,
    };
    emit(
      state.copyWith(
        guestReview: GuestReviewSubmission(
          bookingId: id,
          status: GuestReviewStatus.sending,
        ),
      ),
    );
    try {
      final now = DateTime.now();
      if (followUp.itemized) {
        for (final item in followUp.itemsToRate(now)) {
          await _post(
            _path(id, '/items/${Uri.encodeComponent(item.id)}/guest-review'),
            body,
          );
        }
      } else {
        await _post(_path(id, '/guest-review'), body);
      }
      final refreshed = await _fetch(id);
      emit(
        state.copyWith(
          bookings: _replaced(id, refreshed),
          guestReview: GuestReviewSubmission(
            bookingId: id,
            status: GuestReviewStatus.sent,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          guestReview: GuestReviewSubmission(
            bookingId: id,
            status: GuestReviewStatus.failed,
            error: e,
          ),
        ),
      );
    }
  }

  /// `/cancel` for an unpaid booking, otherwise `/cancel-confirmed`
  /// (refunds the guest). If the backend says the booking was paid
  /// meanwhile (`BOOKING_PAID_CANCEL_REQUIRES_REFUND`), it's fetched again
  /// and cancelled with the refund.
  Future<void> _onCancelled(
    ProviderBookingCancelled event,
    Emitter<ProviderBookingsState> emit,
  ) async {
    final id = event.bookingId;
    var followUp = state.byId(id)?.followUp;
    if (followUp == null || state.busy.contains(id)) return;
    emit(state.copyWith(busy: {...state.busy, id}, clearError: true));
    final now = DateTime.now();
    Future<void> withRefund(BookingFollowUp followUp) => _post(
      _path(id, '/cancel-confirmed'),
      {'reason': event.reason, 'expectedVersion': followUp.version},
    );
    try {
      if (followUp.canCancel) {
        try {
          await _post(_path(id, '/cancel'), {'reason': event.reason});
        } on ApiException catch (e) {
          final paid = e.errors.any(
            (error) => error.code == 'BOOKING_PAID_CANCEL_REQUIRES_REFUND',
          );
          final fresh = paid ? (await _fetch(id))?.followUp : null;
          if (fresh == null || !fresh.canCancelWithRefund(now)) rethrow;
          followUp = fresh;
          await withRefund(fresh);
        }
      } else if (followUp.canCancelWithRefund(now)) {
        await withRefund(followUp);
      } else {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      final refreshed = await _fetch(id);
      emit(
        state.copyWith(
          bookings: _replaced(
            id,
            refreshed ??
                state.byId(id)?.copyWith(status: ReservationStatus.cancelled),
          ),
          busy: {...state.busy}..remove(id),
          notice: ProviderBookingNotice(
            id,
            ProviderBookingNoticeKind.cancelled,
          ),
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

  /// `POST` a first answer, `PUT` a changed one; then the booking is
  /// fetched again for the answer's moderation status.
  Future<void> _onReviewReplied(
    ProviderReviewReplied event,
    Emitter<ProviderBookingsState> emit,
  ) async {
    final id = event.bookingId;
    final review = state
        .byId(id)
        ?.followUp
        ?.reviews
        .where((r) => r.id == event.reviewId)
        .firstOrNull;
    final text = event.replyText.trim();
    if (review == null ||
        !review.canReply ||
        text.isEmpty ||
        state.busy.contains(id)) {
      return;
    }
    emit(state.copyWith(busy: {...state.busy, id}, clearError: true));
    try {
      final path =
          '/api/provider/reviews/${Uri.encodeComponent(review.id)}/reply';
      final body = {'replyText': text};
      await _send(
        () => review.hasReply
            ? _dio.put(path, data: body)
            : _dio.post(path, data: body),
      );
      final refreshed = await _fetch(id);
      emit(
        state.copyWith(
          bookings: _replaced(id, refreshed),
          busy: {...state.busy}..remove(id),
          notice: ProviderBookingNotice(
            id,
            ProviderBookingNoticeKind.replySent,
          ),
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
