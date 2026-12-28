import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:bulka_frontend/core/constants/app_strings.dart';
import 'package:bulka_frontend/core/network/api_client.dart';
import 'package:bulka_frontend/core/network/api_exception.dart';
import 'package:bulka_frontend/core/network/api_response.dart';
import 'package:bulka_frontend/models/support_attachment.dart';
import 'package:bulka_frontend/models/support_ticket.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/models/support_attachment.dart';
import 'package:agroekoturizam/models/support_ticket.dart';

part 'support_tickets_event.dart';
part 'support_tickets_state.dart';

/// The signed-in user's support tickets, from `GET /api/me/tickets`, and
/// one ticket's details from `GET /api/me/tickets/{id}`. New tickets are
/// sent with `POST /api/me/tickets` ([SupportTicketSubmitted]); without a
/// signed-in user they are kept on this device ([SupportTicketCreated]).
class SupportTicketsBloc
    extends Bloc<SupportTicketsEvent, SupportTicketsState> {
  SupportTicketsBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(SupportTicketsState()) {
    on<SupportTicketsRequested>(_onRequested);
    on<SupportTicketDetailsRequested>(_onDetailsRequested);
    on<SupportTicketSubmitted>(_onSubmitted);
    on<SupportTicketCreated>((event, emit) {
      final now = DateTime.now();
      final ticketNumber = _nextTicketNumber++;
      final ticket = SupportTicket(
        id: '$ticketNumber',
        number: '#$ticketNumber',
        category: event.category,
        title: event.title,
        description: event.description,
        createdAt: now,
        updatedAt: now,
        status: TicketStatus.open,
        attachments: [?event.attachment],
      );
      _localIds.add(ticket.id);
      emit(state.withTickets([ticket, ...state.tickets]));
    });
  }

  final Dio _dio;

  int _nextTicketNumber = 67;

  /// Tickets created on this device, which the backend doesn't know.
  final Set<String> _localIds = {};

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
    _localIds.clear();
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
    if (_localIds.contains(id)) {
      emit(state.withDetails(id, status: SupportTicketsStatus.loaded));
      return;
    }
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
