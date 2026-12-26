import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/provider_profile/provider_profile_bloc.dart';
import 'package:agroekoturizam/models/provider_profile.dart';
import 'bloc_timing.dart';

/// Answers by "METHOD path" and records every request.
class _Backend implements HttpClientAdapter {
  _Backend(this.responses);

  final Map<String, (int, Object)> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) =
        responses['${options.method} ${options.path}'] ??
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

Map<String, Object?> _profile(String status) => {
  'status': status,
  'businessName': 'Куќа Марко',
  'slug': 'kuka-marko',
  'translations': [
    {'languageCode': 'mk', 'shortDescription': 'Кратко', 'description': 'Д'},
  ],
  'legalType': 'Individual',
  'responsiblePerson': 'Марко Стојанов',
  'contactEmail': 'marko@example.com',
  'contactPhone': '+38970111222',
  'companyAddress': 'Маврово',
  'additionalContacts': ['Viber: +38970111222'],
};

Map<String, Object?> _ok(Object? data) => {'success': true, 'data': data};

void main() {
  late _Backend backend;
  ProviderProfileBloc blocWith(Map<String, (int, Object)> responses) {
    backend = _Backend(responses);
    return ProviderProfileBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  Map<String, Object?> body(String request) =>
      backend.requests.lastWhere((r) => '${r.method} ${r.path}' == request).data
          as Map<String, Object?>;

  blocTest<ProviderProfileBloc, ProviderProfileState>(
    'loads the profile and the Avatar picture as the logo',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider-profile/me': (200, _ok(_profile('Draft'))),
      'GET /api/provider-profile/me/media': (
        200,
        _ok([
          {'id': 'm1', 'type': 'Gallery', 'publicUrl': '/media/g.jpg'},
          {'id': 'm2', 'type': 'Avatar', 'publicUrl': '/media/logo.jpg'},
        ]),
      ),
    }),
    act: (bloc) => bloc.add(const ProviderProfileRequested()),
    verify: (bloc) {
      final profile = bloc.state.profile!;
      expect(bloc.state.loadStatus, ProviderProfileLoadStatus.loaded);
      expect(profile.status, ProviderProfileStatus.draft);
      expect(profile.businessName, 'Куќа Марко');
      expect(profile.companyAddress, 'Маврово');
      expect(profile.isCompany, isFalse);
      expect(bloc.state.logo!.id, 'm2');
      expect(bloc.state.logo!.imageUrl, endsWith('/media/logo.jpg'));
    },
  );

  blocTest<ProviderProfileBloc, ProviderProfileState>(
    'a draft is saved with PUT, keeping the slug and descriptions',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider-profile/me': (200, _ok(_profile('Draft'))),
      'PUT /api/provider-profile/me': (
        200,
        _ok({..._profile('Draft'), 'contactPhone': '+38970999888'}),
      ),
    }),
    act: (bloc) async {
      bloc.add(const ProviderProfileRequested());
      await Future<void>.delayed(blocStep);
      bloc.add(
        ProviderProfileSaved(
          bloc.state.profile!.copyWith(contactPhone: '+38970999888'),
        ),
      );
    },
    verify: (bloc) {
      final sent = body('PUT /api/provider-profile/me');
      expect(sent['slug'], 'kuka-marko');
      expect(sent['legalType'], 'Individual');
      expect(sent['companyName'], isNull);
      expect(sent['companyTaxNumber'], isNull);
      expect(sent['companyAddress'], 'Маврово');
      expect(sent['contactPhone'], '+38970999888');
      expect(
        (sent['translations'] as List).single,
        containsPair('languageCode', 'mk'),
      );
      expect(bloc.state.save.status, ProviderProfileActionStatus.done);
      expect(bloc.state.save.changeRequested, isFalse);
      expect(bloc.state.profile!.contactPhone, '+38970999888');
    },
  );

  blocTest<ProviderProfileBloc, ProviderProfileState>(
    'an approved profile sends a change request instead',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider-profile/me': (200, _ok(_profile('Approved'))),
      'POST /api/provider-profile/me/change-request': (
        200,
        _ok({'status': 'Pending'}),
      ),
    }),
    act: (bloc) async {
      bloc.add(const ProviderProfileRequested());
      await Future<void>.delayed(blocStep);
      bloc.add(
        ProviderProfileSaved(
          bloc.state.profile!.copyWith(
            isCompany: true,
            companyName: 'Марко ДООЕЛ',
          ),
        ),
      );
    },
    verify: (bloc) {
      expect(backend.requests.where((r) => r.method == 'PUT'), isEmpty);
      final sent = body('POST /api/provider-profile/me/change-request');
      expect(sent.containsKey('slug'), isFalse);
      expect(sent['legalType'], 'Company');
      expect(sent['companyName'], 'Марко ДООЕЛ');
      expect(sent['companyTaxNumber'], '');
      expect(bloc.state.save.status, ProviderProfileActionStatus.done);
      expect(bloc.state.save.changeRequested, isTrue);
      // Unchanged until an admin approves.
      expect(bloc.state.profile!.isCompany, isFalse);
    },
  );

  blocTest<ProviderProfileBloc, ProviderProfileState>(
    'a refused save reports the translated error',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider-profile/me': (200, _ok(_profile('Draft'))),
      'PUT /api/provider-profile/me': (
        409,
        {
          'success': false,
          'errors': [
            {'code': 'PROVIDER_PROFILE_NOT_EDITABLE'},
          ],
        },
      ),
    }),
    act: (bloc) async {
      bloc.add(const ProviderProfileRequested());
      await Future<void>.delayed(blocStep);
      bloc.add(ProviderProfileSaved(bloc.state.profile!));
    },
    verify: (bloc) {
      expect(bloc.state.save.status, ProviderProfileActionStatus.failed);
      expect(
        bloc.state.save.error!.hasErrorCode('PROVIDER_PROFILE_NOT_EDITABLE'),
        isTrue,
      );
    },
  );

  blocTest<ProviderProfileBloc, ProviderProfileState>(
    'sending for review posts the note and takes the new status',
    wait: blocWait,
    build: () => blocWith({
      'GET /api/provider-profile/me': (200, _ok(_profile('Rejected'))),
      'POST /api/provider-profile/me/submit': (200, _ok(_profile('Submitted'))),
    }),
    act: (bloc) async {
      bloc.add(const ProviderProfileRequested());
      await Future<void>.delayed(blocStep);
      bloc.add(const ProviderProfileSubmitted(note: ' Додадов телефон '));
    },
    verify: (bloc) {
      expect(body('POST /api/provider-profile/me/submit'), {
        'responseNote': 'Додадов телефон',
        'attachmentMediaAssetIds': <Object?>[],
      });
      expect(bloc.state.submit.status, ProviderProfileActionStatus.done);
      expect(bloc.state.profile!.status, ProviderProfileStatus.submitted);
    },
  );

  test('the phone check matches the website', () {
    expect(ProviderProfile.isValidPhone('+38970111222'), isTrue);
    expect(ProviderProfile.isValidPhone('+389 70 111 222'), isTrue);
    expect(ProviderProfile.isValidPhone('070111222'), isFalse);
    expect(ProviderProfile.isValidPhone('+0123456789'), isFalse);
    expect(ProviderProfile.isValidPhone('+3897'), isFalse);
  });
}
