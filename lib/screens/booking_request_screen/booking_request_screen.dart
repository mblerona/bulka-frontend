import 'package:flutter/material.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/listing_availability/listing_availability_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bulka_frontend/core/constants/app_colors.dart';
import 'package:bulka_frontend/core/constants/app_dimensions.dart';
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/routing/app_router.dart';
import 'package:bulka_frontend/core/routing/app_routes.dart';
import 'package:bulka_frontend/core/utils/date_range_format.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/widgets/date_range_picker_theme.dart';
import 'package:bulka_frontend/widgets/primary_button.dart';
import 'package:bulka_frontend/widgets/screen_header.dart';
import 'package:bulka_frontend/widgets/xfile_image.dart';

/// The minimal date/guest-count input step the Tourist booking flow needs
/// between Listing Details and the Reservation Confirmation screen.
///
/// No current-design Figma frame defines this step — a similarly-named
/// "Calendar Picker" frame exists elsewhere in the file, but belongs to an
/// entirely different, stylistically superseded earlier design pass (a
/// different palette/typography/token set from every screen already built
/// in this app), not the current one. So this reuses the app's own
/// existing primitives instead of inventing new visual language: the same
/// date-range-picker mechanism already used by the Search Filters sheet,
/// and a capacity stepper matching the Create Offer wizard's own
/// guest-count row exactly.
///
/// Only reachable for listings with an accommodation item (gated in
/// `ListingDetailsScreen`) — the whole check-in/check-out + nightly-price
/// model doesn't apply to experiences. Submitting books that item on the
/// backend: quoted first, then `POST /api/bookings/itemized`.
/// Whether the date picker lets [day] be picked, given the item's [open]
/// nights and the check-in day picked so far ([start]). Check-in: an open
/// night. Check-out: a later day whose nights in between are all open (the
/// check-out day itself needn't be).
bool isBookableDay(Set<DateTime> open, DateTime day, DateTime? start) {
  final date = DateUtils.dateOnly(day);
  if (start != null && date.isAfter(start)) {
    return allNightsOpen(open, DateUtils.dateOnly(start), date);
  }
  return open.contains(date);
}

/// Every night from [start] up to (not including) [end] is open.
bool allNightsOpen(Set<DateTime> open, DateTime start, DateTime end) {
  for (
    var day = start;
    day.isBefore(end);
    day = DateUtils.addDaysToDate(day, 1)
  ) {
    if (!open.contains(day)) return false;
  }
  return true;
}

class BookingRequestScreen extends StatefulWidget {
  const BookingRequestScreen({
    super.key,
    required this.listing,
    required this.listingSlug,
    required this.listingItemId,
  });

  final ProviderListing listing;
  final String listingSlug;

  /// The accommodation item being booked (`PublicListing.bookableItem`).
  final String listingItemId;

  @override
  State<BookingRequestScreen> createState() => _BookingRequestScreenState();
}

class _BookingRequestScreenState extends State<BookingRequestScreen> {
  /// Set while this screen's booking is being sent, so the listener below
  /// only reacts to the booking this screen made.
  bool _submitted = false;

  DateTime? _startDate;
  DateTime? _endDate;
  int _guestCount = 1;
  String? _dateError;

  int get _maxGuests =>
      widget.listing.guestCapacity > 0 ? widget.listing.guestCapacity : 1;

  bool get _canSubmit =>
      _startDate != null && _endDate != null && _dateError == null;

  @override
  void initState() {
    super.initState();
    // Asked every time: nights fill up.
    context.read<ListingAvailabilityBloc>().add(
      ListingAvailabilityRequested(widget.listingSlug),
    );
  }

  /// The open nights of the item being booked, or null while they load
  /// (or if loading failed: then any dates can be picked, and the quote
  /// says if they aren't open).
  Set<DateTime>? _openNights(ListingAvailabilityState state) =>
      state.openNightsFor(widget.listingSlug, widget.listingItemId);

