import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/account/account_bloc.dart';
import 'bloc_timing.dart';

void main() {
  late _Backend backend;
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('account_test'));
  tearDown(() => folder.deleteSync(recursive: true));

  AccountBloc blocWith(_Backend b) {
    backend = b;
    return AccountBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = b,
      saveDirectory: () async => folder,
    );
  }

  Map<String, Object?> failure(String code) => {
    'success': false,
    'data': null,
    'errors': [
      {'code': code, 'message': 'English text'},
    ],
  };

  group('personal data export', () {
    blocTest<AccountBloc, AccountState>(
      'saves the ZIP under the name the server sends',
      build: () => blocWith(
        _Backend(
          status: 200,
          bytes: [80, 75, 3, 4, 1, 2, 3],
          headers: {
            'content-type': ['application/zip'],
            'content-disposition': [
              'attachment; filename="agroeco-personal-data-2026-12-26.zip"',
            ],
          },
        ),
      ),
      act: (bloc) => bloc.add(const PersonalDataExportRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(backend.requests.single.method, 'GET');
        expect(backend.requests.single.path, AccountBloc.exportPath);
        final export = bloc.state.export;
        expect(export.status, AccountExportStatus.ready);
        final file = File(export.filePath!);
        expect(
          file.uri.pathSegments.last,
          'agroeco-personal-data-2026-12-26.zip',
        );
        expect(file.readAsBytesSync(), [80, 75, 3, 4, 1, 2, 3]);
      },
    );

    blocTest<AccountBloc, AccountState>(
      'a JSON error body (sent as bytes) is still translated',
      build: () => blocWith(
        _Backend(
          status: 401,
          bytes: utf8.encode(jsonEncode(failure('SOME_UNKNOWN_CODE'))),
          headers: {
            'content-type': [Headers.jsonContentType],
          },
        ),
      ),
      act: (bloc) => bloc.add(const PersonalDataExportRequested()),
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.export.status, AccountExportStatus.failed);
        expect(bloc.state.export.error, isNotEmpty);
        expect(folder.listSync(), isEmpty);
      },
    );

    test('file names from Content-Disposition are made safe', () {
      expect(
        AccountBloc.fileNameFrom("attachment; filename*=UTF-8''my%20data.zip"),
        'my data.zip',
      );
      expect(
        AccountBloc.fileNameFrom('attachment; filename="../../etc/passwd"'),
        'passwd',
      );
      expect(
        AccountBloc.fileNameFrom('attachment'),
        AccountBloc.fallbackFileName,
      );
      expect(AccountBloc.fileNameFrom(null), AccountBloc.fallbackFileName);
      expect(
        AccountBloc.fileNameFrom('attachment; filename=".hidden"'),
        AccountBloc.fallbackFileName,
      );
    });
  });

  group('account deletion', () {
    blocTest<AccountBloc, AccountState>(
      'sends the email and a null password when it is left empty',
      build: () => blocWith(
        _Backend.json(200, {'success': true, 'data': null, 'errors': []}),
      ),
      act: (bloc) => bloc.add(
        const AccountDeletionRequested(
          confirmation: ' guest@example.com ',
          currentPassword: '',
        ),
      ),
      wait: blocWait,
      verify: (bloc) {
        final request = backend.requests.single;
        expect(request.method, 'POST');
        expect(request.path, AccountBloc.deletePath);
        expect(request.data, {
          'currentPassword': null,
          'confirmation': 'guest@example.com',
        });
        expect(bloc.state.deletion.status, AccountDeletionStatus.deleted);
      },
    );

    blocTest<AccountBloc, AccountState>(
      'open bookings: fails with the translated reason',
      build: () => blocWith(
        _Backend.json(409, failure('ACCOUNT_DELETE_ACTIVE_BOOKINGS')),
      ),
      act: (bloc) => bloc.add(
        const AccountDeletionRequested(
          confirmation: 'guest@example.com',
          currentPassword: 'secret',
        ),
      ),
      wait: blocWait,
      verify: (bloc) {
        expect(
          (backend.requests.single.data as Map)['currentPassword'],
          'secret',
        );
        expect(bloc.state.deletion.status, AccountDeletionStatus.failed);
        expect(bloc.state.deletion.error, isNot(contains('English text')));
        expect(bloc.state.deletion.error, isNotEmpty);
      },
    );

    blocTest<AccountBloc, AccountState>(
      'opening the dialog again forgets the last error',
      build: () => blocWith(
        _Backend.json(400, failure('ACCOUNT_DELETE_PASSWORD_INVALID')),
      ),
      act: (bloc) async {
        bloc.add(
          const AccountDeletionRequested(
            confirmation: 'guest@example.com',
            currentPassword: 'wrong',
          ),
        );
        await Future<void>.delayed(blocStep);
        bloc.add(const AccountDeletionDialogOpened());
      },
      wait: blocWait,
      verify: (bloc) {
        expect(bloc.state.deletion.status, AccountDeletionStatus.idle);
        expect(bloc.state.deletion.error, isNull);
      },
    );
  });
}

class _Backend implements HttpClientAdapter {
  _Backend({required this.status, required this.bytes, required this.headers});

  _Backend.json(int status, Object body)
    : this(
        status: status,
        bytes: utf8.encode(jsonEncode(body)),
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  final int status;
  final List<int> bytes;
  final Map<String, List<String>> headers;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromBytes(
      Uint8List.fromList(bytes),
      status,
      headers: headers,
    );
  }

  @override
  void close({bool force = false}) {}
}
