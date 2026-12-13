part of 'notification_preferences_bloc.dart';

enum NotificationPreferencesStatus { initial, loading, loaded, failed }

final class NotificationPreferencesState {
  const NotificationPreferencesState({
    this.preferences,
    this.status = NotificationPreferencesStatus.initial,
    this.saveFailed = false,
  });

  /// One entry per notification type, as the backend sent it (sent back
  /// whole when saving, so fields the app doesn't use are kept). Null
  /// until loaded.
  final List<Map<String, dynamic>>? preferences;
  final NotificationPreferencesStatus status;

  /// The last change couldn't be saved and was undone.
  final bool saveFailed;

  /// The switch is on while any type is emailed. Null until loaded.
  bool? get emailEnabled => preferences?.any((p) => p['emailEnabled'] == true);
}
