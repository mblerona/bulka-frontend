import 'package:flutter/material.dart';
import 'package:agroekoturizam/widgets/provider_listing_photo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/core/routing/app_router.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';
import 'package:agroekoturizam/core/utils/price_format.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'package:agroekoturizam/widgets/booking_chat_launcher.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';
import 'package:agroekoturizam/widgets/status_badge.dart';

/// The Figma "25 – Buyer · Booking Confirmed" frame — reached only after
/// `ReservationsBloc` (`ReservationRequested`) has already created a real
/// [reservation]; this screen never creates one itself, only displays the
/// completed result.
///
/// Per the app's actual reservation lifecycle, a Tourist booking always
/// starts `pending` (the same Provider Dashboard accept/reject queue every
/// other reservation already goes through — see
/// `ReservationsBloc`'s booking handler), so the
/// heading/subtitle text is deliberately NOT Figma's literal "Резервацијата
/// е потврдена!" (which would misrepresent a still-pending booking as
/// provider-approved) — only the wording differs; the layout/styling below
/// is otherwise an exact match.
///
/// With [isDetailsView] it is the booking's details screen, opened from My
/// Reservations' "Прегледај детали": the booking's status replaces the
/// "request sent" block, there are no action buttons, and back returns to
/// My Reservations. A backend booking the Tourist may still cancel
/// (`canSelfCancel`) gets "Откажи резервација", and a confirmed one "Пиши
/// му на домаќинот" (neither is in the Figma design).
/// Bookings that aren't stays (e.g. experiences) show their date and time
/// slot instead of check-in/check-out, and only the total price.
class ReservationConfirmationScreen extends StatelessWidget {
  const ReservationConfirmationScreen({
    super.key,
    required this.reservation,
    required this.listing,
    this.isDetailsView = false,
  });

  final Reservation reservation;
  final ProviderListing listing;
  final bool isDetailsView;

  /// Only backend bookings can be cancelled from the app, and only while
  /// the backend allows it.
  bool get _canCancel =>
      reservation.isFromBackend &&
      reservation.canSelfCancel &&
      (reservation.status == ReservationStatus.pending ||
          reservation.status == ReservationStatus.accepted);

  int get _nights =>
      reservation.endDate.difference(reservation.startDate).inDays;

  // Clear the Reservations tab first, so it doesn't reopen on this screen.
  void _backToHome(BuildContext context) =>
      resetTabThenGo(AppRoutes.reservations, AppRoutes.home);

  void _viewMyReservations(BuildContext context) =>
      context.go(AppRoutes.reservations);

