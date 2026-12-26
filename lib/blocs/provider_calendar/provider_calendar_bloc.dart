import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/models/availability_status.dart';
import 'package:agroekoturizam/models/provider_calendar.dart';

part 'provider_calendar_event.dart';
part 'provider_calendar_state.dart';

/// The signed-in host's availability calendar, as the website's calendar
/// page does it (`ProviderCalendarPage`, `HostTermsCalendar`):
///
/// - `GET /api/provider/itemized-listings` lists the listings with their
///   items (rooms, units).
/// - `GET /api/provider/itemized-listings/{id}/items/{itemId}/availability`
///   gives one item's nights and the versions to send back.
/// - `POST .../availability/nights` writes nights (open, closed, capacity,
///   price) and returns the item's new nights.
class ProviderCalendarBloc
    extends Bloc<ProviderCalendarEvent, ProviderCalendarState> {
  ProviderCalendarBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const ProviderCalendarState()) {
    on<ProviderCalendarRequested>(_onRequested);
    on<ProviderCalendarListingSelected>(_onListingSelected);
    on<ProviderCalendarItemSelected>(_onItemSelected);
    on<ProviderCalendarNightsChanged>(_onNightsChanged);
  }

  final Dio _dio;

  static const listingsPath = '/api/provider/itemized-listings';

  static String availabilityPath(String listingId, String itemId) =>
      '$listingsPath/${Uri.encodeComponent(listingId)}/items/'
      '${Uri.encodeComponent(itemId)}/availability';

  // Increases with every inventory load, so a late answer for an item the
  // host already left doesn't replace the current one.
  int _latestInventory = 0;

  Future<void> _onRequested(
    ProviderCalendarRequested event,
    Emitter<ProviderCalendarState> emit,
  ) async {
    final keep = state.listingId;
    emit(const ProviderCalendarState(status: ProviderCalendarStatus.loading));
    try {
      final data = await _send(() => _dio.get<Object?>(listingsPath));
      final items = data is Map<String, dynamic> ? data['items'] : data;
      if (items is! List) throw const ApiException(kind: ApiErrorKind.unknown);
      final listings = [
        for (final item in items)
          if (item is Map<String, dynamic> &&
              (item['status'] as String?)?.toLowerCase() != 'archived')
            CalendarListing.fromJson(item, languageCode: event.languageCode),
      ];
      final selected =
          listings.where((l) => l.id == keep).firstOrNull ??
          listings.firstOrNull;
      emit(
        ProviderCalendarState(
          status: ProviderCalendarStatus.loaded,
          listings: listings,
          listingId: selected?.id,
          itemId: selected?.items.firstOrNull?.id,
        ),
      );
      await _loadInventory(emit);
    } on ApiException {
      emit(const ProviderCalendarState(status: ProviderCalendarStatus.failed));
    }
  }

  Future<void> _onListingSelected(
    ProviderCalendarListingSelected event,
    Emitter<ProviderCalendarState> emit,
  ) async {
    final listing = state.listings
        .where((l) => l.id == event.listingId)
        .firstOrNull;
    if (listing == null || listing.id == state.listingId) return;
    emit(state.select(listing.id, listing.items.firstOrNull?.id));
    await _loadInventory(emit);
  }

  Future<void> _onItemSelected(
    ProviderCalendarItemSelected event,
    Emitter<ProviderCalendarState> emit,
  ) async {
    if (event.itemId == state.itemId) return;
    emit(state.select(state.listingId, event.itemId));
    await _loadInventory(emit);
  }

  Future<void> _loadInventory(Emitter<ProviderCalendarState> emit) async {
    final listingId = state.listingId;
    final item = state.item;
    final request = ++_latestInventory;
    if (listingId == null || item == null || !item.isAccommodation) return;
    emit(state.withInventory(null, ProviderCalendarStatus.loading));
    try {
      final data = await _send(
        () => _dio.get<Object?>(availabilityPath(listingId, item.id)),
      );
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      if (request != _latestInventory) return;
      emit(
        state.withInventory(
          CalendarInventory.fromJson(data),
          ProviderCalendarStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latestInventory) return;
      emit(state.withInventory(null, ProviderCalendarStatus.failed));
    }
  }

  /// Opens ([ProviderCalendarNightsChanged.close] false) or closes the
  /// nights, one date at a time, keeping each night's capacity, price and
  /// hidden places. Every answer carries the new versions for the next one.
  Future<void> _onNightsChanged(
    ProviderCalendarNightsChanged event,
    Emitter<ProviderCalendarState> emit,
  ) async {
    final listingId = state.listingId;
    final item = state.item;
    if (listingId == null || item == null || state.inventory == null) return;
    if (state.write.status == ProviderCalendarWriteStatus.sending) return;
    emit(
      state.withWrite(
        const ProviderCalendarWrite(
          status: ProviderCalendarWriteStatus.sending,
        ),
      ),
    );
    final dates = event.dates.map(_day).toList()..sort();
    try {
      for (final date in dates) {
        final inventory = state.inventory!;
        final night = inventory.nights[date];
        final data = await _send(
          () => _dio.post<Object?>(
            '${availabilityPath(listingId, item.id)}/nights',
            data: {
              'fromDate': dateKey(date),
              'toDate': dateKey(date.add(const Duration(days: 1))),
              'capacity': (night?.capacity ?? 0) > 0
                  ? night!.capacity
                  : item.defaultCapacity,
              'priceAmountOverride': night?.priceAmountOverride,
              'isClosed': event.close,
              'isHidden': night?.isHidden ?? false,
              'hiddenCapacity': night?.hiddenCapacity ?? 0,
              'expectedVersion': inventory.listingVersion,
              'expectedItemVersion': inventory.itemVersion,
            },
          ),
        );
        if (data is Map<String, dynamic>) {
          emit(
            state.withInventory(
              CalendarInventory.fromJson(data),
              ProviderCalendarStatus.loaded,
            ),
          );
        }
      }
      emit(
        state.withWrite(
          const ProviderCalendarWrite(status: ProviderCalendarWriteStatus.done),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.withWrite(
          ProviderCalendarWrite(
            status: ProviderCalendarWriteStatus.failed,
            error: e,
          ),
        ),
      );
      // Whatever was written before the failure is shown as it is now.
      await _loadInventory(emit);
    }
  }

  /// Runs [request] and returns the envelope's `data`.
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

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// `yyyy-MM-dd`, the backend's date format.
  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
