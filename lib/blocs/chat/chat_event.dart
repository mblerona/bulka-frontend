part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

/// Loads the signed-in user's conversations: when the tabs open (for the
/// Messages badge) and each time the chat list opens.
final class ChatConversationsRequested extends ChatEvent {
  const ChatConversationsRequested({this.keepShown = false});

  /// Keep the conversations already shown while the new list loads (so the
  /// Messages badge doesn't drop to 0). Only for a reload by the same user;
  /// when the tabs open (possibly after another account signed in) the old
  /// list is dropped.
  final bool keepShown;
}

/// Loads (or reloads) one conversation's messages, each time its thread
/// opens.
final class ChatConversationDetailsRequested extends ChatEvent {
  const ChatConversationDetailsRequested(this.conversationId);

  final String conversationId;
}

/// The user scrolled to the top of a thread: the next page of older
/// messages (`GET /api/chat/conversations/{id}?page=`).
final class ChatOlderMessagesRequested extends ChatEvent {
  const ChatOlderMessagesRequested(this.conversationId);

  final String conversationId;
}

/// The user opened a conversation: its unread count is cleared straight
/// away, and once its messages are loaded the backend is told
/// (`POST /api/chat/conversations/{id}/read`) up to the newest one.
final class ConversationRead extends ChatEvent {
  const ConversationRead(this.conversationId);

  final String conversationId;
}

/// `POST /api/chat/conversations/{id}/messages`; shown as sending straight
/// away.
final class ChatMessageSent extends ChatEvent {
  const ChatMessageSent({required this.conversationId, required this.text});

  final String conversationId;
  final String text;
}

/// The Buyer wants to message a provider (Listing Details' chat button):
/// `POST /api/chat/conversations`. The result is in [ChatState.start].
final class ChatConversationStartRequested extends ChatEvent {
  const ChatConversationStartRequested(this.providerProfileId);

  final String providerProfileId;
}

/// Opens the conversation about a confirmed booking, starting it if there
/// is none yet: `POST /api/bookings/{id}/chat` for the Tourist, or
/// `POST /api/provider/bookings/{id}/chat` for the host ([asProvider]).
/// The backend only allows it for confirmed bookings. The result is in
/// [ChatState.start].
final class ChatBookingConversationStartRequested extends ChatEvent {
  const ChatBookingConversationStartRequested(
    this.bookingId, {
    required this.asProvider,
  });

  final String bookingId;
  final bool asProvider;
}

/// Sends a failed message again, with the same `clientMessageKey`.
final class ChatMessageRetried extends ChatEvent {
  const ChatMessageRetried({
    required this.conversationId,
    required this.clientMessageKey,
  });

  final String conversationId;
  final String clientMessageKey;
}
