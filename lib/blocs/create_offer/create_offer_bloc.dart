import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/core/network/public_api.dart';
import 'package:agroekoturizam/models/create_offer.dart';

part 'create_offer_event.dart';
part 'create_offer_state.dart';

/// The signed-in host's Create Offer wizard on the backend.
///
/// Lookups: property types, and a region's municipalities and a
/// municipality's settlements (categories, amenities and regions come
/// from their own blocs).
///
/// "Објави" does what the website's editor does over several steps:
/// 1. `POST /api/provider/itemized-listings` creates the draft listing;
/// 2. `POST .../{id}/items` adds the accommodation or experience;
///    an experience then gets its time slots
///    (`POST .../items/{itemId}/availability/slots`);
/// 3. each photo: `POST /api/media` (purpose `ListingImage`), then
///    `POST .../{id}/media` (the first is the cover);
/// 4. `PUT .../{id}/cancellation-policy` saves the terms;
/// 5. `POST .../{id}/submit` sends it for review.
///
/// Every answer is the listing with its new version, sent with the next
/// call. If a step fails the listing stays a draft, and trying again
/// carries on from that step.
class CreateOfferBloc extends Bloc<CreateOfferEvent, CreateOfferState> {
  CreateOfferBloc({Dio? dio, Random? random})
    : _dio = dio ?? ApiClient.instance.dio,
      _random = random ?? Random.secure(),
      super(const CreateOfferState()) {
    on<CreateOfferStarted>(_onStarted);
    on<CreateOfferRegionSelected>(_onRegionSelected);
    on<CreateOfferMunicipalitySelected>(_onMunicipalitySelected);
    on<CreateOfferPublished>(_onPublished);
  }

  final Dio _dio;
  final Random _random;

  static const listingsPath = '/api/provider/itemized-listings';
  static const imagePurpose = 'ListingImage';

  // A late answer for a region the host already left doesn't replace the
  // current one.
  int _latestMunicipalities = 0;
  int _latestSettlements = 0;

  Future<void> _onStarted(
    CreateOfferStarted event,
    Emitter<CreateOfferState> emit,
  ) async {
    emit(CreateOfferState(language: event.languageCode));
    try {
      final json = await getPublicList(
        _dio,
        '/api/property-types',
        query: {'lang': event.languageCode},
      );
      emit(
        state.copyWith(
          propertyTypes: [for (final t in json) PropertyType.fromJson(t)],
          propertyTypesStatus: LookupStatus.loaded,
        ),
      );
    } on ApiException {
      emit(state.copyWith(propertyTypesStatus: LookupStatus.failed));
    }
  }

