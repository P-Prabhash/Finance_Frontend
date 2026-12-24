import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/chatbot_provider.dart';
import '../../routes/route_names.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? customText]) {
    final text = customText ?? _inputController.text.trim();
    if (text.isEmpty) return;

    _inputController.clear();
    ref.read(chatbotProvider.notifier).sendMessage(text);

    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatbotProvider);
    final double screenHeight = MediaQuery.of(context).size.height;

    Widget content = SizedBox(
      height: (screenHeight - 160).clamp(450.0, 800.0),
      child: Column(
        children: [
          // Chat Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.psychology, color: AppColors.primaryPurple, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Finance Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('AI powered by backend financial data', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.secondaryText),
                  tooltip: 'Clear Chat History',
                  onPressed: () => ref.read(chatbotProvider.notifier).clearHistory(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Suggested Questions Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: state.suggestedQuestions.map((q) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(q, style: const TextStyle(fontSize: 11, color: AppColors.primaryPurple)),
                    backgroundColor: AppColors.primaryPurple.withOpacity(0.08),
                    side: BorderSide.none,
                    onPressed: () => _sendMessage(q),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Chat Message List
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: state.messages.isEmpty
                  ? const Center(
                      child: Text(
                        'Ask any question about your financial records!',
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: state.messages.length,
                      itemBuilder: (ctx, idx) {
                        final msg = state.messages[idx];
                        final isUser = msg.sender == 'user';

                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            constraints: const BoxConstraints(maxWidth: 400),
                            decoration: BoxDecoration(
                              color: isUser ? AppColors.primaryPurple : AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              msg.message,
                              style: TextStyle(
                                color: isUser ? Colors.white : AppColors.primaryText,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Input Field & Send Button
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  onSubmitted: (val) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Ask anything about your finances...',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                icon: state.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                style: IconButton.styleFrom(backgroundColor: AppColors.primaryPurple),
                onPressed: state.isLoading ? null : () => _sendMessage(),
              ),
            ],
          ),
        ],
      ),
    );

    return ResponsiveLayout(
      title: 'AI Financial Assistant',
      currentRoute: RouteNames.chatbot,
      body: content,
    );
  }
}
