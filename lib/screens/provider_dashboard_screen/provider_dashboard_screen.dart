import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/guest_ratings/guest_ratings_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'package:agroekoturizam/widgets/booking_chat_launcher.dart';
import 'package:agroekoturizam/widgets/load_failed_message.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/status_badge.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  // Read here; `build` watches the same blocs so the screen rebuilds.
  ListingsState get _listings => context.read<ListingsBloc>().state;
  GuestRatingsState get _ratings => context.read<GuestRatingsBloc>().state;

  /// Only navigates into the rating form for a reservation that hasn't
  /// been rated yet — Figma has no "already rated" visual state, so
  /// there's nothing to show here yet (see the TODO on `_RateGuestAction`
  /// below); this just makes sure a second tap can't re-open the form and
  /// attempt a duplicate submission.
  void _handleRateGuest(Reservation reservation) {
    final followUp = reservation.followUp;
    if (followUp != null) {
      if (!followUp.canRateGuest(DateTime.now())) return;
    } else if (_ratings.hasRating(reservation.id)) {
      return;
    }
    context.push(AppRoutes.rateGuest(reservation.id));
  }

  Widget? _rateAction(Reservation reservation, DateTime now) {
    final followUp = reservation.followUp;
    if (followUp == null || followUp.canRateGuest(now)) {
      return _RateGuestAction(onTap: () => _handleRateGuest(reservation));
    }
    if (!followUp.guestRated) return null;
    return Text(
      AppStrings.dashboardGuestRated,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: AppDimensions.dashboardReservationMetaFontSize,
        color: AppColors.agroGreen700,
      ),
    );
  }

  /// "Заврши" / "Не се појави": final once recorded, so it asks first.
  Future<void> _recordOutcome(
    String bookingId, {
    required bool completed,
  }) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          completed
              ? AppStrings.outcomeCompletedDialogTitle
              : AppStrings.outcomeNoShowDialogTitle,
        ),
        content: Text(AppStrings.outcomeDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppStrings.cancelReservationDialogKeep,
              style: const TextStyle(color: AppColors.agroForest950),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppStrings.outcomeDialogConfirm,
              style: const TextStyle(
                color: AppColors.agroForest950,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    context.read<ProviderBookingsBloc>().add(
      ProviderBookingOutcomeRecorded(bookingId, completed: completed),
    );
  }

  String? get _userId => context.read<AuthBloc>().state.user?.id;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  /// The signed-in Provider's bookings from the backend, again on every
  /// visit so new requests show up. Without a signed-in user (tests, the
  /// screen catalog) the sample reservations are shown instead.
  void _loadBookings() {
    final userId = _userId;
    if (userId == null) return;
    context.read<ProviderBookingsBloc>().add(ProviderBookingsRequested(userId));
    context.read<ProviderListingsBloc>().add(ProviderListingsRequested(userId));
  }

  /// The backend needs a reason to reject (`BOOKING_REJECT_REASON_REQUIRED`),
  /// so "Одбиј" asks for one first (not in Figma).
  Future<void> _rejectWithReason(String bookingId) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason == null || !mounted) return;
    context.read<ProviderBookingsBloc>().add(
      ProviderBookingRejected(bookingId, reason: reason),
    );
  }

  void _showActionError(BuildContext context, ProviderBookingsState state) {
    final message = state.actionError?.error.message;
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    context.watch<GuestRatingsBloc>();
    context.watch<ListingsBloc>();
    // The sample provider's name when nobody is signed in (e.g. in tests).
    final greetingName =
        context.select((AuthBloc bloc) => bloc.state.user?.fullName) ??
        AppStrings.providerExampleName;
    final userId = context.select((AuthBloc bloc) => bloc.state.user?.id);
    final provider = context.watch<ProviderBookingsBloc>().state;
    final reservations = context.watch<ReservationsBloc>().state;
    final fromBackend = userId != null;
    final bookings = provider.forProvider(userId);
    // The host's own listings once counted ("–" until then); the sample
    // listings when nobody is signed in.
    final (activeListings, listingsInReview) = context
        .watch<ProviderListingsBloc>()
        .state
        .countsFor(userId);
    String count(int? backend, int sample) =>
        fromBackend ? (backend?.toString() ?? '–') : '$sample';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Confirmed and not over yet, soonest first (not in Figma: otherwise a
    // confirmed booking isn't shown anywhere).
    final confirmed = fromBackend
        ? (bookings
              .where(
                (b) =>
                    b.status == ReservationStatus.accepted &&
                    (!b.endDate.isBefore(today) ||
                        (b.followUp?.awaitsOutcome(now) ?? false)),
              )
              .toList()
            ..sort((a, b) => a.startDate.compareTo(b.startDate)))
        : const <Reservation>[];
    final pending = fromBackend
        ? bookings.where((b) => b.status == ReservationStatus.pending).toList()
        : reservations.pending;
    final completed = fromBackend
        ? bookings
              .where((b) => b.status == ReservationStatus.completed)
              .toList()
        : reservations.completed;

    final monthlyCount = fromBackend
        ? bookings
              .where(
                (b) =>
                    b.startDate.year == now.year &&
                    b.startDate.month == now.month &&
                    (b.status == ReservationStatus.pending ||
                        b.status == ReservationStatus.accepted ||
                        b.status == ReservationStatus.completed),
              )
              .length
        : reservations.monthlyCount;
    final loading =
        fromBackend &&
        bookings.isEmpty &&
        (provider.status == ProviderBookingsStatus.initial ||
            provider.status == ProviderBookingsStatus.loading);
    final failed =
        fromBackend && provider.status == ProviderBookingsStatus.failed;

    return BlocListener<ProviderBookingsBloc, ProviderBookingsState>(
      listenWhen: (before, now) =>
          now.actionError != null && now.actionError != before.actionError,
      listener: _showActionError,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            ScreenHeader(
              showActions: true,
              title: AppStrings.dashboardTitle,
              subtitle: '${AppStrings.dashboardGreetingPrefix}$greetingName',
              titleFontSize: AppDimensions.dsHeaderSubtitleTitleFontSize,
              bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
              contentGap: AppDimensions.dsRootHeaderGap,
              subtitleFontSize: AppDimensions.dsSubheadingFontSize,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: AppDimensions.dsBodyHorizontalPadding,
                    right: AppDimensions.dsBodyHorizontalPadding,
                    top: AppDimensions.dsRootBodyTopPadding,
                    bottom: AppDimensions.profileBodyBottomPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrimaryButton(
                        label: AppStrings.dashboardAddListingButton,
                        backgroundColor: AppColors.actionPrimary,
                        onPressed: () => context.push(AppRoutes.newOffer),
                      ),
                      const SizedBox(height: AppDimensions.dashboardBodyGap),
                      _sectionHeading(
                        AppStrings.dashboardListingsSummaryHeading,
                      ),
                      const SizedBox(height: AppDimensions.dashboardSectionGap),
                      Row(
                        children: [
                          _CounterCard(
                            value: count(activeListings, _listings.activeCount),
                            label: AppStrings.dashboardActiveListingsLabel,
                            valueColor: AppColors.agroInk500,
                          ),
                          const SizedBox(
                            width: AppDimensions.dashboardCounterCardGap,
                          ),
                          _CounterCard(
                            value: count(
                              listingsInReview,
                              _listings.pendingReviewCount,
                            ),
                            label:
                                AppStrings.dashboardPendingReviewListingsLabel,
                            valueColor: AppColors.dashboardPendingReviewAccent,
                          ),
                          const SizedBox(
                            width: AppDimensions.dashboardCounterCardGap,
                          ),
                          _CounterCard(
                            value: '$monthlyCount',
                            label: AppStrings.dashboardMonthlyReservationsLabel,
                            valueColor: AppColors.agroInk500,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.dashboardBodyGap),
                      _sectionHeading(
                        AppStrings.dashboardPendingReservationsHeading,
                      ),
                      const SizedBox(height: AppDimensions.dashboardSectionGap),
                      if (loading)
                        const SectionLoadingIndicator()
                      else if (failed)
                        LoadFailedMessage(
                          message: AppStrings.myReservationsLoadFailed,
                          onRetry: _loadBookings,
                        )
                      else if (pending.isEmpty)
                        Text(
                          AppStrings.dashboardNoPendingReservations,
                          style: const TextStyle(
                            fontSize: AppDimensions.dsInputFontSize,
                            color: AppColors.profileSecondaryText,
                          ),
                        ),
                      for (var i = 0; i < pending.length; i++) ...[
                        _ReservationCard(
                          reservation: pending[i],
                          actions: _PendingActions(
                            enabled: !provider.busy.contains(pending[i].id),
                            onAccept: () => fromBackend
                                ? context.read<ProviderBookingsBloc>().add(
                                    ProviderBookingConfirmed(pending[i].id),
                                  )
                                : context.read<ReservationsBloc>().add(
                                    ReservationAccepted(pending[i].id),
                                  ),
                            onReject: () => fromBackend
                                ? _rejectWithReason(pending[i].id)
                                : context.read<ReservationsBloc>().add(
                                    ReservationRejected(pending[i].id),
                                  ),
                          ),
                        ),
                        if (i != pending.length - 1)
                          const SizedBox(
                            height: AppDimensions.dashboardSectionGap,
                          ),
                      ],
                      if (confirmed.isNotEmpty) ...[
                        const SizedBox(height: AppDimensions.dashboardBodyGap),
                        _sectionHeading(
                          AppStrings.dashboardConfirmedReservationsHeading,
                        ),
                        const SizedBox(
                          height: AppDimensions.dashboardSectionGap,
                        ),
                        for (var i = 0; i < confirmed.length; i++) ...[
                          _ReservationCard(
                            reservation: confirmed[i],
                            actions: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // After the guest's time: how did it go?
                                if (confirmed[i].followUp?.awaitsOutcome(now) ??
                                    false) ...[
                                  _PendingActions(
                                    enabled: !provider.busy.contains(
                                      confirmed[i].id,
                                    ),
                                    acceptLabel:
                                        AppStrings.dashboardMarkCompletedButton,
                                    rejectLabel:
                                        AppStrings.dashboardMarkNoShowButton,
                                    onAccept: () => _recordOutcome(
                                      confirmed[i].id,
                                      completed: true,
                                    ),
                                    onReject: () => _recordOutcome(
                                      confirmed[i].id,
                                      completed: false,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppDimensions
                                        .dashboardReservationCardGap,
                                  ),
                                ],
                                _MessageGuestAction(reservation: confirmed[i]),
                              ],
                            ),
                          ),
                          if (i != confirmed.length - 1)
                            const SizedBox(
                              height: AppDimensions.dashboardSectionGap,
                            ),
                        ],
                      ],
                      const SizedBox(height: AppDimensions.dashboardBodyGap),
                      _sectionHeading(
                        AppStrings.dashboardCompletedReservationsHeading,
                      ),
                      const SizedBox(height: AppDimensions.dashboardSectionGap),
                      for (var i = 0; i < completed.length; i++) ...[
                        _ReservationCard(
                          reservation: completed[i],
                          // A sample reservation can always be rated (a
                          // second tap is refused in `_handleRateGuest`).
                          // A backend booking only while the backend
                          // allows it; once rated, a note says so (no
                          // "already rated" design in Figma).
                          actions: _rateAction(completed[i], now),
                        ),
                        if (i != completed.length - 1)
                          const SizedBox(
                            height: AppDimensions.dashboardSectionGap,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: AppDimensions.profileSectionHeadingFontSize,
        color: AppColors.agroForest950,
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(
          AppDimensions.dashboardCounterCardPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.profileStatCardBackground,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppDimensions.dashboardCounterValueFontSize,
                color: valueColor,
              ),
            ),
            const SizedBox(
              height: AppDimensions.dashboardCounterCardContentGap,
            ),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dashboardCounterLabelFontSize,
                color: AppColors.profileSecondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation, this.actions});

  final Reservation reservation;

  /// Buttons under the booking, if any.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        AppDimensions.dashboardReservationCardPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.profileStatCardBackground,
        border: Border.all(color: AppColors.profileStatCardBorder),
        borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  reservation.guestName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppDimensions.dashboardReservationTitleFontSize,
                    color: AppColors.agroForest950,
                  ),
                ),
              ),
              StatusBadge(
                label: reservation.status.label,
                backgroundColor: AppColors.white,
                textColor: reservation.status.pillTextColor,
                horizontalPadding: AppDimensions.dsStatusPillHorizontalPadding,
                verticalPadding: AppDimensions.dsStatusPillVerticalPadding,
                fontSize: AppDimensions.dsStatusPillFontSize,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.dashboardReservationCardGap),
          Text(
            '${formatDateRange(reservation.startDate, reservation.endDate)}'
            // An experience also has its start time.
            '${reservation.startTime == null ? '' : ', ${formatTime(reservation.startTime!)}'}'
            ' · '
            '${_guestCountLabel(reservation.guestCount)}',
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dashboardReservationMetaFontSize,
              color: AppColors.profileSecondaryText,
            ),
          ),
          const SizedBox(height: AppDimensions.dashboardReservationCardGap),
          Text(
            reservation.listingName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.dashboardReservationListingFontSize,
              color: AppColors.agroInk500,
            ),
          ),
          if (actions != null) ...[
            const SizedBox(height: AppDimensions.dashboardReservationCardGap),
            actions!,
          ],
        ],
      ),
    );
  }
}