  Future<void> _pickDates(Set<DateTime>? open) async {
    final today = DateUtils.dateOnly(DateTime.now());
    // Shown again only if it still fits the open nights (the picker
    // refuses an initial range its rule doesn't allow).
    final shown = _startDate, shownEnd = _endDate;
    final initialRange =
        shown != null &&
            shownEnd != null &&
            shownEnd.isAfter(shown) &&
            (open == null ||
                (isBookableDay(open, shown, shown) &&
                    isBookableDay(open, shownEnd, shown)))
        ? DateTimeRange(start: shown, end: shownEnd)
        : null;
    // The day after the last open night can still be a check-out day.
    final lastOpen = open == null || open.isEmpty
        ? null
        : open.reduce((a, b) => a.isAfter(b) ? a : b);
    final lastDate = lastOpen == null
        ? today.add(const Duration(days: 730))
        : DateUtils.addDaysToDate(lastOpen, 1);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: initialRange != null && initialRange.end.isAfter(lastDate)
          ? initialRange.end
          : lastDate,
      initialDateRange: initialRange,
      selectableDayPredicate: open == null
          ? null
          : (day, start, _) => isBookableDay(open, day, start),
      builder: dateRangePickerTheme,
    );
    if (picked == null) return;
    final start = DateUtils.dateOnly(picked.start);
    final end = DateUtils.dateOnly(picked.end);
    setState(() {
      _startDate = start;
      _endDate = end;
      _dateError =
          !end.isAfter(start) ||
              (open != null && !allNightsOpen(open, start, end))
          ? AppStrings.bookingDatesUnavailableError
          : null;
    });
  }

  void _adjustGuests(int delta) {
    setState(() {
      _guestCount = (_guestCount + delta).clamp(1, _maxGuests);
    });
  }

  void _handleSubmit() {
    if (!_canSubmit || _submitted) return;
    // A booking belongs to the signed-in Tourist; without one, sign in first.
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      context.push(AppRoutes.login);
      return;
    }
    setState(() => _submitted = true);
    context.read<ReservationsBloc>().add(
      BookingCreateRequested(
        listingId: widget.listing.id,
        listingSlug: widget.listingSlug,
        listingItemId: widget.listingItemId,
        userId: user.id,
        arrivalDate: _startDate!,
        departureDate: _endDate!,
        guestCount: _guestCount,
      ),
    );
  }

  /// Created: clear this tab (Home or Search) so coming back to it doesn't
  /// show this form again, then show the confirmation under Reservations
  /// (or My Reservations, if the response had no booking id). Failed: say
  /// why and let the Tourist try again.
  void _handleBookingResult(BuildContext context, ReservationsState state) {
    switch (state.create.status) {
      case BookingCreateStatus.created:
        final id = state.create.bookingId;
        resetTabThenGo(
          AppRoutes.listingTabRoot(context),
          id == null
              ? AppRoutes.reservations
              : AppRoutes.reservationConfirmation(id),
        );
      case BookingCreateStatus.failed:
        setState(() => _submitted = false);
        final message = state.create.error?.message;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      case BookingCreateStatus.idle || BookingCreateStatus.creating:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReservationsBloc, ReservationsState>(
      listenWhen: (previous, current) =>
          _submitted && previous.create.status != current.create.status,
      listener: _handleBookingResult,
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final listing = widget.listing;
    return Scaffold(
      backgroundColor: AppColors.beigeBackground,
      body: Column(
        children: [
          ScreenHeader(
            title: AppStrings.reservationFlowTitle,
            titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsCompactHeaderGap,
            showActions: true,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppDimensions.dsRootBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.dsBodyHorizontalPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ListingSummaryRow(listing: listing),
                      const SizedBox(height: AppDimensions.wizardContentGap),
                      _DateField(
                        slug: widget.listingSlug,
                        openNights: _openNights,
                        value: _startDate != null && _endDate != null
                            ? formatDateRange(_startDate!, _endDate!)
                            : AppStrings.filtersDatePlaceholder,
                        onPick: _pickDates,
                      ),
                      if (_dateError != null) ...[
                        const SizedBox(
                          height: AppDimensions.filtersFieldHeadingGap,
                        ),
                        Text(
                          _dateError!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: AppDimensions.dsFieldLabelFontSize,
                            color: AppColors.settingsDangerColor,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppDimensions.wizardContentGap),
                      _GuestStepperRow(
                        value: _guestCount,
                        max: _maxGuests,
                        onDecrement: () => _adjustGuests(-1),
                        onIncrement: () => _adjustGuests(1),
                      ),
                      const SizedBox(
                        height: AppDimensions.wizardContentGap * 2,
                      ),
                      PrimaryButton(
                        label: AppStrings.detailsReserveButton,
                        backgroundColor: AppColors.agroGreen600,
                        onPressed: _canSubmit && !_submitted
                            ? _handleSubmit
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingSummaryRow extends StatelessWidget {
  const _ListingSummaryRow({required this.listing});

  final ProviderListing listing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.calendarListingContextTopPadding,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
            child: listing.photoPaths.isEmpty
                ? Container(
                    width: AppDimensions.calendarListingThumbSize,
                    height: AppDimensions.calendarListingThumbSize,
                    color: AppColors.agroGreen100,
                  )
                : XFileImage(
                    path: listing.photoPaths.first,
                    width: AppDimensions.calendarListingThumbSize,
                    height: AppDimensions.calendarListingThumbSize,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: AppDimensions.calendarListingContextGap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                listing.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.profileNameFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
              const SizedBox(height: AppDimensions.calendarListingNameColGap),
              Text(
                listing.location,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: AppDimensions.calendarListingLocationFontSize,
                  color: AppColors.profileSecondaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The dates field. Waits for the open nights before it can be tapped,
/// and says so when the item has none.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.slug,
    required this.openNights,
    required this.value,
    required this.onPick,
  });

  final String slug;
  final Set<DateTime>? Function(ListingAvailabilityState) openNights;
  final String value;
  final void Function(Set<DateTime>? open) onPick;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ListingAvailabilityBloc>().state;
    final status = state.statusFor(slug);
    final open = openNights(state);
    final waiting = open == null && status != ListingAvailabilityStatus.failed;
    final none = open != null && open.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SelectBox(
          label: AppStrings.filtersDateLabel,
          value: value,
          onTap: waiting || none ? null : () => onPick(open),
        ),
        if (none) ...[
          const SizedBox(height: AppDimensions.filtersFieldHeadingGap),
          Text(
            AppStrings.bookingNoOpenNights,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsFieldLabelFontSize,
              color: AppColors.settingsDangerColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _SelectBox extends StatelessWidget {
  const _SelectBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;

  /// Null while it can't be used.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroForest950,
          ),
        ),
        const SizedBox(height: AppDimensions.filtersFieldHeadingGap),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.dsInputHorizontalPadding,
              vertical: AppDimensions.dsInputVerticalPadding,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.agroBorder300),
              borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: AppDimensions.dsInputFontSize,
                      color: AppColors.agroForest950,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: AppDimensions.filtersChevronIconSize,
                  color: AppColors.agroForest950,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GuestStepperRow extends StatelessWidget {
  const _GuestStepperRow({
    required this.value,
    required this.max,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int value;
  final int max;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.wizardStepperRowVerticalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppStrings.wizardGuestsLabel,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.wizardStepperLabelFontSize,
              color: AppColors.agroForest950,
            ),
          ),
          Row(
            children: [
              _StepperButton(glyph: '–', onTap: value > 1 ? onDecrement : null),
              const SizedBox(width: AppDimensions.wizardStepperGap),
              Text(
                '$value',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimensions.wizardStepperValueFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
              const SizedBox(width: AppDimensions.wizardStepperGap),
              _StepperButton(
                glyph: '+',
                onTap: value < max ? onIncrement : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.glyph, required this.onTap});

  final String glyph;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: AppDimensions.wizardStepperButtonSize,
          height: AppDimensions.wizardStepperButtonSize,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.agroBorder300),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            glyph,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.wizardStepperButtonFontSize,
              color: AppColors.agroForest950,
            ),
          ),
        ),
      ),
    );
  }
}
