import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';

part 'notification_preferences_event.dart';
part 'notification_preferences_state.dart';

/// Which notifications are also sent by email, per notification type
/// (`Booking`, `Chat`, `Payment`, ...): `GET /api/me/notification-preferences`
/// returns a list of `{ type, emailEnabled, ... }`, and
/// `PUT /api/me/notification-preferences` with `{ preferences: [...] }`
/// saves it and returns the saved list. Shape taken from the website (the
/// response hasn't been seen from the app yet). In-app notifications can't
/// be turned off.
///
/// Settings has a single switch (Figma), so it turns every type on or off.
class NotificationPreferencesBloc
    extends Bloc<NotificationPreferencesEvent, NotificationPreferencesState> {
  NotificationPreferencesBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const NotificationPreferencesState()) {
    on<NotificationPreferencesRequested>(_onRequested);
    on<EmailNotificationsToggled>(_onToggled);
  }

  static const path = '/api/me/notification-preferences';

  final Dio _dio;

  // A newer load or save makes an older response stale.
  int _latest = 0;

  Future<void> _onRequested(
    NotificationPreferencesRequested event,
    Emitter<NotificationPreferencesState> emit,
  ) async {
    final request = ++_latest;
    emit(
      NotificationPreferencesState(
        preferences: state.preferences,
        status: state.preferences == null
            ? NotificationPreferencesStatus.loading
            : state.status,
      ),
    );
    try {
      final preferences = _parse(await _send(() => _dio.get(path)));
      if (request != _latest) return;
      emit(
        NotificationPreferencesState(
          preferences: preferences,
          status: NotificationPreferencesStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latest) return;
      emit(
        NotificationPreferencesState(
          preferences: state.preferences,
          status: state.preferences == null
              ? NotificationPreferencesStatus.failed
              : state.status,
        ),
      );
    }
  }

  /// Shows the change straight away, then saves it. If saving fails the
  /// old settings come back, with [NotificationPreferencesState.saveFailed]
  /// set so the screen can say so.
  Future<void> _onToggled(
    EmailNotificationsToggled event,
    Emitter<NotificationPreferencesState> emit,
  ) async {
    final before = state.preferences;
    if (before == null) return;
    final request = ++_latest;
    final changed = [
      for (final p in before) {...p, 'emailEnabled': event.enabled},
    ];
    emit(
      NotificationPreferencesState(
        preferences: changed,
        status: NotificationPreferencesStatus.loaded,
      ),
    );
    try {
      final data = await _send(
        () => _dio.put(path, data: {'preferences': changed}),
      );
      if (request != _latest) return;
      // The saved list, if the response has it.
      final saved = data is List ? _parse(data) : changed;
      emit(
        NotificationPreferencesState(
          preferences: saved,
          status: NotificationPreferencesStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latest) return;
      emit(
        NotificationPreferencesState(
          preferences: before,
          status: NotificationPreferencesStatus.loaded,
          saveFailed: true,
        ),
      );
    }
  }

  static List<Map<String, dynamic>> _parse(Object? data) {
    if (data is! List) throw const ApiException(kind: ApiErrorKind.unknown);
    return [
      for (final item in data)
        if (item is Map<String, dynamic> && item['type'] is String) item,
    ];
  }

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }
}
