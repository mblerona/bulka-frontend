import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/chat/chat_bloc.dart';
import 'bloc_timing.dart';

/// `GET /api/chat/conversations/c1`, answering each `page` (1 without
/// one) with [pages]; a missing page fails.
class _Backend implements HttpClientAdapter {
  _Backend(this.pages);

  final Map<int, List<String>> pages;
  final List<RequestOptions> requests = [];

  static Map<String, Object?> message(String id) => {
    'id': id,
    'senderUserId': 'u2',
    'senderRole': 'Provider',
    'body': 'Порака $id',
    // m01 is the oldest.
    'createdAtUtc': '2026-12-01T10:${id.substring(1).padLeft(2, '0')}:00Z',
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final page = (options.queryParameters['page'] as int?) ?? 1;
    final ids = pages[page];
    final body = ids == null
        ? {'success': false, 'errors': <Object>[]}
        : {
            'success': true,
            'data': {
              'id': 'c1',
              'status': 'Open',
              'buyerDisplayName': 'Mila',
              'providerDisplayName': 'Kuka',
              'messages': {
                'items': [for (final id in ids) message(id)],
                'page': page,
                'pageSize': 2,
                'totalPages': 3,
              },
            },
          };
    return ResponseBody.fromString(
      jsonEncode(body),
      ids == null ? 500 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Backend backend;
  ChatBloc blocWith(Map<int, List<String>> pages) {
    backend = _Backend(pages);
    return ChatBloc(
      dio: Dio(BaseOptions(baseUrl: 'https://test'))
        ..httpClientAdapter = backend,
    );
  }

  List<String> shown(ChatBloc bloc) => [
    for (final m in bloc.state.details['c1']!.messages) m.id,
  ];

  Future<void> step() => Future<void>.delayed(blocStep);

  blocTest<ChatBloc, ChatState>(
    'older pages are added above, until there are none',
    build: () => blocWith({
      // Newest first, as the backend sends them. "m5" is on page 2 too
      // (pages shift when a new message arrives): shown once.
      1: ['m6', 'm5'],
      2: ['m5', 'm4', 'm3'],
      3: ['m2', 'm1'],
    }),
    act: (bloc) async {
      bloc.add(const ChatConversationDetailsRequested('c1'));
      await step();
      expect(bloc.state.details['c1']!.hasOlderMessages, isTrue);
      bloc.add(const ChatOlderMessagesRequested('c1'));
      await step();
      bloc.add(const ChatOlderMessagesRequested('c1'));
      await step();
      // None left: nothing is asked.
      bloc.add(const ChatOlderMessagesRequested('c1'));
    },
    wait: blocWait,
    verify: (bloc) {
      expect(shown(bloc), ['m1', 'm2', 'm3', 'm4', 'm5', 'm6']);
      expect(bloc.state.details['c1']!.hasOlderMessages, isFalse);
      expect(
        [for (final r in backend.requests) r.queryParameters['page']],
        [null, 2, 3],
      );
      expect(backend.requests.last.queryParameters['pageSize'], 20);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'reopening the thread keeps the older messages loaded before',
    build: () => blocWith({
      1: ['m6', 'm5'],
      2: ['m4', 'm3'],
    }),
    act: (bloc) async {
      bloc.add(const ChatConversationDetailsRequested('c1'));
      await step();
      bloc.add(const ChatOlderMessagesRequested('c1'));
      await step();
      bloc.add(const ChatConversationDetailsRequested('c1'));
    },
    wait: blocWait,
    verify: (bloc) {
      expect(shown(bloc), ['m3', 'm4', 'm5', 'm6']);
      expect(bloc.state.details['c1']!.messagesPage, 2);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'a failed page keeps what is shown and can be asked again',
    build: () => blocWith({
      1: ['m6', 'm5'],
    }),
    act: (bloc) async {
      bloc.add(const ChatConversationDetailsRequested('c1'));
      await step();
      bloc.add(const ChatOlderMessagesRequested('c1'));
    },
    wait: blocWait,
    verify: (bloc) {
      expect(bloc.state.olderStatusFor('c1'), ChatStatus.failed);
      expect(shown(bloc), ['m5', 'm6']);
      expect(bloc.state.details['c1']!.hasOlderMessages, isTrue);
    },
  );
}
