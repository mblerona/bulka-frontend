import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:bulka_frontend/core/network/token_storage.dart';
import 'package:bulka_frontend/models/support_attachment.dart';
import 'bloc_timing.dart';

Map<String, Object?> ok(Object? data) => {
  'success': true,
  'data': data,
  'errors': <Object>[],
};

Map<String, Object?> refused(String code, String message) => {
  'success': false,
  'data': null,
  'errors': [
    {'code': code, 'message': message},
  ],
};

void main() {
  group('saving the Tourist\'s profile', () {
    late _Backend backend;

    const before = {
      'id': 'u1',
      'email': 'ana@example.com',
      'roles': ['Buyer'],
      'firstName': 'Ана',
      'lastName': 'Петровска',
      'displayName': 'Ана П.',
      'phone': '071 222 333',
      'preferredCurrencyCode': 'MKD',
      'city': {'settlementId': 's-ohrid', 'name': 'Охрид'},
    };

    /// Signed in with the login response's smaller user (no currency or
    /// city), as after a real login.
    Future<AuthBloc> signedIn(Map<String, (int, Object)> answers) async {
      backend = _Backend({
        'POST /api/auth/login': (
          200,
          ok({
            'accessToken': 'a',
            'refreshToken': 'r',
            'user': {
              'id': 'u1',
              'email': 'ana@example.com',
              'roles': ['Buyer'],
              'firstName': 'Ана',
              'lastName': 'Петровска',
            },
          }),
        ),
        ...answers,
      });
      final bloc = AuthBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = backend,
        tokenStorage: _Tokens(),
      );
      bloc.add(
        const AuthLoginRequested(email: 'ana@example.com', password: 'x'),
      );
      await Future<void>.delayed(blocStep);
      return bloc;
    }

    const update = AuthProfileUpdateRequested(
      firstName: ' Ана ',
      lastName: 'Стојанова',
      phone: '070 111 222 ',
    );

    test(
      'sends the name and phone, and the rest of the account unchanged',
      () async {
        final bloc = await signedIn({
          'GET /api/users/me': (200, ok(before)),
          'PUT /api/users/me': (
            200,
            ok({...before, 'lastName': 'Стојанова', 'phone': '070 111 222'}),
          ),
        });
        bloc.add(update);
        await Future<void>.delayed(blocWait);
        final put = backend.requests.singleWhere((r) => r.method == 'PUT');
        expect(put.data, {
          'firstName': 'Ана',
          'lastName': 'Стојанова',
          'displayName': 'Ана П.',
          'phone': '070 111 222',
          'preferredCurrencyCode': 'MKD',
          'settlementId': 's-ohrid',
        });
        expect(bloc.state.operation, AuthOperation.updateProfile);
        expect(bloc.state.status, AuthOperationStatus.succeeded);
        expect(bloc.state.user!.fullName, 'Ана Стојанова');
        expect(bloc.state.user!.phone, '070 111 222');
        await bloc.close();
      },
    );

    test(
      'a refusal keeps the user and reports the backend\'s reason',
      () async {
        final bloc = await signedIn({
          'GET /api/users/me': (200, ok(before)),
          'PUT /api/users/me': (
            400,
            refused('VALIDATION_ERROR', 'Phone is invalid.'),
          ),
        });
        bloc.add(update);
        await Future<void>.delayed(blocWait);
        expect(bloc.state.status, AuthOperationStatus.failed);
        expect(bloc.state.error, isNotNull);
        expect(bloc.state.user!.lastName, 'Петровска');
        await bloc.close();
      },
    );
  });

  group('sending a support ticket', () {
    late _Backend backend;
    SupportTicketsBloc blocWith(Map<String, (int, Object)> answers) {
      backend = _Backend(answers);
      return SupportTicketsBloc(
        dio: Dio(BaseOptions(baseUrl: 'https://test'))
          ..httpClientAdapter = backend,
      );
    }

    final saved = {
      'id': 't9',
      'ticketNumber': 'T-0009',
      'type': 'Booking',
      'subject': 'Не можам да откажам',
      'description': 'Копчето не работи.',
      'status': 'Open',
      'createdAtUtc': '2026-12-15T10:00:00Z',
    };

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'posts it as the website does and shows the reloaded list',
      build: () => blocWith({
        'POST /api/me/tickets': (200, ok(saved)),
        'GET /api/me/tickets': (200, ok([saved])),
      }),
      act: (bloc) => bloc.add(
        const SupportTicketSubmitted(
          type: 'Booking',
          subject: ' Не можам да откажам ',
          description: 'Копчето не работи. ',
        ),
      ),
      wait: blocWait,
      verify: (bloc) {
        final post = backend.requests.singleWhere((r) => r.method == 'POST');
        expect(post.data, {
          'type': 'Booking',
          'priority': 'Normal',
          'subject': 'Не можам да откажам',
          'description': 'Копчето не работи.',
          'linkedBookingId': null,
          'linkedListingId': null,
          'linkedPaymentTransactionId': null,
          'linkedReviewId': null,
          'linkedConversationId': null,
          'attachmentMediaAssetIds': <String>[],
          'turnstileToken': null,
        });
        expect(bloc.state.create.status, SupportTicketCreateStatus.sent);
        expect(bloc.state.create.ticketId, 't9');
        expect(bloc.state.tickets.single.number, 'T-0009');
      },
    );

    test('uploads the attachment first and sends its id', () async {
      final dir = await Directory.systemTemp.createTemp('ticket_test');
      final file = File('${dir.path}/screenshot.png')
        ..writeAsBytesSync([1, 2, 3]);
      final bloc = blocWith({
        'POST /api/media': (200, ok({'id': 'm1'})),
        'POST /api/me/tickets': (200, ok(saved)),
        'GET /api/me/tickets': (200, ok([saved])),
      });
      bloc.add(
        SupportTicketSubmitted(
          type: 'Technical',
          subject: 'Грешка',
          description: 'Види слика.',
          attachment: SupportAttachment(
            fileName: 'screenshot.png',
            localPath: file.path,
            type: SupportAttachmentType.image,
          ),
        ),
      );
      await Future<void>.delayed(blocWait);
      final upload = backend.requests.firstWhere((r) => r.path == '/api/media');
      final form = upload.data as FormData;
      expect(
        {for (final f in form.fields) f.key: f.value},
        {'purpose': 'HelpdeskAttachment'},
      );
      expect(form.files.single.value.filename, 'screenshot.png');
      final post = backend.requests.lastWhere(
        (r) => r.method == 'POST' && r.path == '/api/me/tickets',
      );
      expect((post.data as Map)['attachmentMediaAssetIds'], ['m1']);
      expect(bloc.state.create.status, SupportTicketCreateStatus.sent);
      await bloc.close();
      await dir.delete(recursive: true);
    });

    blocTest<SupportTicketsBloc, SupportTicketsState>(
      'a refusal is reported and nothing is added',
      build: () => blocWith({
        'POST /api/me/tickets': (
          400,
          refused('VALIDATION_ERROR', 'Subject is required.'),
        ),
      }),
      act: (bloc) => bloc.add(
        const SupportTicketSubmitted(
          type: 'Other',
          subject: 'x',
          description: 'y',
        ),
      ),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.create.status, SupportTicketCreateStatus.failed);
        expect(bloc.state.create.error, isNotNull);
        expect(bloc.state.tickets, isEmpty);
      },
    );
  });
}

class _Tokens implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

/// Answers "METHOD path"; anything else gets a 404.
class _Backend implements HttpClientAdapter {
  _Backend(this.answers);

  final Map<String, (int, Object)> answers;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) =
        answers['${options.method} ${options.path}'] ??
        (404, const {'success': false});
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
