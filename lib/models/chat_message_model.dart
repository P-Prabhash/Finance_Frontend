class ChatMessageModel {
  final String id;
  final String sender; // 'user' or 'assistant'
  final String message;
  final String timestamp;
  final List<String>? suggestedQuestions;

  ChatMessageModel({
    required this.id,
    required this.sender,
    required this.message,
    required this.timestamp,
    this.suggestedQuestions,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      sender: json['sender'] ?? 'assistant',
      message: json['message'] ?? json['response'] ?? '',
      timestamp: json['timestamp'] ?? json['created_at'] ?? DateTime.now().toIso8601String(),
      suggestedQuestions: (json['suggested_questions'] as List? ?? []).map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'message': message,
      'timestamp': timestamp,
      'suggested_questions': suggestedQuestions,
    };
  }
}
