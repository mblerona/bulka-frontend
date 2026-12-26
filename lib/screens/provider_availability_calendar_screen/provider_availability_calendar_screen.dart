import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/availability/availability_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/provider_calendar/provider_calendar_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/regions/regions_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';
import 'package:agroekoturizam/models/availability_status.dart';
import 'package:agroekoturizam/models/provider_calendar.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/widgets/listing_image.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/provider_listing_photo.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';

List<String> get _weekdayLabels => [
  AppStrings.weekdayMon,
  AppStrings.weekdayTue,
  AppStrings.weekdayWed,
  AppStrings.weekdayThu,
  AppStrings.weekdayFri,
  AppStrings.weekdaySat,
  AppStrings.weekdaySun,
];

/// The host's availability. Signed in, it's the backend's calendar
/// ([ProviderCalendarBloc]): pick a listing (and a room, when it has
/// several), then block or unblock nights. Signed out (tests, the screen
/// catalog) it shows the sample listing with [AvailabilityBloc].
class ProviderAvailabilityCalendarScreen extends StatefulWidget {
  const ProviderAvailabilityCalendarScreen({super.key});

  @override
  State<ProviderAvailabilityCalendarScreen> createState() =>
      _ProviderAvailabilityCalendarScreenState();
}

class _ProviderAvailabilityCalendarScreenState
    extends State<ProviderAvailabilityCalendarScreen> {
  late final bool _signedIn = context.read<AuthBloc>().state.user != null;

  /// Signed out: the provider's first (sample) listing.
  late final ProviderListing _sampleListing = context
      .read<ListingsBloc>()
      .state
      .listings
      .first;

  // Signed in it opens on this month; the sample data is in August 2026
  // (Figma's example).
  late DateTime _visibleMonth = _signedIn
      ? DateTime(DateTime.now().year, DateTime.now().month)
      : DateTime(2026, 8);

  final Set<DateTime> _selectedDates = {};

  @override
  void initState() {
    super.initState();
    if (_signedIn) {
      final language = context.read<LocaleBloc>().state.locale.languageCode;
      context.read<ProviderCalendarBloc>().add(
        ProviderCalendarRequested(languageCode: language),
      );
      // For the listings' photos and places.
      final userId = context.read<AuthBloc>().state.user!.id;
      final listings = context.read<ProviderListingsBloc>();
      if (listings.state.forProvider(userId).isEmpty) {
        listings.add(ProviderListingsRequested(userId));
      }
      final regions = context.read<RegionsBloc>();
      if (regions.state.needsLoadFor(language)) {
        regions.add(RegionsRequested(language));
      }
    } else {
      _requestSampleMonth();
    }
  }

  void _requestSampleMonth() => context.read<AvailabilityBloc>().add(
    AvailabilityMonthRequested(
      listingId: _sampleListing.id,
      month: _visibleMonth,
    ),
  );

  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Reads the blocs; `build` watches them so the calendar rebuilds.
  AvailabilityStatus _statusOf(DateTime date) {
    if (_signedIn) {
      return context.read<ProviderCalendarBloc>().state.statusFor(date) ??
          AvailabilityStatus.blocked;
    }
    return context.read<AvailabilityBloc>().state.statusFor(
      _sampleListing.id,
      date,
      listings: context.read<ListingsBloc>().state,
      reservations: context.read<ReservationsBloc>().state,
    );
  }

  /// Past nights can't be changed on the backend.
  bool _isSelectable(DateTime date, AvailabilityStatus status) =>
      status != AvailabilityStatus.occupied &&
      (!_signedIn || !date.isBefore(_today));

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDates.clear();
    });
    if (!_signedIn) _requestSampleMonth();
  }

  void _toggleSelection(DateTime date, AvailabilityStatus status) {
    if (!_isSelectable(date, status)) return;
    setState(() {
      if (!_selectedDates.remove(date)) {
        _selectedDates.add(date);
      }
    });
  }

  bool get _sending =>
      _signedIn &&
      context.read<ProviderCalendarBloc>().state.write.status ==
          ProviderCalendarWriteStatus.sending;

  bool get _canBlock =>
      !_sending &&
      _selectedDates.any((d) => _statusOf(d) == AvailabilityStatus.available);

  bool get _canUnblock =>
      !_sending &&
      _selectedDates.any((d) => _statusOf(d) == AvailabilityStatus.blocked);

  void _handleBlock() {
    // Booked dates can't be blocked.
    final available = {
      for (final d in _selectedDates)
        if (_statusOf(d) == AvailabilityStatus.available) d,
    };
    if (_signedIn) {
      context.read<ProviderCalendarBloc>().add(
        ProviderCalendarNightsChanged(dates: available, close: true),
      );
    } else {
      context.read<AvailabilityBloc>().add(
        DatesBlocked(listingId: _sampleListing.id, dates: available),
      );
    }
    setState(() => _selectedDates.clear());
  }

  void _handleUnblock() {
    final blocked = {
      for (final d in _selectedDates)
        if (_statusOf(d) == AvailabilityStatus.blocked) d,
    };
    if (_signedIn) {
      context.read<ProviderCalendarBloc>().add(
        ProviderCalendarNightsChanged(dates: blocked, close: false),
      );
    } else {
      context.read<AvailabilityBloc>().add(
        DatesUnblocked(listingId: _sampleListing.id, dates: blocked),
      );
    }
    setState(() => _selectedDates.clear());
  }

  void _onWriteChanged(BuildContext context, ProviderCalendarState state) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (state.write.status == ProviderCalendarWriteStatus.done) {
      messenger.showSnackBar(SnackBar(content: Text(AppStrings.calendarSaved)));
    } else if (state.write.status == ProviderCalendarWriteStatus.failed) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            state.write.error?.message ?? AppStrings.calendarSaveFailed,
          ),
        ),
      );
    }
  }

  /// The backend listing's photo and place, from My Offers' listings.
  ProviderListing? _offerFor(String listingId) {
    final userId = context.read<AuthBloc>().state.user?.id;
    return context
        .read<ProviderListingsBloc>()
        .state
        .forProvider(userId)
        .where((l) => l.id == listingId)
        .firstOrNull;
  }

  String _placeOf(ProviderListing? listing) {
    if (listing == null) return '';
    if (listing.location.isNotEmpty) return listing.location;
    return context.read<RegionsBloc>().state.byId(listing.regionId)?.name ?? '';
  }

  Future<void> _pickListing(List<CalendarListing> listings) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.dsRadiusLg),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final listing in listings)
              ListTile(
                title: Text(listing.title),
                onTap: () => Navigator.pop(sheetContext, listing.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDates.clear());
    context.read<ProviderCalendarBloc>().add(
      ProviderCalendarListingSelected(picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AvailabilityBloc>();
    context.watch<ListingsBloc>();
    context.watch<ReservationsBloc>();
    context.watch<ProviderListingsBloc>();
    context.watch<RegionsBloc>();
    final calendar = context.watch<ProviderCalendarBloc>().state;
    return BlocListener<ProviderCalendarBloc, ProviderCalendarState>(
      listenWhen: (before, now) =>
          before.write.status != now.write.status &&
          now.write.status != ProviderCalendarWriteStatus.sending,
      listener: _onWriteChanged,
      child: Scaffold(
        backgroundColor: AppColors.beigeBackground,
        body: Column(
          children: [
            ScreenHeader(
              showActions: true,
              title: AppStrings.calendarTitle,
              titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
              bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
              contentGap: AppDimensions.dsCompactHeaderGap,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: SingleChildScrollView(
                  child: _signedIn
                      ? _buildBackendBody(calendar)
                      : _buildCalendar(
                          context: _ListingContext(
                            title: _sampleListing.title,
                            location: _sampleListing.location,
                            photo: ProviderListingPhoto(
                              listing: _sampleListing,
                              width: AppDimensions.calendarListingThumbSize,
                              height: AppDimensions.calendarListingThumbSize,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackendBody(ProviderCalendarState calendar) {
    switch (calendar.status) {
      case ProviderCalendarStatus.initial:
      case ProviderCalendarStatus.loading:
        return const _Loading();
      case ProviderCalendarStatus.failed:
        return _Message(AppStrings.calendarLoadFailed);
      case ProviderCalendarStatus.loaded:
        break;
    }
    final listing = calendar.listing;
    if (listing == null) return _Message(AppStrings.calendarNoListings);
    final offer = _offerFor(listing.id);
    final header = _ListingContext(
      title: listing.title,
      location: _placeOf(offer),
      photo: offer != null
          ? ProviderListingPhoto(
              listing: offer,
              width: AppDimensions.calendarListingThumbSize,
              height: AppDimensions.calendarListingThumbSize,
            )
          : const ListingImagePlaceholder(
              width: AppDimensions.calendarListingThumbSize,
              height: AppDimensions.calendarListingThumbSize,
            ),
      onTap: calendar.listings.length > 1
          ? () => _pickListing(calendar.listings)
          : null,
    );
    final items = listing.items;
    final item = calendar.item;
    final itemPicker = items.length > 1
        ? _ItemPicker(
            items: items,
            selectedId: calendar.itemId,
            onSelected: (id) {
              setState(() => _selectedDates.clear());
              context.read<ProviderCalendarBloc>().add(
                ProviderCalendarItemSelected(id),
              );
            },
          )
        : null;
    if (item == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [header, _Message(AppStrings.calendarNoItems)],
      );
    }
    if (!item.isAccommodation) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          ?itemPicker,
          _Message(AppStrings.calendarExperienceNote),
        ],
      );
    }
    final note = listing.isSuspended ? AppStrings.calendarSuspendedNote : null;
    return _buildCalendar(
      context: header,
      itemPicker: itemPicker,
      loading: calendar.inventoryStatus == ProviderCalendarStatus.loading,
      failed: calendar.inventoryStatus == ProviderCalendarStatus.failed,
      readOnly: listing.isSuspended,
      note: note,
    );
  }

  Widget _buildCalendar({
    required Widget context,
    Widget? itemPicker,
    bool loading = false,
    bool failed = false,
    bool readOnly = false,
    String? note,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        context,
        ?itemPicker,
        const _Legend(),
        _MonthNav(
          month: _visibleMonth,
          onPrevious: () => _changeMonth(-1),
          onNext: () => _changeMonth(1),
        ),
        if (loading)
          const _Loading()
        else if (failed)
          _Message(AppStrings.calendarLoadFailed)
        else
          _CalendarGrid(
            month: _visibleMonth,
            statusOf: _statusOf,
            isSelectable: readOnly ? (_, _) => false : _isSelectable,
            selectedDates: _selectedDates,
            onToggle: _toggleSelection,
          ),
        if (note != null) _Message(note),
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.dsBodyHorizontalPadding,
            right: AppDimensions.dsBodyHorizontalPadding,
            top: AppDimensions.calendarActionsTopPadding,
            bottom: AppDimensions.calendarActionsBottomPadding,
          ),
          child: Column(
            children: [
              PrimaryButton(
                label: _sending
                    ? AppStrings.newTicketSending
                    : AppStrings.blockSelectedDatesButton,
                backgroundColor: AppColors.actionPrimary,
                onPressed: _canBlock ? _handleBlock : null,
              ),
              const SizedBox(height: AppDimensions.calendarActionsGap),
              SecondaryButton(
                label: AppStrings.unblockSelectedDatesButton,
                onPressed: _canUnblock ? _handleUnblock : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppDimensions.dsBodyHorizontalPadding),
    child: Center(
      child: CircularProgressIndicator(color: AppColors.agroGreen700),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.dsBodyHorizontalPadding,
      vertical: AppDimensions.calendarLegendBottomPadding,
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: AppDimensions.calendarLegendFontSize,
        color: AppColors.profileSecondaryText,
      ),
    ),
  );
}

/// The listing's photo, title and place. Tappable to switch listings when
/// the host has more than one.
class _ListingContext extends StatelessWidget {
  const _ListingContext({
    required this.title,
    required this.location,
    required this.photo,
    this.onTap,
  });

  final String title;
  final String location;
  final Widget photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppDimensions.dsBodyHorizontalPadding,
          right: AppDimensions.dsBodyHorizontalPadding,
          top: AppDimensions.calendarListingContextTopPadding,
          bottom: AppDimensions.calendarListingContextBottomPadding,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
              child: SizedBox(
                width: AppDimensions.calendarListingThumbSize,
                height: AppDimensions.calendarListingThumbSize,
                child: photo,
              ),
            ),
            const SizedBox(width: AppDimensions.calendarListingContextGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppDimensions.profileNameFontSize,
                      color: AppColors.agroForest950,
                    ),
                  ),
                  if (location.isNotEmpty) ...[
                    const SizedBox(
                      height: AppDimensions.calendarListingNameColGap,
                    ),
                    Text(
                      location,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: AppDimensions.calendarListingLocationFontSize,
                        color: AppColors.profileSecondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.agroInk500,
              ),
          ],
        ),
      ),
    );
  }
}

/// The listing's rooms/units, when it has more than one.
class _ItemPicker extends StatelessWidget {
  const _ItemPicker({
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CalendarItem> items;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsBodyHorizontalPadding,
      ),
      child: Wrap(
        spacing: AppDimensions.calendarLegendItemGap,
        runSpacing: AppDimensions.calendarLegendItemGap,
        children: [
          for (final (index, item) in items.indexed)
            ChoiceChip(
              label: Text(
                item.title.isNotEmpty
                    ? item.title
                    : '${AppStrings.calendarItemFallback} ${index + 1}',
              ),
              selected: item.id == selectedId,
              selectedColor: AppColors.agroGreen100,
              onSelected: (_) => onSelected(item.id),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.calendarLegendTopPadding,
        bottom: AppDimensions.calendarLegendBottomPadding,
      ),
      child: Row(
        children: [
          for (final status in AvailabilityStatus.values) ...[
            _LegendItem(status: status),
            if (status != AvailabilityStatus.values.last)
              const SizedBox(width: AppDimensions.calendarLegendRowGap),
          ],
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.status});

  final AvailabilityStatus status;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimensions.calendarLegendSwatchSize,
          height: AppDimensions.calendarLegendSwatchSize,
          decoration: BoxDecoration(
            color: status.cellBackground,
            borderRadius: BorderRadius.circular(
              AppDimensions.calendarLegendSwatchRadius,
            ),
            border: status.cellBorderColor != null
                ? Border.all(color: status.cellBorderColor!)
                : null,
          ),
        ),
        const SizedBox(width: AppDimensions.calendarLegendItemGap),
        Text(
          status.legendLabel,
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: AppDimensions.calendarLegendFontSize,
            color: AppColors.profileSecondaryText,
          ),
        ),
      ],
    );
  }
}

