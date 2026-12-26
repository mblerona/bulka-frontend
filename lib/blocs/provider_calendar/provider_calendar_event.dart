part of 'provider_calendar_bloc.dart';

sealed class ProviderCalendarEvent {
  const ProviderCalendarEvent();
}

/// Load the host's listings (titles in [languageCode]) and the first
/// item's nights; keeps the selected listing when it's still there.
final class ProviderCalendarRequested extends ProviderCalendarEvent {
  const ProviderCalendarRequested({required this.languageCode});

  final String languageCode;
}

final class ProviderCalendarListingSelected extends ProviderCalendarEvent {
  const ProviderCalendarListingSelected(this.listingId);

  final String listingId;
}

final class ProviderCalendarItemSelected extends ProviderCalendarEvent {
  const ProviderCalendarItemSelected(this.itemId);

  final String itemId;
}

/// Close (block) or open (unblock) the selected item's [dates].
final class ProviderCalendarNightsChanged extends ProviderCalendarEvent {
  const ProviderCalendarNightsChanged({
    required this.dates,
    required this.close,
  });

  final Set<DateTime> dates;
  final bool close;
}