class _PendingActions extends StatelessWidget {
  const _PendingActions({
    required this.onAccept,
    required this.onReject,
    this.enabled = true,
    this.acceptLabel,
    this.rejectLabel,
  });

  final VoidCallback onAccept;
  final VoidCallback onReject;

  /// "Прифати" / "Одбиј" unless given (e.g. "Заврши" / "Не се појави").
  final String? acceptLabel;
  final String? rejectLabel;

  /// Off (faded) while the backend handles a tap.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(opacity: enabled ? 1 : 0.5, child: _buttons()),
    );
  }

  Widget _buttons() {
    return Row(
      children: [
        Expanded(
          child: _DashboardActionButton(
            label: acceptLabel ?? AppStrings.acceptReservationButton,
            filled: true,
            onTap: onAccept,
          ),
        ),
        const SizedBox(width: AppDimensions.dashboardActionButtonGap),
        Expanded(
          child: _DashboardActionButton(
            label: rejectLabel ?? AppStrings.rejectReservationButton,
            filled: false,
            onTap: onReject,
          ),
        ),
      ],
    );
  }
}

class _RateGuestAction extends StatelessWidget {
  const _RateGuestAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: _DashboardActionButton(
        label: AppStrings.rateGuestButton,
        filled: true,
        onTap: onTap,
      ),
    );
  }
}