class _MonthNav extends StatelessWidget {
  const _MonthNav({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final name = monthName(month.month);
    final title =
        '${name[0].toUpperCase()}${name.substring(1)} '
        '${month.year}';
    return Container(
      width: double.infinity,
      height: AppDimensions.calendarMonthNavHeight,
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.calendarMonthNavTopPadding,
        bottom: AppDimensions.calendarMonthNavBottomPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavArrow(glyph: '‹', onTap: onPrevious),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.calendarMonthTitleFontSize,
              color: AppColors.agroForest950,
            ),
          ),
          _NavArrow(glyph: '›', onTap: onNext),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.glyph, required this.onTap});

  final String glyph;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: AppDimensions.calendarNavArrowSize,
        height: AppDimensions.calendarNavArrowSize,
        child: Center(
          child: Text(
            glyph,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.calendarNavArrowFontSize,
              color: AppColors.agroForest950,
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.statusOf,
    required this.isSelectable,
    required this.selectedDates,
    required this.onToggle,
  });

  final DateTime month;
  final AvailabilityStatus Function(DateTime date) statusOf;
  final bool Function(DateTime date, AvailabilityStatus status) isSelectable;
  final Set<DateTime> selectedDates;
  final void Function(DateTime date, AvailabilityStatus status) onToggle;

  List<List<int?>> _buildWeeks() {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks =
        (DateTime(month.year, month.month, 1).weekday - DateTime.monday) % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final weeksCount = (totalCells / 7).ceil();
    final cells = List<int?>.filled(weeksCount * 7, null);
    for (var day = 1; day <= daysInMonth; day++) {
      cells[leadingBlanks + day - 1] = day;
    }
    return [
      for (var w = 0; w < weeksCount; w++) cells.sublist(w * 7, w * 7 + 7),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _buildWeeks();
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        bottom: AppDimensions.calendarGridBottomPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final label in _weekdayLabels)
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.calendarWeekdayCellHeight,
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: AppDimensions.calendarWeekdayFontSize,
                          color: AppColors.profileSecondaryText,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (final week in weeks) ...[
            const SizedBox(height: AppDimensions.calendarGridRowGap),
            Row(
              children: [
                for (var i = 0; i < week.length; i++) ...[
                  Expanded(
                    child: week[i] == null
                        ? const SizedBox(
                            height: AppDimensions.calendarCellHeight,
                          )
                        : _DayCell(
                            date: DateTime(month.year, month.month, week[i]!),
                            day: week[i]!,
                            statusOf: statusOf,
                            isSelectable: isSelectable,
                            selectedDates: selectedDates,
                            onToggle: onToggle,
                          ),
                  ),
                  if (i != week.length - 1)
                    const SizedBox(width: AppDimensions.calendarCellGap),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.day,
    required this.statusOf,
    required this.isSelectable,
    required this.selectedDates,
    required this.onToggle,
  });

  final DateTime date;
  final int day;
  final AvailabilityStatus Function(DateTime date) statusOf;
  final bool Function(DateTime date, AvailabilityStatus status) isSelectable;
  final Set<DateTime> selectedDates;
  final void Function(DateTime date, AvailabilityStatus status) onToggle;

  @override
  Widget build(BuildContext context) {
    final status = statusOf(date);
    final isSelected = selectedDates.contains(date);
    final selectable = isSelectable(date, status);

    final Border? border;
    if (isSelected) {
      border = Border.all(
        color: AppColors.agroForest950,
        width: AppDimensions.calendarSelectedBorderWidth,
      );
    } else if (status.cellBorderColor != null) {
      border = Border.all(color: status.cellBorderColor!);
    } else {
      border = null;
    }

    // Past (or read-only) nights are dimmed; booked ones keep their color.
    final dimmed = !selectable && status != AvailabilityStatus.occupied;
    return GestureDetector(
      onTap: selectable ? () => onToggle(date, status) : null,
      child: Opacity(
        opacity: dimmed ? AppDimensions.calendarPastCellOpacity : 1,
        child: Container(
          height: AppDimensions.calendarCellHeight,
          decoration: BoxDecoration(
            color: status.cellBackground,
            borderRadius: BorderRadius.circular(
              AppDimensions.calendarCellRadius,
            ),
            border: border,
          ),
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.calendarCellFontSize,
              color: status.cellTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
