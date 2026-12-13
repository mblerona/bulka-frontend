import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/notification_preferences/notification_preferences_bloc.dart';

void main() {
  const path = NotificationPreferencesBloc.path;
  final saved = [
    {'type': 'Booking', 'emailEnabled': true, 'pushEnabled': true},
    {'type': 'Chat', 'emailEnabled': false, 'pushEnabled': true},
  ];
  Map<String, Object?> ok(Object? data) => {
    'success': true,
    'data': data,
    'errors': <Object>[],
  };

  late _Backend backend;
  NotificationPreferencesBloc blocWith(_Backend b) {
    backend = b;
    return NotificationPreferencesBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = b,
    );
  }

  blocTest<NotificationPreferencesBloc, NotificationPreferencesState>(
    'loads the settings; the switch is on while any type is emailed',
    build: () => blocWith(_Backend(get: (200, ok(saved)))),
    act: (bloc) => bloc.add(const NotificationPreferencesRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.status, NotificationPreferencesStatus.loaded);
      expect(bloc.state.preferences, hasLength(2));
      expect(bloc.state.emailEnabled, isTrue);
    },
  );

  blocTest<NotificationPreferencesBloc, NotificationPreferencesState>(
    'the switch turns email off for every type, keeping the other fields',
    build: () => blocWith(
      _Backend(
        get: (200, ok(saved)),
        put: (
          200,
          ok([
            for (final p in saved) {...p, 'emailEnabled': false},
          ]),
        ),
      ),
    ),
    act: (bloc) async {
      bloc.add(const NotificationPreferencesRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const EmailNotificationsToggled(false));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      final put = backend.requests.last;
      expect(put.method, 'PUT');
      expect(put.path, path);
      expect(put.data, {
        'preferences': [
          {'type': 'Booking', 'emailEnabled': false, 'pushEnabled': true},
          {'type': 'Chat', 'emailEnabled': false, 'pushEnabled': true},
        ],
      });
      expect(bloc.state.emailEnabled, isFalse);
      expect(bloc.state.saveFailed, isFalse);
    },
  );

  blocTest<NotificationPreferencesBloc, NotificationPreferencesState>(
    'if saving fails, the old settings come back and the screen is told',
    build: () => blocWith(_Backend(get: (200, ok(saved)), put: (500, {}))),
    act: (bloc) async {
      bloc.add(const NotificationPreferencesRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const EmailNotificationsToggled(false));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.emailEnabled, isTrue);
      expect(bloc.state.saveFailed, isTrue);
    },
  );

  blocTest<NotificationPreferencesBloc, NotificationPreferencesState>(
    'a failed load leaves the switch unknown (inactive)',
    build: () => blocWith(_Backend(get: (500, {}))),
    act: (bloc) => bloc.add(const NotificationPreferencesRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.status, NotificationPreferencesStatus.failed);
      expect(bloc.state.emailEnabled, isNull);
    },
  );
}

class _Backend implements HttpClientAdapter {
  _Backend({required this.get, this.put = (404, const {})});

  final (int, Object) get;
  final (int, Object) put;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = options.method == 'PUT' ? put : get;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
