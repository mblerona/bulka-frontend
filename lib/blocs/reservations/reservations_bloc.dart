import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_mock_data.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/api_response.dart';
import 'package:bulka_frontend/core/utils/booking_price.dart';
import 'package:bulka_frontend/models/booking_quote.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/models/reservation.dart';

part 'reservations_event.dart';
part 'reservations_state.dart';

/// Every reservation — the Tourist's bookings and the Provider's incoming
/// requests. The Tourist's own bookings come from `GET /api/bookings`, are
/// made with `POST /api/bookings/itemized`, and reviewed with
/// [BookingReviewSubmitted]. The local (sample) reservations here stand in
/// for a signed-out user; the signed-in host's bookings are in
/// `ProviderBookingsBloc`.
class ReservationsBloc extends Bloc<ReservationsEvent, ReservationsState> {
  ReservationsBloc({List<Reservation>? initialReservations, Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(ReservationsState(initialReservations ?? mockReservations())) {
    on<MyBookingsRequested>(_onMyBookingsRequested);
    on<BookingDetailsRequested>(_onBookingDetailsRequested);
    on<BookingCancelRequested>(_onCancelRequested);
    on<BookingCreateRequested>(_onBookingCreateRequested);
    on<BookingReviewSubmitted>(_onReviewSubmitted);
    on<ReservationRequested>(_onReservationRequested);
    on<ReservationAccepted>(
      (event, emit) =>
          _updateStatus(event.reservationId, ReservationStatus.accepted, emit),
    );
    on<ReservationRejected>(
      (event, emit) =>
          _updateStatus(event.reservationId, ReservationStatus.rejected, emit),
    );
  }

  final Dio _dio;

  // Increases with every list request, so an older response that arrives
  // late (e.g. from before an account switch) doesn't replace a newer one.
  int _latestRequest = 0;

  Future<void> _onMyBookingsRequested(
    MyBookingsRequested event,
    Emitter<ReservationsState> emit,
  ) async {
    final request = ++_latestRequest;
    // Another account's bookings are dropped right away.
    emit(
      ReservationsState(
        state.reservations,
        lastCreated: state.lastCreated,
        fetched: state.fetchedFor == event.userId ? state.fetched : const [],
        fetchedFor: event.userId,
        fetchStatus: BookingsLoadStatus.loading,
        detailsStatus: state.fetchedFor == event.userId
            ? state.detailsStatus
            : const {},
        cancel: state.fetchedFor == event.userId
            ? state.cancel
            : const BookingCancel(),
        create: state.create,
        review: state.review,
      ),
    );
    try {
      final data = await _getData('/api/bookings');
      if (data is! List) throw const ApiException(kind: ApiErrorKind.unknown);
      final bookings = [
        for (final item in data)
          if (item is Map<String, dynamic>) Reservation.fromBookingJson(item),
      ].whereType<Reservation>().toList();
      if (request != _latestRequest) return;
      emit(
        state.copyWith(
          fetched: bookings,
          fetchStatus: BookingsLoadStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latestRequest) return;
      emit(state.copyWith(fetchStatus: BookingsLoadStatus.failed));
    }
  }

  /// Adds (or refreshes) one booking. A 404, or a booking the app can't
  /// read, is [BookingsLoadStatus.notFound].
  Future<void> _onBookingDetailsRequested(
    BookingDetailsRequested event,
    Emitter<ReservationsState> emit,
  ) async {
    final id = event.bookingId;
    final sameAccount = state.fetchedFor == event.userId;
    emit(
      ReservationsState(
        state.reservations,
        lastCreated: state.lastCreated,
        fetched: sameAccount ? state.fetched : const [],
        fetchedFor: event.userId,
        fetchStatus: sameAccount
            ? state.fetchStatus
            : BookingsLoadStatus.initial,
        detailsStatus: {
          if (sameAccount) ...state.detailsStatus,
          id: BookingsLoadStatus.loading,
        },
        cancel: sameAccount ? state.cancel : const BookingCancel(),
        create: state.create,
        review: state.review,
      ),
    );
    final request = _latestRequest;
    Reservation? booking;
    BookingsLoadStatus status;
    try {
      final data = await _getData('/api/bookings/${Uri.encodeComponent(id)}');
      booking = data is Map<String, dynamic>
          ? Reservation.fromBookingJson(data)
          : null;
      status = booking == null
          ? BookingsLoadStatus.notFound
          : BookingsLoadStatus.loaded;
    } on ApiException catch (e) {
      status = e.statusCode == 404
          ? BookingsLoadStatus.notFound
          : BookingsLoadStatus.failed;
    }
    if (request != _latestRequest || state.fetchedFor != event.userId) return;
    emit(
      state.copyWith(
        fetched: [...state.fetched.where((r) => r.id != id), ?booking],
        detailsStatus: {...state.detailsStatus, id: status},
      ),
    );
  }

  /// Cancels, then reloads the booking for its new status (and whether it
  /// can still be cancelled). Ignored while a cancel is already running.
  Future<void> _onCancelRequested(
    BookingCancelRequested event,
    Emitter<ReservationsState> emit,
  ) async {
    if (state.cancel.status == BookingCancelStatus.cancelling) return;
    final id = event.bookingId;
    emit(
      state.copyWith(
        cancel: BookingCancel(
          status: BookingCancelStatus.cancelling,
          bookingId: id,
        ),
      ),
    );
    final reason = event.reason?.trim();
    try {
      await _send(
        () => _dio.post<Object?>(
          '/api/bookings/${Uri.encodeComponent(id)}/cancel',
          data: {'reason': reason == null || reason.isEmpty ? null : reason},
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          cancel: BookingCancel(
            status: BookingCancelStatus.failed,
            bookingId: id,
            error: e,
          ),
        ),
      );
      return;
    }
    // Cancelled: show it as such right away, then take the backend's view.
    final booking = state.byId(id);
    emit(
      state.copyWith(
        fetched: [
          for (final r in state.fetched)
            if (r.id == id)
              r.copyWith(
                status: ReservationStatus.cancelled,
                canSelfCancel: false,
              )
            else
              r,
        ],
        cancel: BookingCancel(
          status: BookingCancelStatus.cancelled,
          bookingId: id,
        ),
      ),
    );
    if (booking == null) return;
    add(BookingDetailsRequested(id, userId: event.userId));
  }

  /// Books on the backend (`POST /api/bookings/itemized`) with the quote
  /// the guest saw on Booking Request (its `quoteFingerprint`); if the price
  /// or terms changed since, the backend refuses with
  /// `BOOKING_QUOTE_CHANGED`. The booking response isn't known yet: if it
  /// is the booking, it's added to the Tourist's bookings straight away;
  /// otherwise only its id is kept and the confirmation loads it
  /// (`GET /api/bookings/{id}`). Ignored while a booking is being made.
  Future<void> _onBookingCreateRequested(
    BookingCreateRequested event,
    Emitter<ReservationsState> emit,
  ) async {
    if (state.create.status == BookingCreateStatus.creating) return;
    emit(
      state.copyWith(
        create: const BookingCreate(status: BookingCreateStatus.creating),
      ),
    );
    final Object? data;
    try {
      data = await _send(
        () => _dio.post<Object?>(
          '/api/bookings/itemized',
          data: {
            'listingId': event.listingId,
            'selections': [event.selection.toJson()],
            // The quote the guest accepted; without one the backend refuses
            // (BOOKING_QUOTE_REQUIRED).
            'quoteFingerprint': event.quoteFingerprint,
            // Not used by the app yet: no Turnstile or coupons.
            'turnstileToken': null,
            'couponCode': null,
          },
          // Required (BOOKING_IDEMPOTENCY_REQUIRED without it); the website
          // sends it the same way.
          options: Options(headers: {'Idempotency-Key': event.idempotencyKey}),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          create: BookingCreate(status: BookingCreateStatus.failed, error: e),
        ),
      );
      return;
    }
    final booking = data is Map<String, dynamic>
        ? Reservation.fromBookingJson(data)
        : null;
    final id = booking?.id ?? _createdBookingId(data);
    final sameAccount = state.fetchedFor == event.userId;
    emit(
      ReservationsState(
        state.reservations,
        lastCreated: booking ?? state.lastCreated,
        fetched: [
          ?booking,
          if (sameAccount) ...state.fetched.where((r) => r.id != id),
        ],
        fetchedFor: event.userId,
        fetchStatus: sameAccount
            ? state.fetchStatus
            : BookingsLoadStatus.initial,
        detailsStatus: {
          if (sameAccount) ...state.detailsStatus,
          if (booking != null) booking.id: BookingsLoadStatus.loaded,
        },
        cancel: sameAccount ? state.cancel : const BookingCancel(),
        create: BookingCreate(
          status: BookingCreateStatus.created,
          bookingId: id,
        ),
      ),
    );
  }

  /// Sends the Tourist's review, then reloads the booking so it shows as
  /// reviewed. The response is the review (`BuyerReviewDto`); its `status`
  /// says whether a moderator checks it first. Ignored while one is sending.
  Future<void> _onReviewSubmitted(
    BookingReviewSubmitted event,
    Emitter<ReservationsState> emit,
  ) async {
    if (state.review.status == BookingReviewStatus.sending) return;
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
        review: BookingReview(
          status: BookingReviewStatus.sending,
          bookingId: id,
        ),
      ),
    );
    final path = '/api/bookings/${Uri.encodeComponent(id)}';
    final awaitsModeration = <bool>[];
    try {
      Future<void> post(String to) async {
        final data = await _send(() => _dio.post<Object?>(to, data: body));
        awaitsModeration.add(
          data is Map<String, dynamic> &&
              '${data['status']}'.toLowerCase().contains('moderation'),
        );
      }

      if (followUp.itemized) {
        final items = followUp.itemsToReview(DateTime.now());
        if (items.isEmpty) throw const ApiException(kind: ApiErrorKind.unknown);
        for (final item in items) {
          await post('$path/items/${Uri.encodeComponent(item.id)}/review');
        }
      } else {
        await post('$path/review');
      }
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          review: BookingReview(
            status: BookingReviewStatus.failed,
            bookingId: id,
            error: e,
          ),
        ),
      );
      return;
    }
    // Saved. The reload only refreshes what's shown; if it fails, the
    // booking still shows its old state until My Reservations reloads.
    Reservation? refreshed;
    try {
      final data = await _getData(path);
      if (data is Map<String, dynamic>) {
        refreshed = Reservation.fromBookingJson(data);
      }
    } on ApiException {
      refreshed = null;
    }
    emit(
      state.copyWith(
        fetched: state.fetchedFor == event.userId && refreshed != null
            ? [for (final r in state.fetched) r.id == id ? refreshed : r]
            : null,
        review: BookingReview(
          status: BookingReviewStatus.sent,
          bookingId: id,
          awaitsModeration: awaitsModeration.any((m) => m),
        ),
      ),
    );
  }

  /// The new booking's id from a response that isn't a whole booking.
  static String? _createdBookingId(Object? data) {
    if (data is String && data.isNotEmpty) return data;
    if (data is Map<String, dynamic>) {
      for (final key in const ['id', 'bookingId']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }

  /// The envelope's `data` for a signed-in GET to [path].
  Future<Object?> _getData(String path) => _send(() => _dio.get<Object?>(path));

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    // A POST may answer with an empty body.
    if (json == null || json == '') return null;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }

  // Seeded well above the mock data's plain '1'..'4'/'padding_*' ids so a
  // new reservation's id can never collide with one of them. The
  // display-facing booking reference is a separate sequence on purpose.
  int _nextReservationSequence = 100;
  int _nextBookingReferenceSequence = 40001;

  /// A Tourist booking: prices are fixed at booking time. The new
  /// reservation is in [ReservationsState.lastCreated].
  void _onReservationRequested(
    ReservationRequested event,
    Emitter<ReservationsState> emit,
  ) {
    final now = DateTime.now();
    final nights = event.endDate.difference(event.startDate).inDays;
    final nightlyPrice = event.listing.price;
    final subtotal = nightlyPrice * nights;
    final serviceFee = calculateServiceFee(subtotal);
    final reservation = Reservation(
      id: '${_nextReservationSequence++}',
      guestId: event.guestId,
      guestName: event.guestName,
      listingName: event.listing.title,
      listingId: event.listing.id,
      startDate: event.startDate,
      endDate: event.endDate,
      guestCount: event.guestCount,
      status: ReservationStatus.pending,
      createdAt: now,
      updatedAt: now,
      bookingReference: _generateBookingReference(),
      nightlyPriceAtBooking: nightlyPrice,
      serviceFee: serviceFee,
      totalAmount: subtotal + serviceFee,
    );
    emit(
      state.copyWith(
        reservations: [reservation, ...state.reservations],
        lastCreated: reservation,
      ),
    );
  }

  void _updateStatus(
    String id,
    ReservationStatus status,
    Emitter<ReservationsState> emit,
  ) {
    if (state.byId(id) == null) return;
    final now = DateTime.now();
    emit(
      state.copyWith(
        reservations: [
          for (final r in state.reservations)
            if (r.id == id) r.copyWith(status: status, updatedAt: now) else r,
        ],
      ),
    );
  }

  String _generateBookingReference() {
    String candidate;
    do {
      candidate = 'RB-${_nextBookingReferenceSequence++}';
    } while (state.reservations.any((r) => r.bookingReference == candidate));
    return candidate;
  }
}
