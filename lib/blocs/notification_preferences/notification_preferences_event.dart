part of 'notification_preferences_bloc.dart';

sealed class NotificationPreferencesEvent {
  const NotificationPreferencesEvent();
}

/// Loads the settings, each time Settings opens.
final class NotificationPreferencesRequested
    extends NotificationPreferencesEvent {
  const NotificationPreferencesRequested();
}

/// Settings' "Известувања" switch: email for every notification type on
/// or off.
final class EmailNotificationsToggled extends NotificationPreferencesEvent {
  const EmailNotificationsToggled(this.enabled);

  final bool enabled;
}
