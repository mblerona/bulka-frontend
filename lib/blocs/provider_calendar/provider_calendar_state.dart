part of 'provider_calendar_bloc.dart';

enum ProviderCalendarStatus { initial, loading, loaded, failed }

enum ProviderCalendarWriteStatus { idle, sending, done, failed }

final class ProviderCalendarWrite {
  const ProviderCalendarWrite({
    this.status = ProviderCalendarWriteStatus.idle,
    this.error,
  });

  final ProviderCalendarWriteStatus status;

  /// Its message is in the app's language.
  final ApiException? error;
}

final class ProviderCalendarState {
  const ProviderCalendarState({
    this.status = ProviderCalendarStatus.initial,
    this.listings = const [],
    this.listingId,
    this.itemId,
    this.inventory,
    this.inventoryStatus = ProviderCalendarStatus.initial,
    this.write = const ProviderCalendarWrite(),
  });

  /// The listings list.
  final ProviderCalendarStatus status;
  final List<CalendarListing> listings;
  final String? listingId;
  final String? itemId;

  /// The selected item's nights; null while loading or after a failure.
  final CalendarInventory? inventory;
  final ProviderCalendarStatus inventoryStatus;
  final ProviderCalendarWrite write;

  CalendarListing? get listing =>
      listings.where((l) => l.id == listingId).firstOrNull;

  CalendarItem? get item =>
      listing?.items.where((i) => i.id == itemId).firstOrNull;

  /// Null when the nights aren't loaded.
  AvailabilityStatus? statusFor(DateTime date) => inventory?.statusFor(date);

  ProviderCalendarState select(String? listingId, String? itemId) =>
      ProviderCalendarState(
        status: status,
        listings: listings,
        listingId: listingId,
        itemId: itemId,
      );

  ProviderCalendarState withInventory(
    CalendarInventory? inventory,
    ProviderCalendarStatus inventoryStatus,
  ) => ProviderCalendarState(
    status: status,
    listings: listings,
    listingId: listingId,
    itemId: itemId,
    inventory: inventory,
    inventoryStatus: inventoryStatus,
    write: write,
  );

  ProviderCalendarState withWrite(ProviderCalendarWrite write) =>
      ProviderCalendarState(
        status: status,
        listings: listings,
        listingId: listingId,
        itemId: itemId,
        inventory: inventory,
        inventoryStatus: inventoryStatus,
        write: write,
      );
}