  Future<void> _onRegionSelected(
    CreateOfferRegionSelected event,
    Emitter<CreateOfferState> emit,
  ) async {
    final request = ++_latestMunicipalities;
    _latestSettlements++;
    emit(
      state.copyWith(
        municipalities: const [],
        municipalitiesStatus: LookupStatus.loading,
        settlements: const [],
        settlementsStatus: LookupStatus.initial,
      ),
    );
    try {
      final json = await getPublicList(
        _dio,
        '/api/regions/${Uri.encodeComponent(event.regionId)}/municipalities',
        query: {'lang': state.language},
      );
      if (request != _latestMunicipalities) return;
      emit(
        state.copyWith(
          municipalities: _sorted([for (final m in json) GeoPlace.fromJson(m)]),
          municipalitiesStatus: LookupStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latestMunicipalities) return;
      emit(state.copyWith(municipalitiesStatus: LookupStatus.failed));
    }
  }

  Future<void> _onMunicipalitySelected(
    CreateOfferMunicipalitySelected event,
    Emitter<CreateOfferState> emit,
  ) async {
    final request = ++_latestSettlements;
    emit(
      state.copyWith(
        settlements: const [],
        settlementsStatus: LookupStatus.loading,
      ),
    );
    try {
      final json = await getPublicList(
        _dio,
        '/api/municipalities/${Uri.encodeComponent(event.municipalityId)}'
        '/settlements',
        query: {'lang': state.language},
      );
      if (request != _latestSettlements) return;
      emit(
        state.copyWith(
          settlements: _sorted([for (final s in json) GeoPlace.fromJson(s)]),
          settlementsStatus: LookupStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latestSettlements) return;
      emit(state.copyWith(settlementsStatus: LookupStatus.failed));
    }
  }

  static List<GeoPlace> _sorted(List<GeoPlace> places) =>
      places..sort((a, b) => a.name.compareTo(b.name));

  Future<void> _onPublished(
    CreateOfferPublished event,
    Emitter<CreateOfferState> emit,
  ) async {
    if (state.publish.status == PublishStatus.sending) return;
    final request = event.request;
    var progress = state.publish.progress;
    void report(PublishStage stage) => emit(
      state.copyWith(
        publish: PublishState(
          status: PublishStatus.sending,
          stage: stage,
          progress: progress,
        ),
      ),
    );
    try {
      if (progress.listingId == null) {
        report(PublishStage.listing);
        final listing = await _listing(
          () => _dio.post<Object?>(
            listingsPath,
            data: request.listingBody(_clientDraftId()),
          ),
        );
        progress = progress.copyWith(
          listingId: listing.id,
          version: listing.version,
        );
      }
      final base = '$listingsPath/${Uri.encodeComponent(progress.listingId!)}';

      if (!progress.itemAdded) {
        report(PublishStage.item);
        final listing = await _listing(
          () => _dio.post<Object?>(
            '$base/items',
            data: request.itemBody(progress.version),
          ),
        );
        progress = progress.copyWith(
          version: listing.version,
          itemAdded: true,
          itemId: listing.newItem?.id,
          itemVersion: listing.newItem?.version,
        );
      }

      if (request.isExperience) {
        final itemId = progress.itemId;
        if (itemId == null) {
          throw const ApiException(kind: ApiErrorKind.unknown);
        }
        final slots =
            '$base/items/${Uri.encodeComponent(itemId)}'
            '/availability/slots';
        for (
          var i = progress.slotsWritten;
          i < request.slotStarts.length;
          i++
        ) {
          report(PublishStage.slots);
          final data = await _send(
            () => _dio.post<Object?>(
              slots,
              data: request.slotBody(
                request.slotStarts[i],
                listingVersion: progress.version,
                itemVersion: progress.itemVersion,
              ),
            ),
          );
          final versions = data is Map<String, dynamic> ? data : null;
          final listingVersion = (versions?['listingVersion'] as num?)?.toInt();
          final itemVersion = (versions?['itemVersion'] as num?)?.toInt();
          if (listingVersion == null || itemVersion == null) {
            throw const ApiException(kind: ApiErrorKind.unknown);
          }
          progress = progress.copyWith(
            version: listingVersion,
            itemVersion: itemVersion,
            slotsWritten: i + 1,
          );
        }
      }

      for (var i = progress.photosAttached; i < request.photos.length; i++) {
        report(PublishStage.photos);
        final mediaId = await _upload(request.photos[i]);
        final listing = await _listing(
          () => _dio.post<Object?>(
            '$base/media',
            data: {
              'expectedVersion': progress.version,
              'mediaAssetId': mediaId,
              'isCover': i == 0,
              'sortOrder': i,
              'altText': null,
            },
          ),
        );
        progress = progress.copyWith(
          version: listing.version,
          photosAttached: i + 1,
        );
      }

      if (!progress.termsSaved) {
        report(PublishStage.terms);
        final listing = await _listing(
          () => _dio.put<Object?>(
            '$base/cancellation-policy',
            data: request.termsBody(progress.version),
          ),
        );
        progress = progress.copyWith(
          version: listing.version,
          termsSaved: true,
        );
      }

      report(PublishStage.submit);
      await _listing(
        () => _dio.post<Object?>(
          '$base/submit',
          data: {'expectedVersion': progress.version},
        ),
      );
      emit(
        state.copyWith(
          publish: PublishState(status: PublishStatus.done, progress: progress),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          publish: PublishState(
            status: PublishStatus.failed,
            stage: state.publish.stage,
            progress: progress,
            error: e,
          ),
        ),
      );
    }
  }

  /// The backend keeps one draft per id, so a repeated create doesn't make
  /// a second listing.
  String _clientDraftId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [
      for (final b in bytes) b.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  /// The listing's id and version, and its newest item (the one just
  /// added, for an experience's time slots).
  Future<({String id, int version, ({String id, int version})? newItem})>
  _listing(Future<Response<Object?>> Function() request) async {
    final data = await _send(request);
    if (data is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final id = data['id']?.toString();
    final version = (data['version'] as num?)?.toInt();
    if (id == null || id.isEmpty || version == null) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final items = data['items'];
    ({String id, int version})? newItem;
    if (items is List) {
      for (final item in items.reversed) {
        if (item is! Map<String, dynamic> || item['isReference'] == true) {
          continue;
        }
        final itemId = item['id']?.toString();
        if (itemId == null) continue;
        newItem = (
          id: itemId,
          version: (item['version'] as num?)?.toInt() ?? 0,
        );
        break;
      }
    }
    return (id: id, version: version, newItem: newItem);
  }

  /// Uploads [photo] (multipart `file` + `purpose`) and returns the media
  /// asset id.
  Future<String> _upload(OfferPhoto photo) async {
    final MultipartFile file;
    try {
      file = await MultipartFile.fromFile(photo.path, filename: photo.name);
    } on Object {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final data = await _send(
      () => _dio.post<Object?>(
        '/api/media',
        data: FormData.fromMap({'file': file, 'purpose': imagePurpose}),
      ),
    );
    final id = data is Map<String, dynamic> ? data['id']?.toString() : null;
    if (id == null || id.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return id;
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
}
