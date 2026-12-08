import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:bulka_frontend/core/constants/app_colors.dart';
import 'package:bulka_frontend/core/constants/app_dimensions.dart';
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/utils/booked_listing.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/models/reservation.dart';
import 'package:bulka_frontend/screens/route_not_found_screen/route_not_found_screen.dart';
import 'package:bulka_frontend/widgets/load_failed_message.dart';
import 'package:bulka_frontend/widgets/screen_header.dart';

/// Builds [builder] with the reservation [reservationId] and its listing.
/// A booking that isn't loaded yet (e.g. opened from a notification) is
/// loaded with `GET /api/bookings/{id}`: a spinner meanwhile, Not Found if
/// there's no such booking (or nobody is signed in), and an error with
/// "Try again" if loading fails.
class ReservationLoader extends StatefulWidget {
  const ReservationLoader({
    super.key,
    required this.reservationId,
    required this.builder,
  });

  final String reservationId;
  final Widget Function(Reservation reservation, ProviderListing listing)
  builder;

  @override
  State<ReservationLoader> createState() => _ReservationLoaderState();
}

class _ReservationLoaderState extends State<ReservationLoader> {
  String? get _userId => context.read<AuthBloc>().state.user?.id;

  @override
  void initState() {
    super.initState();
    final reservations = context.read<ReservationsBloc>().state;
    if (reservations.byId(widget.reservationId) == null) _load();
  }

  void _load() {
    final userId = _userId;
    if (userId == null) return;
    context.read<ReservationsBloc>().add(
      BookingDetailsRequested(widget.reservationId, userId: userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReservationsBloc>().state;
    final reservation = state.byId(widget.reservationId);
    final listing = reservation == null
        ? null
        : listingForReservation(context, reservation);
    if (reservation != null && listing != null) {
      return widget.builder(reservation, listing);
    }

    final status = state.detailsStatusFor(widget.reservationId);
    if (reservation != null ||
        _userId == null ||
        status == BookingsLoadStatus.notFound) {
      return const RouteNotFoundScreen();
    }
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
            child: Padding(
              padding: const EdgeInsets.all(
                AppDimensions.dsBodyHorizontalPadding,
              ),
              child: status == BookingsLoadStatus.failed
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: LoadFailedMessage(
                        message: AppStrings.reservationLoadFailed,
                        onRetry: _load,
                      ),
                    )
                  : const SectionLoadingIndicator(),
            ),
          ),
        ],
      ),
    );
  }
}
