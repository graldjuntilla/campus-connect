class ChatbotMessageItem {
  final int id;
  final String conversationId;
  final String message;
  final String response;
  final String createdAt;

  const ChatbotMessageItem({
    required this.id,
    required this.conversationId,
    required this.message,
    required this.response,
    required this.createdAt,
  });

  factory ChatbotMessageItem.fromJson(Map<String, dynamic> json) =>
      ChatbotMessageItem(
        id: json['id'] as int,
        conversationId: json['conversation_id'] as String? ?? '',
        message: json['message'] as String? ?? '',
        response: json['response'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
      );
}

class ChatbotReply {
  final int id;
  final String conversationId;
  final String userMessage;
  final String botResponse;
  final String botName;
  final String responseAt;
  final List<String> suggestions;

  const ChatbotReply({
    required this.id,
    required this.conversationId,
    required this.userMessage,
    required this.botResponse,
    required this.botName,
    required this.responseAt,
    required this.suggestions,
  });

  factory ChatbotReply.fromJson(Map<String, dynamic> json) => ChatbotReply(
        id: json['id'] as int,
        conversationId: json['conversation_id'] as String? ?? '',
        userMessage: json['user_message'] as String? ?? '',
        botResponse: json['bot_response'] as String? ?? '',
        botName: json['bot_name'] as String? ?? 'Campus',
        responseAt: json['response_at'] as String? ?? '',
        suggestions: (json['suggestions'] as List? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}
