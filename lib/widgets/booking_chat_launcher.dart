import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bulka_frontend/blocs/chat/chat_bloc.dart';
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/routing/app_routes.dart';
import 'package:bulka_frontend/models/reservation.dart';

/// Opens the conversation about a confirmed backend [reservation]: the
/// booking's own conversation (`chatConversationId`) if it has one,
/// otherwise one started from the booking
/// ([ChatBookingConversationStartRequested]) — for the Tourist with
/// "Пиши му на домаќинот", for the host ([asProvider]) with "Пиши му на
/// гостинот" (neither is in Figma). A refusal is shown in a snack bar.
///
/// [builder] draws the button; `onPressed` is null while the conversation
/// is being started.
class BookingChatLauncher extends StatelessWidget {
  const BookingChatLauncher({
    super.key,
    required this.reservation,
    required this.asProvider,
    required this.builder,
  });

  final Reservation reservation;
  final bool asProvider;
  final Widget Function(BuildContext context, VoidCallback? onPressed) builder;

  void _open(BuildContext context) {
    final existing = reservation.chatConversationId;
    if (existing != null) {
      context.push(AppRoutes.chat(existing));
      return;
    }
    context.read<ChatBloc>().add(
      ChatBookingConversationStartRequested(
        reservation.id,
        asProvider: asProvider,
      ),
    );
  }

  bool _isThisBooking(ChatState state) =>
      state.start.bookingId == reservation.id;

  @override
  Widget build(BuildContext context) {
    final starting = context.select(
      (ChatBloc bloc) =>
          _isThisBooking(bloc.state) &&
          bloc.state.start.status == ChatStartStatus.starting,
    );
    return BlocListener<ChatBloc, ChatState>(
      listenWhen: (previous, current) =>
          previous.start.status != current.start.status &&
          _isThisBooking(current),
      listener: (context, state) {
        // The same booking can also be open in another (hidden) tab.
        if (!TickerMode.valuesOf(context).enabled) return;
        switch (state.start.status) {
          case ChatStartStatus.started:
            context.push(AppRoutes.chat(state.start.conversationId!));
          case ChatStartStatus.failed:
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.start.error?.message ??
                        AppStrings.detailsMessageHostFailed,
                  ),
                ),
              );
          case ChatStartStatus.idle || ChatStartStatus.starting:
            break;
        }
      },
      child: builder(context, starting ? null : () => _open(context)),
    );
  }
}