/// "Пиши му на гостинот" on a confirmed booking (not in Figma): opens the
/// booking's conversation with the guest. Faded while it's being started.
class _MessageGuestAction extends StatelessWidget {
  const _MessageGuestAction({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    return BookingChatLauncher(
      reservation: reservation,
      asProvider: true,
      builder: (context, onPressed) => IgnorePointer(
        ignoring: onPressed == null,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: _DashboardActionButton(
            label: AppStrings.bookingMessageGuestButton,
            filled: false,
            onTap: onPressed ?? () {},
          ),
        ),
      ),
    );
  }
}

class _DashboardActionButton extends StatelessWidget {
  const _DashboardActionButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.dashboardActionButtonVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: filled ? AppColors.agroForest950 : AppColors.white,
          border: filled
              ? null
              : Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(
            AppDimensions.dashboardActionButtonRadius,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: AppDimensions.dashboardActionButtonFontSize,
            color: filled ? AppColors.white : AppColors.agroForest950,
          ),
        ),
      ),
    );
  }
}

String _guestCountLabel(int count) {
  final suffix = count == 1
      ? AppStrings.reservationGuestSingular
      : AppStrings.reservationGuestsPlural;
  return '$count $suffix';
}

/// Asks why a request is rejected; "Одбиј" stays off until there's a
/// reason. Pops with the reason, or null when cancelled.
class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reason = _reason.text.trim();
    return AlertDialog(
      title: Text(AppStrings.rejectReservationDialogTitle),
      content: TextField(
        controller: _reason,
        autofocus: true,
        maxLines: 3,
        minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: AppStrings.rejectReservationReasonHint,
          border: const OutlineInputBorder(),
        ),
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
          onPressed: reason.isEmpty
              ? null
              : () => Navigator.pop(context, reason),
          child: Text(
            AppStrings.rejectReservationButton,
            style: TextStyle(
              color: reason.isEmpty
                  ? AppColors.profileSecondaryText
                  : AppColors.settingsDangerColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
