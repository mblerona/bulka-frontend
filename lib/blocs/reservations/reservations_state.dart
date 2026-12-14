part of 'reservations_bloc.dart';

enum BookingsLoadStatus { initial, loading, loaded, notFound, failed }

enum BookingCancelStatus { idle, cancelling, cancelled, failed }

/// The latest [BookingCancelRequested] and how it went.
final class BookingCancel {
  const BookingCancel({
    this.status = BookingCancelStatus.idle,
    this.bookingId,
    this.error,
  });

  final BookingCancelStatus status;
  final String? bookingId;

  /// Why it failed, in the app's language.
  final ApiException? error;
}

enum BookingCreateStatus { idle, creating, created, failed }

/// The latest [BookingCreateRequested] and how it went.
final class BookingCreate {
  const BookingCreate({
    this.status = BookingCreateStatus.idle,
    this.bookingId,
    this.error,
  });

  final BookingCreateStatus status;

  /// The new booking's id, once created. Null if the response had none.
  final String? bookingId;

  /// Why it failed, in the app's language.
  final ApiException? error;
}

enum BookingReviewStatus { idle, sending, sent, failed }

/// The latest [BookingReviewSubmitted] and how it went.
final class BookingReview {
  const BookingReview({
    this.status = BookingReviewStatus.idle,
    this.bookingId,
    this.awaitsModeration = false,
    this.error,
  });

  final BookingReviewStatus status;
  final String? bookingId;

  /// Once sent: a moderator checks it before it's published
  /// (`status: PendingModeration` in the response).
  final bool awaitsModeration;

  /// Why it failed, in the app's language.
  final ApiException? error;
}

final class ReservationsState {
  ReservationsState(
    List<Reservation> reservations, {
    this.lastCreated,
    List<Reservation> fetched = const [],
    this.fetchedFor,
    this.fetchStatus = BookingsLoadStatus.initial,
    Map<String, BookingsLoadStatus> detailsStatus = const {},
    this.cancel = const BookingCancel(),
    this.create = const BookingCreate(),
    this.review = const BookingReview(),
  }) : reservations = List.unmodifiable(reservations),
       fetched = List.unmodifiable(fetched),
       detailsStatus = Map.unmodifiable(detailsStatus);

  /// Made in the app (the still-local booking flow) and sample data.
  /// Newest first.
  final List<Reservation> reservations;

  /// The reservation the most recent [ReservationRequested] created — the
  /// Booking Request screen listens for it to open the confirmation.
  final Reservation? lastCreated;

  /// The signed-in Tourist's bookings from `GET /api/bookings` (and any
  /// opened with `/api/bookings/{id}`), for the account [fetchedFor].
  final List<Reservation> fetched;
  final String? fetchedFor;
  final BookingsLoadStatus fetchStatus;

  /// `GET /api/bookings/{id}` requests, by booking id.
  final Map<String, BookingsLoadStatus> detailsStatus;

  final BookingCancel cancel;
  final BookingCreate create;
  final BookingReview review;

  BookingsLoadStatus detailsStatusFor(String id) =>
      detailsStatus[id] ?? BookingsLoadStatus.initial;

  /// For routes like /reservations/:id/review. Null if there is none.
  Reservation? byId(String id) {
    for (final reservation in [...reservations, ...fetched]) {
      if (reservation.id == id) return reservation;
    }
    return null;
  }

  /// The bookings made by the Tourist with account id [guestId]
  /// (`AuthUser.id`); empty when nobody is signed in. Backend bookings
  /// first, by start date, newest first.
  List<Reservation> forGuest(String? guestId) {
    if (guestId == null) return const [];
    final fromBackend = guestId == fetchedFor
        ? ([...fetched]..sort((a, b) => b.startDate.compareTo(a.startDate)))
        : const <Reservation>[];
    return [...fromBackend, ...reservations.where((r) => r.guestId == guestId)];
  }

  List<Reservation> get pending =>
      reservations.where((r) => r.status == ReservationStatus.pending).toList();

  List<Reservation> get completed => reservations
      .where((r) => r.status == ReservationStatus.completed)
      .toList();

  /// Reservations starting in the current month (Provider Dashboard).
  int get monthlyCount {
    final now = DateTime.now();
    return reservations
        .where(
          (r) => r.startDate.year == now.year && r.startDate.month == now.month,
        )
        .length;
  }

  ReservationsState copyWith({
    List<Reservation>? reservations,
    Reservation? lastCreated,
    List<Reservation>? fetched,
    String? fetchedFor,
    BookingsLoadStatus? fetchStatus,
    Map<String, BookingsLoadStatus>? detailsStatus,
    BookingCancel? cancel,
    BookingCreate? create,
    BookingReview? review,
  }) => ReservationsState(
    reservations ?? this.reservations,
    lastCreated: lastCreated ?? this.lastCreated,
    fetched: fetched ?? this.fetched,
    fetchedFor: fetchedFor ?? this.fetchedFor,
    fetchStatus: fetchStatus ?? this.fetchStatus,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    cancel: cancel ?? this.cancel,
    create: create ?? this.create,
    review: review ?? this.review,
  );
}