  @override
  Widget build(BuildContext context) {
    final nights = _nights;
    final nightlyPrice = reservation.nightlyPriceAtBooking ?? listing.price;
    final subtotal = nightlyPrice * nights;
    final serviceFee = reservation.serviceFee ?? 0;
    // A backend booking shows only what the backend charged
    // (`priceAmountSnapshot`): it has no service fee, and its nights can
    // cost different amounts. None at all if the backend sent no price,
    // rather than one made up from the listing.
    final fromBackend = reservation.isFromBackend;
    final total = fromBackend
        ? reservation.totalAmount
        : reservation.totalAmount ?? (subtotal + serviceFee);

    // The reservation is already created — there is no safe "back"
    // destination that isn't the (already-submitted) booking form, so both
    // the system back gesture and the header's own back arrow are treated
    // like "Назад кон почетна" instead.
    // (The details view is a normal pushed screen, so back just pops.)
    return PopScope(
      canPop: isDetailsView,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _backToHome(context);
      },
      child: _CancelResultListener(
        reservationId: reservation.id,
        child: Scaffold(
          backgroundColor: AppColors.beigeBackground,
          body: Column(
            children: [
              ScreenHeader(
                title: AppStrings.reservationFlowTitle,
                titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
                bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
                contentGap: AppDimensions.dsCompactHeaderGap,
                onBackPressed: isDetailsView
                    ? null
                    : () => _backToHome(context),
                showActions: true,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isDetailsView)
                          _StatusBlock(status: reservation.status)
                        else
                          const _SuccessBlock(),
                        _ListingCardRow(listing: listing),
                        const _SectionDivider(),
                        _TripDetailsSection(reservation: reservation),
                        const _SectionDivider(),
                        if (total != null) ...[
                          _PriceBreakdownSection(
                            showNights:
                                !fromBackend &&
                                !reservation.isTimed &&
                                nights > 0,
                            nightlyPrice: nightlyPrice,
                            nights: nights,
                            subtotal: subtotal,
                            serviceFee: serviceFee,
                            total: total,
                          ),
                          const _SectionDivider(),
                        ],
                        _ReferenceSection(reservation: reservation),
                        if (isDetailsView) ...[
                          if (reservation.canChat)
                            _MessageHostSection(reservation: reservation),
                          if (_canCancel)
                            _CancelSection(reservation: reservation),
                          const SizedBox(
                            height: AppDimensions.successActionsBottomPadding,
                          ),
                        ] else
                          _ActionsSection(
                            onViewReservations: () =>
                                _viewMyReservations(context),
                            onBackHome: () => _backToHome(context),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows how cancelling this booking went, in a snack bar. Around the whole
/// screen, since the cancel button itself goes away once it's cancelled.
class _CancelResultListener extends StatelessWidget {
  const _CancelResultListener({
    required this.reservationId,
    required this.child,
  });

  final String reservationId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReservationsBloc, ReservationsState>(
      listenWhen: (previous, current) =>
          current.cancel.bookingId == reservationId &&
          previous.cancel.status != current.cancel.status,
      listener: (context, state) {
        final message = switch (state.cancel.status) {
          BookingCancelStatus.cancelled =>
            AppStrings.reservationCancelledMessage,
          BookingCancelStatus.failed => state.cancel.error?.message,
          _ => null,
        };
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: child,
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsBodyHorizontalPadding,
      ),
      child: Container(height: 1, color: AppColors.agroBorder300),
    );
  }
}

class _SuccessBlock extends StatelessWidget {
  const _SuccessBlock();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.confirmationSuccessTopPadding,
        bottom: AppDimensions.successBottomPadding,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: AppDimensions.successCircleSize,
              height: AppDimensions.successCircleSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.agroGreen700,
                shape: BoxShape.circle,
              ),
              child: const Text(
                '✓',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimensions.successCheckFontSize,
                  color: AppColors.white,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.successBlockGap),
            Text(
              AppStrings.bookingRequestSentHeading,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.successHeadingFontSize,
                color: AppColors.agroForest950,
              ),
            ),
            const SizedBox(height: AppDimensions.successBlockGap),
            Text(
              AppStrings.bookingRequestSentSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.successSubtitleFontSize,
                color: AppColors.agroInk500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The details view's top block: the booking's status, with the same badge
/// My Reservations' cards show.
class _StatusBlock extends StatelessWidget {
  const _StatusBlock({required this.status});

  final ReservationStatus status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.detailsSectionVerticalPadding,
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.reservationStatusBottomPadding,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppStrings.reservationDetailsStatusLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.detailsBodyFontSize,
                color: AppColors.profileSecondaryText,
              ),
            ),
          ),
          StatusBadge(
            label: status.touristLabel,
            backgroundColor: AppColors.profileSoftMint,
            textColor: AppColors.agroInk500,
            horizontalPadding: AppDimensions.profileRoleBadgeHorizontalPadding,
            verticalPadding: AppDimensions.profileRoleBadgeVerticalPadding,
            fontSize: AppDimensions.profileRoleBadgeFontSize,
          ),
        ],
      ),
    );
  }
}

class _ListingCardRow extends StatelessWidget {
  const _ListingCardRow({required this.listing});

