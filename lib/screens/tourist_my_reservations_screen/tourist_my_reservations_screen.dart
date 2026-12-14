import 'package:flutter/material.dart';
import 'package:bulka_frontend/widgets/provider_listing_photo.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:bulka_frontend/blocs/listings/listings_bloc.dart';
import 'package:bulka_frontend/blocs/public_listings/public_listings_bloc.dart';
import 'package:bulka_frontend/core/utils/booked_listing.dart';
import 'package:bulka_frontend/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:bulka_frontend/core/constants/app_colors.dart';
import 'package:bulka_frontend/core/constants/app_dimensions.dart';
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/utils/date_range_format.dart';
import 'package:bulka_frontend/core/utils/price_format.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/models/reservation.dart';
import 'package:bulka_frontend/widgets/load_failed_message.dart';
import 'package:bulka_frontend/widgets/screen_header.dart';
import 'package:bulka_frontend/widgets/status_badge.dart';

enum ReservationsTab { upcoming, past }

/// The Figma "26 – Buyer · My Bookings" frame (both the "Претстојни" and
/// "Минати" (26b) states) — one screen, one local [ReservationsTab], not
/// two routes. Shows the signed-in Tourist's bookings from
/// `GET /api/bookings` (loaded on open), plus any made in the app, which
/// are still local; both come from `ReservationsBloc`.
class TouristMyReservationsScreen extends StatefulWidget {
  const TouristMyReservationsScreen({
    super.key,
    this.initialTab = ReservationsTab.upcoming,
  });

  final ReservationsTab initialTab;

  @override
  State<TouristMyReservationsScreen> createState() =>
      _TouristMyReservationsScreenState();
}

