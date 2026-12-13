import 'package:flutter/material.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/notifications/notifications_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:bulka_frontend/models/user_role.dart';
import 'package:bulka_frontend/core/constants/app_colors.dart';
import 'package:bulka_frontend/core/constants/app_dimensions.dart';
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/utils/relative_time.dart';
import 'package:bulka_frontend/models/notification_item.dart';
import 'package:bulka_frontend/widgets/load_failed_message.dart';
import 'package:bulka_frontend/widgets/screen_header.dart';

/// Where tapping [notification] goes, or null for nowhere. Read from the
/// backend's web `linkUrl` (e.g. `/bookings/{id}`, `/tickets/{id}`) and,
/// without one, its `type` (e.g. "Booking").
String? notificationTarget(NotificationItem notification, UserRole? role) {
  // Original casing kept for ids; matched lower-case.
  final segments =
      Uri.tryParse(notification.linkUrl ?? '')?.pathSegments ??
      const <String>[];
  final lower = segments.map((s) => s.toLowerCase()).toList();
  final type = notification.type.toLowerCase();
  bool about(String word) =>
      lower.any((s) => s.contains(word)) || type.contains(word);

  if (about('ticket') || about('support')) {
    final i = lower.indexWhere((s) => s.contains('ticket'));
    return i >= 0 && i + 1 < segments.length
        ? AppRoutes.ticket(segments[i + 1])
        : AppRoutes.tickets;
  }
  if (about('booking') || about('reservation')) {
    if (role == UserRole.owner) return AppRoutes.dashboard;
    // A Tourist's booking link (`/bookings/{id}`) opens that booking's
    // details; without an id, My Reservations.
    final i = lower.indexWhere((s) => s == 'bookings' || s == 'reservations');
    return i >= 0 && i + 1 < segments.length
        ? AppRoutes.reservationDetails(segments[i + 1])
        : AppRoutes.reservations;
  }
  return null;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    // The list first: reloading it clears the count from before.
    context.read<NotificationsBloc>()
      ..add(const NotificationsRequested())
      ..add(const UnreadNotificationsCountRequested());
  }

  /// Marks [notification] read and, as in Figma, opens what it's about:
  /// a booking → Reservations (Dashboard for a Provider), a support reply
  /// → that ticket (or the tickets list). Anything else only gets marked
  /// read.
  void _openNotification(NotificationItem notification) {
    context.read<NotificationsBloc>().add(NotificationRead(notification.id));
    final role = context.read<AuthBloc>().state.user?.role;
    final target = notificationTarget(notification, role);
    if (target == null) return;
    if (target.startsWith(AppRoutes.tickets)) {
      context.push(target);
    } else {
      context.go(target);
    }
  }

  /// Shown instead of the list when there are no notifications to list.
  Widget _noNotificationsMessage(NotificationsStatus status) {
    switch (status) {
      case NotificationsStatus.initial:
      case NotificationsStatus.loading:
        return const SectionLoadingIndicator();
      case NotificationsStatus.failed:
        return LoadFailedMessage(
          message: AppStrings.notificationsLoadFailed,
          onRetry: _loadNotifications,
        );
      case NotificationsStatus.loaded:
        return Text(
          AppStrings.notificationsEmpty,
          style: const TextStyle(
            fontSize: AppDimensions.dsInputFontSize,
            color: AppColors.profileSecondaryText,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsState = context.watch<NotificationsBloc>().state;
    final notifications = notificationsState.notifications;
    final unreadCount = notificationsState.unreadCount;
    final showMarkAll = notifications.any((n) => !n.isRead);
    const listPadding = EdgeInsets.only(
      left: AppDimensions.dsBodyHorizontalPadding,
      right: AppDimensions.dsBodyHorizontalPadding,
      top: AppDimensions.notificationsBodyTopPadding,
      bottom: AppDimensions.profileBodyBottomPadding,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ScreenHeader(
            title: AppStrings.notificationsTitle,
            titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsHeaderSubtitleGap,
            subtitleFontSize: AppDimensions.dsSubheadingFontSize,
            // Always derived from the notification data — never hardcoded.
            subtitle: '$unreadCount ${AppStrings.notificationsUnreadSuffix}',
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: notifications.isEmpty
                  ? Padding(
                      padding: listPadding,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _noNotificationsMessage(
                          notificationsState.status,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: listPadding,
                      itemCount: notifications.length + (showMarkAll ? 1 : 0),
                      separatorBuilder: (context, index) => const SizedBox(
                        height: AppDimensions.notificationsListGap,
                      ),
                      itemBuilder: (context, index) {
                        if (showMarkAll) {
                          if (index == 0) return const _MarkAllReadLink();
                          index--;
                        }
                        final notification = notifications[index];
                        // Swipe left to remove (not in Figma). Put back by
                        // the bloc if the backend refuses.
                        return Dismissible(
                          key: ValueKey(notification.id),
                          direction: DismissDirection.endToStart,
                          background: const _DismissBackground(),
                          onDismissed: (_) => context
                              .read<NotificationsBloc>()
                              .add(NotificationDismissed(notification.id)),
                          child: _NotificationCard(
                            notification: notification,
                            onTap: () => _openNotification(notification),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Mark all as read", above the list while any are unread. Not in the
/// Figma design; styled like the app's other text links ("Try again").
class _MarkAllReadLink extends StatelessWidget {
  const _MarkAllReadLink();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () =>
            context.read<NotificationsBloc>().add(const AllNotificationsRead()),
        child: Text(
          AppStrings.notificationsMarkAllRead,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsInputFontSize,
            color: AppColors.agroGreen600,
          ),
        ),
      ),
    );
  }
}

/// Behind a notification being swiped away.
class _DismissBackground extends StatelessWidget {
  const _DismissBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.notificationsCardPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.settingsDangerColor,
        borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
      ),
      child: Icon(
        Icons.delete_outline,
        color: AppColors.white,
        semanticLabel: AppStrings.notificationsDismissLabel,
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final NotificationItem notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimensions.notificationsCardPadding),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.agroCream100
              : AppColors.agroGreen100,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    notification.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppDimensions.notificationsCardTitleFontSize,
                      color: AppColors.agroForest950,
                    ),
                  ),
                ),
                Text(
                  relativeTimeLabel(notification.timestamp),
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: AppDimensions.notificationsCardTimestampFontSize,
                    color: AppColors.profileSecondaryText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.notificationsCardContentGap),
            Text(
              notification.message,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.notificationsCardMessageFontSize,
                color: AppColors.profileSecondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
