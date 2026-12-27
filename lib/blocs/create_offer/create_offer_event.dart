part of 'create_offer_bloc.dart';

sealed class CreateOfferEvent {
  const CreateOfferEvent();
}

/// The wizard opened: forget the last offer and load the property types
/// in [languageCode].
final class CreateOfferStarted extends CreateOfferEvent {
  const CreateOfferStarted(this.languageCode);

  final String languageCode;
}

/// Load the region's municipalities.
final class CreateOfferRegionSelected extends CreateOfferEvent {
  const CreateOfferRegionSelected(this.regionId);

  final String regionId;
}

/// Load the municipality's settlements.
final class CreateOfferMunicipalitySelected extends CreateOfferEvent {
  const CreateOfferMunicipalitySelected(this.municipalityId);

  final String municipalityId;
}

/// "Објави": create the listing and send it for review, or carry on
/// after a failed try.
final class CreateOfferPublished extends CreateOfferEvent {
  const CreateOfferPublished(this.request);

  final CreateOfferRequest request;
}
