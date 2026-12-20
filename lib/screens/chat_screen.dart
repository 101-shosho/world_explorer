import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_error_banner.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/model_picker.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.initialPrompt});

  /// When set, this question is sent as soon as the screen opens.
  final String? initialPrompt;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final prompt = widget.initialPrompt;
    if (prompt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(chatProvider.notifier).send(prompt);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    ref.read(chatProvider.notifier).send(text);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatProvider);
    ref.listen(chatProvider, (previous, next) => _scrollToEnd());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel AI'),
        actions: [
          const ModelPicker(),
          IconButton(
            tooltip: 'New chat',
            icon: const Icon(Icons.delete_outline),
            onPressed: chat.isLoading || chat.messages.isEmpty
                ? null
                : ref.read(chatProvider.notifier).clear,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.messages.isEmpty
                ? const EmptyView(
                    message: 'Ask me anything about countries.',
                    icon: Icons.smart_toy_outlined,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: chat.messages.length,
                    itemBuilder: (context, index) =>
                        ChatBubble(message: chat.messages[index]),
                  ),
          ),
          if (chat.isLoading) const LinearProgressIndicator(),
          if (chat.error != null)
            ChatErrorBanner(
              message: chat.error!,
              onRetry: ref.read(chatProvider.notifier).retry,
            ),
          ChatInputBar(
            controller: _inputController,
            enabled: !chat.isLoading,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}
