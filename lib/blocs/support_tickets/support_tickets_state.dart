part of 'support_tickets_bloc.dart';

enum SupportTicketsStatus { initial, loading, loaded, failed, notFound }

enum TicketCreateStatus { idle, sending, created, failed }

/// The latest New Ticket submit.
final class TicketCreate {
  const TicketCreate({
    this.status = TicketCreateStatus.idle,
    this.ticketId,
    this.error,
    this.attachmentFailed = false,
  });

  final TicketCreateStatus status;

  /// The new ticket's id, once [TicketCreateStatus.created].
  final String? ticketId;

  /// Why it failed; its message is in the app's language.
  final ApiException? error;

  /// The attachment couldn't be uploaded, so no ticket was made.
  final bool attachmentFailed;
}

enum SupportTicketCreateStatus { idle, sending, sent, failed }

/// The latest [SupportTicketSubmitted]: [ticketId] once the backend saved
/// it, [error] if it refused.
final class SupportTicketCreate {
  const SupportTicketCreate({
    this.status = SupportTicketCreateStatus.idle,
    this.ticketId,
    this.error,
  });

  final SupportTicketCreateStatus status;
  final String? ticketId;
  final ApiException? error;
}

final class SupportTicketsState {
  SupportTicketsState({
    List<SupportTicket> tickets = const [],
    this.status = SupportTicketsStatus.initial,
    Map<String, SupportTicket> details = const {},
    Map<String, SupportTicketsStatus> detailsStatus = const {},
    this.create = const TicketCreate(),
    this.create = const SupportTicketCreate(),
  }) : tickets = List.unmodifiable(tickets),
       details = Map.unmodifiable(details),
       detailsStatus = Map.unmodifiable(detailsStatus);

  /// Newest first.
  final List<SupportTicket> tickets;
  final SupportTicketsStatus status;

  // ── Ticket Details, by id (`GET /api/me/tickets/{id}`) ──
  final Map<String, SupportTicket> details;
  final Map<String, SupportTicketsStatus> detailsStatus;

  final TicketCreate create;

  final SupportTicketCreate create;

  /// A ticket from the list by id.
  SupportTicket? byId(String id) {
    for (final ticket in tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  /// The loaded details, or else the ticket from the list (shown while the
  /// details load, and for a ticket created only on this device).
  SupportTicket? detailsFor(String id) => details[id] ?? byId(id);

  SupportTicketsStatus detailsStatusFor(String id) =>
      detailsStatus[id] ?? SupportTicketsStatus.initial;

  SupportTicketsState withTickets(
    List<SupportTicket> tickets, {
    SupportTicketsStatus? status,
  }) => SupportTicketsState(
    tickets: tickets,
    status: status ?? this.status,
    details: details,
    detailsStatus: detailsStatus,
    create: create,
  );

  SupportTicketsState withCreate(SupportTicketCreate create) =>
      SupportTicketsState(
        tickets: tickets,
        status: status,
        details: details,
        detailsStatus: detailsStatus,
        create: create,
      );

  SupportTicketsState withCreate(TicketCreate create) => SupportTicketsState(
    tickets: tickets,
    status: status,
    details: details,
    detailsStatus: detailsStatus,
    create: create,
  );

  /// Updates one ticket's details entry. A failed reload keeps the details
  /// already shown.
  SupportTicketsState withDetails(
    String id, {
    required SupportTicketsStatus status,
    SupportTicket? ticket,
  }) {
    return SupportTicketsState(
      tickets: tickets,
      status: this.status,
      details: ticket == null ? details : {...details, id: ticket},
      detailsStatus: {...detailsStatus, id: status},
      create: create,
    );
  }
}
