part of 'support_tickets_bloc.dart';

sealed class SupportTicketsEvent {
  const SupportTicketsEvent();
}

/// Loads the signed-in user's tickets, each time My Tickets opens.
final class SupportTicketsRequested extends SupportTicketsEvent {
  const SupportTicketsRequested();
}

/// Loads (or reloads) one ticket's details, each time Ticket Details opens.
final class SupportTicketDetailsRequested extends SupportTicketsEvent {
  const SupportTicketDetailsRequested(this.id);

  final String id;
}

/// From the New Support Ticket screen: sends the ticket to the backend.
/// [category] is a backend type from [SupportTicket.types]. The result is
/// in [SupportTicketsState.create].
/// From the New Support Ticket screen for a signed-in user: sends the
/// ticket to the backend (`POST /api/me/tickets`), uploading [attachment]
/// first. [type] is the backend's ticket type (`Booking`, `Listing`,
/// `Payment`, `Technical`, `Review` or `Other`).
final class SupportTicketSubmitted extends SupportTicketsEvent {
  const SupportTicketSubmitted({
    required this.type,
    required this.subject,
    required this.description,
    this.attachment,
  });

  final String type;
  final String subject;
  final String description;
  final SupportAttachment? attachment;
}

/// From the New Support Ticket screen without a signed-in user (tests,
/// the screen catalog): the ticket is kept on this device and starts
/// "open".
final class SupportTicketCreated extends SupportTicketsEvent {
  const SupportTicketCreated({
    required this.category,
    required this.title,
    required this.description,
    this.attachment,
  });

  final String category;
  final String title;
  final String description;
  final SupportAttachment? attachment;
}
