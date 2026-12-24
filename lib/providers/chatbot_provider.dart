import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../services/chatbot_service.dart';

class ChatbotState {
  final bool isLoading;
  final List<ChatMessageModel> messages;
  final List<String> suggestedQuestions;
  final String? errorMessage;

  ChatbotState({
    required this.isLoading,
    required this.messages,
    required this.suggestedQuestions,
    this.errorMessage,
  });

  ChatbotState copyWith({
    bool? isLoading,
    List<ChatMessageModel>? messages,
    List<String>? suggestedQuestions,
    String? errorMessage,
  }) {
    return ChatbotState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      suggestedQuestions: suggestedQuestions ?? this.suggestedQuestions,
      errorMessage: errorMessage,
    );
  }
}

class ChatbotNotifier extends StateNotifier<ChatbotState> {
  final ChatbotService _service = ChatbotService();

  static const List<String> defaultSuggestions = [
    'How much did I spend this month?',
    'What is my total income?',
    'How much money did I save?',
    'Which category has the highest expenses?',
    'How much budget is remaining?',
    'What are my recurring expenses?',
    'What is my predicted expense for next month?',
  ];

  ChatbotNotifier()
      : super(ChatbotState(
          isLoading: false,
          messages: [],
          suggestedQuestions: defaultSuggestions,
        )) {
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      final history = await _service.getHistory();
      if (history.isNotEmpty) {
        state = state.copyWith(messages: history);
      }
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: 'user',
      message: text,
      timestamp: DateTime.now().toIso8601String(),
    );

    state = state.copyWith(
      isLoading: true,
      messages: [...state.messages, userMsg],
      errorMessage: null,
    );

    try {
      final botResponse = await _service.sendMessage(text);
      state = state.copyWith(
        isLoading: false,
        messages: [...state.messages, botResponse],
      );
    } catch (e) {
      final errorMsg = ChatMessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: 'assistant',
        message: 'Sorry, I ran into an error processing your request: ${e.toString()}',
        timestamp: DateTime.now().toIso8601String(),
      );
      state = state.copyWith(
        isLoading: false,
        messages: [...state.messages, errorMsg],
      );
    }
  }

  Future<void> clearHistory() async {
    try {
      await _service.deleteHistory();
      state = state.copyWith(messages: []);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final chatbotProvider = StateNotifierProvider<ChatbotNotifier, ChatbotState>((ref) {
  return ChatbotNotifier();
});
