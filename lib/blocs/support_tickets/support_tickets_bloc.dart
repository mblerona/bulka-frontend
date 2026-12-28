import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/models/support_attachment.dart';
import 'package:agroekoturizam/models/support_ticket.dart';

import '../../core/constants/app_strings.dart';

part 'support_tickets_event.dart';
part 'support_tickets_state.dart';

/// The signed-in user's support tickets, from `GET /api/me/tickets`, and
/// one ticket's details from `GET /api/me/tickets/{id}`. New tickets are
/// sent with `POST /api/me/tickets`, after uploading the attachment (if
/// any) to `POST /api/media`, as the website does.
class SupportTicketsBloc
    extends Bloc<SupportTicketsEvent, SupportTicketsState> {
  SupportTicketsBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(SupportTicketsState()) {
    on<SupportTicketsRequested>(_onRequested);
    on<SupportTicketDetailsRequested>(_onDetailsRequested);
    on<SupportTicketCreated>(_onCreated);
  }

  final Dio _dio;

  /// `purpose` of a ticket attachment in `POST /api/media`.
  static const attachmentPurpose = 'HelpdeskAttachment';

  // Increases with every list request, so an older response that arrives
  // late (list or details) doesn't replace a newer one.
  int _latestRequest = 0;

  Future<void> _onRequested(
    SupportTicketsRequested event,
    Emitter<SupportTicketsState> emit,
  ) async {
    final request = ++_latestRequest;
    // The old list (and details) are dropped, as they may belong to a
    // previous account.
    emit(SupportTicketsState(status: SupportTicketsStatus.loading));
    try {
      final data = await _getData('/api/me/tickets');
      if (data is! List) throw const ApiException(kind: ApiErrorKind.unknown);
      final tickets = [
        for (final item in data)
          if (item is Map<String, dynamic>) SupportTicket.fromJson(item),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (request != _latestRequest) return;
      emit(
        SupportTicketsState(
          tickets: tickets,
          status: SupportTicketsStatus.loaded,
        ),
      );
    } on ApiException {
      if (request != _latestRequest) return;
      emit(SupportTicketsState(status: SupportTicketsStatus.failed));
    }
  }

  Future<void> _onDetailsRequested(
    SupportTicketDetailsRequested event,
    Emitter<SupportTicketsState> emit,
  ) async {
    final id = event.id;
    final request = _latestRequest;
    emit(state.withDetails(id, status: SupportTicketsStatus.loading));
    try {
      final data = await _getData('/api/me/tickets/${Uri.encodeComponent(id)}');
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      if (request != _latestRequest) return;
      emit(
        state.withDetails(
          id,
          status: SupportTicketsStatus.loaded,
          ticket: SupportTicket.fromJson(data),
        ),
      );
    } on ApiException catch (e) {
      if (request != _latestRequest) return;
      emit(
        state.withDetails(
          id,
          status: e.statusCode == 404
              ? SupportTicketsStatus.notFound
              : SupportTicketsStatus.failed,
        ),
      );
    }
  }

  Future<void> _onCreated(
    SupportTicketCreated event,
    Emitter<SupportTicketsState> emit,
  ) async {
    if (state.create.status == TicketCreateStatus.sending) return;
    emit(
      state.withCreate(const TicketCreate(status: TicketCreateStatus.sending)),
    );

    final attachmentIds = <String>[];
    final attachment = event.attachment;
    if (attachment != null) {
      try {
        attachmentIds.add(await _upload(attachment));
      } on ApiException catch (e) {
        emit(
          state.withCreate(
            TicketCreate(
              status: TicketCreateStatus.failed,
              error: e,
              attachmentFailed: true,
            ),
          ),
        );
        return;
      }
    }

    try {
      final data = await _send(
        () => _dio.post<Object?>(
          '/api/me/tickets',
          data: {
            'type': event.category,
            'priority': 'Normal',
            'subject': event.title.trim(),
            'description': event.description.trim(),
            'linkedBookingId': null,
            'linkedListingId': null,
            'linkedPaymentTransactionId': null,
            'linkedReviewId': null,
            'linkedConversationId': null,
            'attachmentMediaAssetIds': attachmentIds,
            'turnstileToken': null,
          },
        ),
      );
      final ticket = data is Map<String, dynamic>
          ? SupportTicket.fromJson(data)
          : null;
      final created = TicketCreate(
        status: TicketCreateStatus.created,
        ticketId: ticket?.id,
      );
      if (ticket == null || ticket.id.isEmpty) {
        // Not the ticket we expected: load the list again to show it.
        emit(state.withCreate(created));
        add(const SupportTicketsRequested());
        return;
      }
      emit(
        state
            .withTickets([
              ticket,
              ...state.tickets.where((t) => t.id != ticket.id),
            ])
            .withDetails(
              ticket.id,
              status: SupportTicketsStatus.loaded,
              ticket: ticket,
            )
            .withCreate(created),
      );
    } on ApiException catch (e) {
      emit(
        state.withCreate(
          TicketCreate(status: TicketCreateStatus.failed, error: e),
        ),
      );
    }
  }

  /// Uploads [attachment] (multipart `file` + `purpose`) and returns the
  /// media asset id.
  Future<String> _upload(SupportAttachment attachment) async {
    final MultipartFile file;
    try {
      file = await MultipartFile.fromFile(
        attachment.localPath,
        filename: attachment.fileName,
      );
    } on Object {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final data = await _send(
      () => _dio.post<Object?>(
        '/api/media',
        data: FormData.fromMap({'file': file, 'purpose': attachmentPurpose}),
      ),
    );
    final id = data is Map<String, dynamic> ? data['id']?.toString() : null;
    if (id == null || id.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return id;
  }

  /// Runs [request] and returns the envelope's `data`.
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

  /// As the website sends it: normal priority, no linked booking or
  /// listing, and the attachment uploaded first (`POST /api/media`, purpose
  /// `HelpdeskAttachment`). Once saved, the list is loaded again so the
  /// new ticket shows with the backend's number; if that fails, the
  /// ticket from the response is added instead.
  Future<void> _onSubmitted(
    SupportTicketSubmitted event,
    Emitter<SupportTicketsState> emit,
  ) async {
    if (state.create.status == SupportTicketCreateStatus.sending) return;
    emit(
      state.withCreate(
        const SupportTicketCreate(status: SupportTicketCreateStatus.sending),
      ),
    );
    try {
      final attachment = event.attachment;
      final attachmentIds = [
        if (attachment != null) await _uploadAttachment(attachment),
      ];
      final data = await _send(
        () => _dio.post<Object?>(
          '/api/me/tickets',
          data: {
            'type': event.type,
            'priority': 'Normal',
            'subject': event.subject.trim(),
            'description': event.description.trim(),
            'linkedBookingId': null,
            'linkedListingId': null,
            'linkedPaymentTransactionId': null,
            'linkedReviewId': null,
            'linkedConversationId': null,
            'attachmentMediaAssetIds': attachmentIds,
            'turnstileToken': null,
          },
        ),
      );
      final created = data is Map<String, dynamic> && data['id'] is String
          ? SupportTicket.fromJson(data)
          : null;
      final request = ++_latestRequest;
      List<SupportTicket>? tickets;
      try {
        tickets = await _fetchTickets();
      } on ApiException {
        tickets = null;
      }
      if (request != _latestRequest) return;
      final list =
          tickets ??
          [?created, ...state.tickets.where((t) => t.id != created?.id)];
      emit(
        state
            .withTickets(list, status: SupportTicketsStatus.loaded)
            .withCreate(
              SupportTicketCreate(
                status: SupportTicketCreateStatus.sent,
                ticketId: created?.id,
              ),
            ),
      );
    } on ApiException catch (e) {
      emit(
        state.withCreate(
          SupportTicketCreate(
            status: SupportTicketCreateStatus.failed,
            error: e,
          ),
        ),
      );
    }
  }

  /// Uploads a picked file and returns its media asset id.
  Future<String> _uploadAttachment(SupportAttachment attachment) async {
    final List<int> bytes;
    try {
      bytes = await XFile(attachment.localPath).readAsBytes();
    } catch (_) {
      throw ApiException(
        kind: ApiErrorKind.badRequest,
        customMessage: () => AppStrings.newTicketAttachmentFailed,
      );
    }
    final data = await _send(
      () => _dio.post<Object?>(
        '/api/media',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: attachment.fileName),
          'purpose': 'HelpdeskAttachment',
        }),
      ),
    );
    final id = data is Map<String, dynamic> ? data['id'] : null;
    if (id is! String) {
      throw ApiException(
        kind: ApiErrorKind.unknown,
        customMessage: () => AppStrings.newTicketAttachmentFailed,
      );
    }
    return id;
  }

  /// `GET /api/me/tickets`, newest first.
  Future<List<SupportTicket>> _fetchTickets() async {
    final data = await _getData('/api/me/tickets');
    if (data is! List) throw const ApiException(kind: ApiErrorKind.unknown);
    return [
      for (final item in data)
        if (item is Map<String, dynamic>) SupportTicket.fromJson(item),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// The envelope's `data` of [request]; throws [ApiException] on failure.
  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) return null;
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }

  /// The envelope's `data` for a GET to [path].
  Future<Object?> _getData(String path) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(path);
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
