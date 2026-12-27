part of 'create_offer_bloc.dart';

enum LookupStatus { initial, loading, loaded, failed }

enum PublishStatus { idle, sending, done, failed }

/// What "Објави" is doing (or was doing when it failed).
enum PublishStage { listing, item, slots, photos, terms, submit }

/// How far a publish got, so trying again carries on from there.
final class PublishProgress {
  const PublishProgress({
    this.listingId,
    this.version = 0,
    this.itemAdded = false,
    this.itemId,
    this.itemVersion = 0,
    this.slotsWritten = 0,
    this.photosAttached = 0,
    this.termsSaved = false,
  });

  final String? listingId;

  /// The listing's version, sent with the next change.
  final int version;
  final bool itemAdded;
  final String? itemId;
  final int itemVersion;
  final int slotsWritten;
  final int photosAttached;
  final bool termsSaved;

  PublishProgress copyWith({
    String? listingId,
    int? version,
    bool? itemAdded,
    String? itemId,
    int? itemVersion,
    int? slotsWritten,
    int? photosAttached,
    bool? termsSaved,
  }) => PublishProgress(
    listingId: listingId ?? this.listingId,
    version: version ?? this.version,
    itemAdded: itemAdded ?? this.itemAdded,
    itemId: itemId ?? this.itemId,
    itemVersion: itemVersion ?? this.itemVersion,
    slotsWritten: slotsWritten ?? this.slotsWritten,
    photosAttached: photosAttached ?? this.photosAttached,
    termsSaved: termsSaved ?? this.termsSaved,
  );
}

final class PublishState {
  const PublishState({
    this.status = PublishStatus.idle,
    this.stage,
    this.progress = const PublishProgress(),
    this.error,
  });

  final PublishStatus status;
  final PublishStage? stage;
  final PublishProgress progress;

  /// Its message is in the app's language.
  final ApiException? error;

  /// The listing exists on the backend (as a draft until it's submitted).
  bool get savedAsDraft => progress.listingId != null;
}

final class CreateOfferState {
  const CreateOfferState({
    this.language = 'mk',
    this.propertyTypes = const [],
    this.propertyTypesStatus = LookupStatus.loading,
    this.municipalities = const [],
    this.municipalitiesStatus = LookupStatus.initial,
    this.settlements = const [],
    this.settlementsStatus = LookupStatus.initial,
    this.publish = const PublishState(),
  });

  final String language;
  final List<PropertyType> propertyTypes;
  final LookupStatus propertyTypesStatus;

  /// The selected region's.
  final List<GeoPlace> municipalities;
  final LookupStatus municipalitiesStatus;

  /// The selected municipality's.
  final List<GeoPlace> settlements;
  final LookupStatus settlementsStatus;
  final PublishState publish;

  CreateOfferState copyWith({
    List<PropertyType>? propertyTypes,
    LookupStatus? propertyTypesStatus,
    List<GeoPlace>? municipalities,
    LookupStatus? municipalitiesStatus,
    List<GeoPlace>? settlements,
    LookupStatus? settlementsStatus,
    PublishState? publish,
  }) => CreateOfferState(
    language: language,
    propertyTypes: propertyTypes ?? this.propertyTypes,
    propertyTypesStatus: propertyTypesStatus ?? this.propertyTypesStatus,
    municipalities: municipalities ?? this.municipalities,
    municipalitiesStatus: municipalitiesStatus ?? this.municipalitiesStatus,
    settlements: settlements ?? this.settlements,
    settlementsStatus: settlementsStatus ?? this.settlementsStatus,
    publish: publish ?? this.publish,
  );
}