  final ProviderListing listing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.dsBodyHorizontalPadding,
        8,
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.detailsSectionVerticalPadding,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
            child: ProviderListingPhoto(
              listing: listing,
              width: AppDimensions.confirmationThumbSize,
              height: AppDimensions.confirmationThumbSize,
              placeholderColor: AppColors.agroGreen100,
            ),
          ),
          const SizedBox(width: AppDimensions.calendarListingContextGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  listing.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppDimensions.detailsHostNameFontSize,
                    color: AppColors.agroForest950,
                  ),
                ),
                const SizedBox(height: AppDimensions.chatListContentGap),
                Text(
                  listing.location,
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: AppDimensions.offersCardMetaFontSize,
                    color: AppColors.profileSecondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _detailRow(String label, String value, {bool boldValue = true}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: AppDimensions.detailsBodyFontSize,
          color: AppColors.profileSecondaryText,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: boldValue ? FontWeight.w600 : FontWeight.w400,
          fontSize: AppDimensions.detailsBodyFontSize,
          color: AppColors.agroForest950,
        ),
      ),
    ],
  );
}

class _TripDetailsSection extends StatelessWidget {
  const _TripDetailsSection({required this.reservation});

  final Reservation reservation;

  String get _guestsValue {
    final suffix = reservation.guestCount == 1
        ? AppStrings.reservationGuestSingular
        : AppStrings.reservationGuestsPlural;
    return '${reservation.guestCount} $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsBodyHorizontalPadding,
        vertical: AppDimensions.detailsSectionVerticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            reservation.isTimed
                ? AppStrings.bookingDetailsHeading
                : AppStrings.tripDetailsHeading,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: AppDimensions.detailsSectionHeadingFontSize,
              color: AppColors.agroForest950,
            ),
          ),
          const SizedBox(height: AppDimensions.detailsAmenityListGap),
          if (reservation.startTime case final start?) ...[
            _detailRow(
              AppStrings.reservationDateLabel,
              formatDateShort(reservation.startDate),
            ),
            const SizedBox(height: AppDimensions.detailsAmenityListGap),
            _detailRow(
              AppStrings.reservationTimeLabel,
              formatTimeRange(start, reservation.endTime),
            ),
          ] else ...[
            _detailRow(
              AppStrings.checkInLabel,
              formatDateShort(reservation.startDate),
            ),
            const SizedBox(height: AppDimensions.detailsAmenityListGap),
            _detailRow(
              AppStrings.checkOutLabel,
              formatDateShort(reservation.endDate),
            ),
          ],
          const SizedBox(height: AppDimensions.detailsAmenityListGap),
          _detailRow(AppStrings.wizardGuestsLabel, _guestsValue),
        ],
      ),
    );
  }
}

class _PriceBreakdownSection extends StatelessWidget {
  const _PriceBreakdownSection({
    required this.showNights,
    required this.nightlyPrice,
    required this.nights,
    required this.subtotal,
    required this.serviceFee,
    required this.total,
  });

  /// The "price x nights" and service fee rows: only for stays. Other
  /// bookings show just the total.
  final bool showNights;
  final double nightlyPrice;
  final int nights;
  final double subtotal;
  final double serviceFee;
  final double total;