class _TouristMyReservationsScreenState
    extends State<TouristMyReservationsScreen> {
  // Read here; `build` watches the same blocs so the screen rebuilds.
  ReservationsState get _reservations => context.read<ReservationsBloc>().state;
  ListingsState get _listings => context.read<ListingsBloc>().state;

  late ReservationsTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _loadBookings();
  }

  /// The signed-in Tourist's bookings from the backend (again on every
  /// visit, so status changes show up).
  void _loadBookings() {
    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId == null) return;
    context.read<ReservationsBloc>().add(MyBookingsRequested(userId));
  }

  /// The signed-in Tourist's own bookings, matched by account id.
  List<Reservation> get _myReservations =>
      _reservations.forGuest(context.read<AuthBloc>().state.user?.id);

  List<Reservation> get _upcoming => _myReservations
      .where(
        (r) =>
            r.status == ReservationStatus.pending ||
            r.status == ReservationStatus.accepted,
      )
      .toList();

  List<Reservation> get _past => _myReservations
      .where((r) => r.status == ReservationStatus.completed)
      .toList();

  // TODO: `rejected`/`cancelled` reservations are intentionally not shown
  // in either tab yet. They remain safely in `ReservationsBloc`'s
  // shared state (nothing here hides or deletes them) — only this
  // screen's presentation of them is undecided, pending product
  // confirmation of where a no-longer-active reservation belongs on this
  // screen. Do not silently fold them into either tab above.

  /// Bookings only carry their listing's id, so a listing the Tourist
  /// hasn't opened or seen on Home is loaded here, for the card's photo.
  /// The bloc skips listings it already has or already looked for.
  void _loadBookedListings(List<Reservation> reservations) {
    final loaded = context.read<PublicListingsBloc>().state;
    final missing = {
      for (final r in reservations)
        if (r.isFromBackend &&
            r.listingId != null &&
            loaded.byId(r.listingId!) == null)
          r.listingId!,
    };
    if (missing.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PublicListingsBloc>().add(BookedListingsRequested(missing));
    });
  }

  ProviderListing? _resolveListing(Reservation reservation) {
    final listing = listingForReservation(context, reservation);
    if (listing != null) return listing;
    for (final listing in _listings.listings) {
      if (listing.title == reservation.listingName) return listing;
    }
    return null;
  }

  List<(Reservation, ProviderListing)> _resolvedEntries(
    List<Reservation> reservations,
  ) {
    final entries = <(Reservation, ProviderListing)>[];
    for (final reservation in reservations) {
      final listing = _resolveListing(reservation);
      if (listing != null) entries.add((reservation, listing));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthBloc>();
    context.watch<ReservationsBloc>();
    context.watch<ListingsBloc>();
    context.watch<PublicListingsBloc>();
    final entries = _resolvedEntries(
      _tab == ReservationsTab.upcoming ? _upcoming : _past,
    );
    _loadBookedListings(_myReservations);

    return Scaffold(
      backgroundColor: AppColors.beigeBackground,
      body: Column(
        children: [
          ScreenHeader(
            showActions: true,
            title: AppStrings.myReservationsTitle,
            titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsCompactHeaderGap,
          ),
          _TabsToggle(
            selected: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: entries.isEmpty
                  ? switch (_reservations.fetchStatus) {
                      BookingsLoadStatus.loading => const Padding(
                        padding: EdgeInsets.all(
                          AppDimensions.dsBodyHorizontalPadding,
                        ),
                        child: SectionLoadingIndicator(),
                      ),
                      BookingsLoadStatus.failed => Padding(
                        padding: const EdgeInsets.all(
                          AppDimensions.dsBodyHorizontalPadding,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: LoadFailedMessage(
                            message: AppStrings.myReservationsLoadFailed,
                            onRetry: _loadBookings,
                          ),
                        ),
                      ),
                      _ => _EmptyState(tab: _tab),
                    }
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        left: AppDimensions.dsBodyHorizontalPadding,
                        right: AppDimensions.dsBodyHorizontalPadding,
                        top: AppDimensions.myReservationsListVerticalPadding,
                        bottom: AppDimensions.profileBodyBottomPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            _tab == ReservationsTab.upcoming
                                ? _UpcomingCard(
                                    reservation: entries[i].$1,
                                    listing: entries[i].$2,
                                  )
                                : _PastCard(
                                    reservation: entries[i].$1,
                                    listing: entries[i].$2,
                                  ),
                            if (i != entries.length - 1)
                              const SizedBox(
                                height: AppDimensions.myReservationsCardGap,
                              ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabsToggle extends StatelessWidget {
  const _TabsToggle({required this.selected, required this.onChanged});

  final ReservationsTab selected;
  final ValueChanged<ReservationsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.myReservationsTabsTopPadding,
        bottom: AppDimensions.myReservationsTabsBottomPadding,
      ),
      child: Container(
        height: AppDimensions.providerSubjectToggleHeight,
        padding: const EdgeInsets.all(AppDimensions.dsToggleContainerPadding),
        decoration: BoxDecoration(
          color: AppColors.profileStatCardBackground,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: _TabOption(
                label: AppStrings.upcomingTabLabel,
                isSelected: selected == ReservationsTab.upcoming,
                onTap: () => onChanged(ReservationsTab.upcoming),
              ),
            ),
            const SizedBox(width: AppDimensions.dsToggleOptionGap),
            Expanded(
              child: _TabOption(
                label: AppStrings.pastTabLabel,
                isSelected: selected == ReservationsTab.past,
                onTap: () => onChanged(ReservationsTab.past),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabOption extends StatelessWidget {
  const _TabOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.agroForest950 : Colors.transparent,
          borderRadius: BorderRadius.circular(
            AppDimensions.providerSubjectToggleOptionRadius,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: AppDimensions.dsToggleFontSize,
            color: isSelected ? AppColors.white : AppColors.agroForest950,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tab});

  final ReservationsTab tab;

  @override
  Widget build(BuildContext context) {
    // No empty-state design exists in either Figma frame yet — this is a
    // minimal placeholder using existing typography/colors only, easy to
    // replace once one does.
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.dsBodyHorizontalPadding,
        ),
        child: Text(
          tab == ReservationsTab.upcoming
              ? AppStrings.myReservationsEmptyUpcoming
              : AppStrings.myReservationsEmptyPast,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: AppDimensions.detailsBodyFontSize,
            color: AppColors.profileSecondaryText,
          ),
        ),
      ),
    );
  }
}

String _guestsLabel(int count) {
  final suffix = count == 1
      ? AppStrings.reservationGuestSingular
      : AppStrings.reservationGuestsPlural;
  return '$count $suffix';
}

/// The dates of a stay, e.g. "12–15 авг 2026"; the day and start time of
/// anything else, e.g. "12 авг 2026, 10:00".
String _whenLabel(Reservation reservation) {
  final start = reservation.startTime;
  if (start != null) return '${formatDateShort(start)}, ${formatTime(start)}';
  return formatDateRangeShortWithYear(
    reservation.startDate,
    reservation.endDate,
  );
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.reservation, required this.listing});

  final Reservation reservation;
  final ProviderListing listing;

  String get _metaLine =>
      '${_whenLabel(reservation)}'
      ' · ${_guestsLabel(reservation.guestCount)}';

  String get _actionLabel {
    if (reservation.totalAmount == null) {
      return AppStrings.myReservationsDetailsButton;
    }
    return '${AppStrings.myReservationsDetailsButton} · '
        '${formatPrice(reservation.totalAmount!)} ${AppStrings.wizardPriceSuffix}';
  }

  @override
  Widget build(BuildContext context) {
    return _ReservationCard(
      listing: listing,
      statusLabel: reservation.status.touristLabel,
      metaLine: _metaLine,
      actionLabel: _actionLabel,
      onTap: () => context.push(AppRoutes.reservationDetails(reservation.id)),
    );
  }
}

class _PastCard extends StatelessWidget {
  const _PastCard({required this.reservation, required this.listing});

  final Reservation reservation;
  final ProviderListing listing;

  String get _metaLine =>
      '${_whenLabel(reservation)}'
      ' · ${_guestsLabel(reservation.guestCount)}';

  @override
  Widget build(BuildContext context) {
    // A backend booking: while the backend takes a review (completed, not
    // reviewed yet, before the deadline). A local one: until reviewed.
    final followUp = reservation.followUp;
    final alreadyReviewed = followUp != null
        ? !followUp.canReview(DateTime.now())
        : context
              .watch<ListingReviewsBloc>()
              .state
              .hasReviewForReservation(reservation.id);
    return _ReservationCard(
      listing: listing,
      statusLabel: reservation.status.touristLabel,
      metaLine: _metaLine,
      actionLabel: AppStrings.leaveReviewButton,
      // No Figma design exists yet for an "already reviewed" state
      // (badge/label) — `enabled: false` only dims/disables the existing
      // action visually (same convention as ListingDetailsScreen's
      // non-bookable categories), rather than inventing new UI. TODO:
      // replace with a real "already reviewed" visual treatment once one
      // is designed. Real duplicate-review prevention lives in
      // `ListingReviewsBloc` regardless of this check.
      enabled: !alreadyReviewed,
      onTap: () => context.push(AppRoutes.leaveReview(reservation.id)),
    );
  }
}

/// Shared card shell for both tabs — pixel-identical to Search Results'
/// own listing cards (image/placeholder, info padding/gap, title+pill row,
/// meta line, full-width action button) except the top-right pill shows a
/// reservation status instead of a price, and the action button's
/// label/behavior differs per tab.
class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.listing,
    required this.statusLabel,
    required this.metaLine,
    required this.actionLabel,
    required this.onTap,
    this.enabled = true,
  });

  final ProviderListing listing;
  final String statusLabel;
  final String metaLine;
  final String actionLabel;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.profileStatCardBackground,
            border: Border.all(color: AppColors.profileStatCardBorder),
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderListingPhoto(
                listing: listing,
                width: double.infinity,
                height: AppDimensions.offersCardImageHeight,
                placeholderColor: AppColors.profileSoftMint,
              ),
              Padding(
                padding: const EdgeInsets.all(
                  AppDimensions.offersCardInfoPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            listing.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: AppDimensions.offersCardTitleFontSize,
                              color: AppColors.agroForest950,
                            ),
                          ),
                        ),
                        StatusBadge(
                          label: statusLabel,
                          backgroundColor: AppColors.profileSoftMint,
                          textColor: AppColors.agroInk500,
                          horizontalPadding:
                              AppDimensions.profileRoleBadgeHorizontalPadding,
                          verticalPadding:
                              AppDimensions.profileRoleBadgeVerticalPadding,
                          fontSize: AppDimensions.profileRoleBadgeFontSize,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.offersCardInfoGap),
                    Text(
                      listing.location,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: AppDimensions.offersCardMetaFontSize,
                        color: AppColors.profileSecondaryText,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.offersCardInfoGap),
                    Text(
                      metaLine,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: AppDimensions.offersCardMetaFontSize,
                        color: AppColors.profileSecondaryText,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.offersCardInfoGap),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical:
                            AppDimensions.dashboardActionButtonVerticalPadding,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border.all(color: AppColors.agroBorder300),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.dashboardActionButtonRadius,
                        ),
                      ),
                      child: Text(
                        actionLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppDimensions.dashboardActionButtonFontSize,
                          color: AppColors.agroInk500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