  @override
  Widget build(BuildContext context) {
    final nightsWord = nights == 1
        ? AppStrings.nightSingular
        : AppStrings.nightsPlural;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsBodyHorizontalPadding,
        vertical: AppDimensions.detailsSectionVerticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.paymentDetailsHeading,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: AppDimensions.detailsSectionHeadingFontSize,
              color: AppColors.agroForest950,
            ),
          ),
          if (showNights) ...[
            const SizedBox(height: AppDimensions.detailsAmenityListGap),
            _detailRow(
              '${formatPrice(nightlyPrice)} ${AppStrings.wizardPriceSuffix} '
                  'x $nights $nightsWord',
              '${formatPrice(subtotal)} ${AppStrings.wizardPriceSuffix}',
            ),
            const SizedBox(height: AppDimensions.detailsAmenityListGap),
            _detailRow(
              AppStrings.serviceFeeLabel,
              '${formatPrice(serviceFee)} ${AppStrings.wizardPriceSuffix}',
            ),
            const SizedBox(height: AppDimensions.detailsAmenityListGap),
            Container(height: 1, color: AppColors.agroBorder300),
          ],
          const SizedBox(height: AppDimensions.detailsAmenityListGap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.totalLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.confirmationTotalFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
              Text(
                '${formatPrice(total)} ${AppStrings.wizardPriceSuffix}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimensions.confirmationTotalFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReferenceSection extends StatelessWidget {
  const _ReferenceSection({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsBodyHorizontalPadding,
        vertical: AppDimensions.detailsSectionVerticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.reservationNumberLabel,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsFieldLabelFontSize,
              color: AppColors.profileSecondaryText,
            ),
          ),
          const SizedBox(height: AppDimensions.chatListContentGap),
          Text(
            '#${reservation.bookingReference}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.detailsHostNameFontSize,
              color: AppColors.agroForest950,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsSection extends StatelessWidget {
  const _ActionsSection({
    required this.onViewReservations,
    required this.onBackHome,
  });

  final VoidCallback onViewReservations;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.successActionsTopPadding,
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.successActionsBottomPadding,
      ),
      child: Column(
        children: [
          PrimaryButton(
            label: AppStrings.viewMyReservationsButton,
            backgroundColor: AppColors.actionPrimary,
            onPressed: onViewReservations,
          ),
          const SizedBox(height: AppDimensions.successActionsGap),
          SecondaryButton(
            label: AppStrings.backToHomeButton,
            onPressed: onBackHome,
          ),
        ],
      ),
    );
  }
}

/// "Пиши му на домаќинот" on a confirmed booking (not in the Figma design):
/// opens the booking's conversation with the host.
class _MessageHostSection extends StatelessWidget {
  const _MessageHostSection({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.successActionsTopPadding,
        AppDimensions.dsBodyHorizontalPadding,
        0,
      ),
      child: BookingChatLauncher(
        reservation: reservation,
        asProvider: false,
        builder: (context, onPressed) => PrimaryButton(
          label: AppStrings.bookingMessageHostButton,
          backgroundColor: AppColors.actionPrimary,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// "Откажи резервација" with the backend's deadline under it. Asks first,
/// with an optional reason; [_CancelResultListener] reports the result.
class _CancelSection extends StatelessWidget {
  const _CancelSection({required this.reservation});

  final Reservation reservation;

  Future<void> _confirmAndCancel(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (reason == null || !context.mounted) return;
    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId == null) return;
    context.read<ReservationsBloc>().add(
      BookingCancelRequested(reservation.id, userId: userId, reason: reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cancelling = context.select<ReservationsBloc, bool>(
      (bloc) =>
          bloc.state.cancel.status == BookingCancelStatus.cancelling &&
          bloc.state.cancel.bookingId == reservation.id,
    );
    final deadline = reservation.cancelDeadline;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.dsBodyHorizontalPadding,
        AppDimensions.successActionsTopPadding,
        AppDimensions.dsBodyHorizontalPadding,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecondaryButton(
            label: AppStrings.cancelReservationButton,
            backgroundColor: AppColors.white,
            borderColor: AppColors.settingsDangerColor,
            textColor: AppColors.settingsDangerColor,
            onPressed: cancelling ? null : () => _confirmAndCancel(context),
          ),
          if (deadline != null) ...[
            const SizedBox(height: AppDimensions.chatListContentGap),
            Text(
              AppStrings.cancelReservationDeadline(
                '${formatDateShort(deadline)}, ${formatTime(deadline)}',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dsFieldLabelFontSize,
                color: AppColors.profileSecondaryText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pops with the (possibly empty) reason when confirmed, or null.
class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.cancelReservationDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.cancelReservationDialogMessage),
          const SizedBox(height: AppDimensions.successActionsGap),
          TextField(
            controller: _reason,
            maxLines: 3,
            minLines: 1,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: AppStrings.cancelReservationReasonHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.cancelReservationDialogKeep,
            style: const TextStyle(color: AppColors.agroForest950),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _reason.text),
          child: Text(
            AppStrings.cancelReservationButton,
            style: const TextStyle(
              color: AppColors.settingsDangerColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
