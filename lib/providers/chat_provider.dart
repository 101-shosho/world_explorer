import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai_model.dart';
import '../models/chat_message.dart';
import '../services/api_exception.dart';
import '../services/chat_service.dart';

// Read at build time from env.json. Never write the key inside the code.
const _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');

final chatDioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'https://openrouter.ai/api/v1',
      headers: {'Authorization': 'Bearer $_apiKey'},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  ),
);

final chatServiceProvider = Provider<ChatService>(
  (ref) => ChatService(ref.watch(chatDioProvider)),
);

final freeModelsProvider = FutureProvider<List<AiModel>>(
  (ref) => ref.watch(chatServiceProvider).getFreeModels(),
  retry: (retryCount, error) => null,
);

/// The model the user picked. `null` means "use the first free model".
class SelectedModelNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String modelId) => state = modelId;
}

final selectedModelProvider =
    NotifierProvider<SelectedModelNotifier, String?>(SelectedModelNotifier.new);

final activeModelIdProvider = Provider<String?>((ref) {
  final selected = ref.watch(selectedModelProvider);
  if (selected != null) return selected;
  return ref.watch(freeModelsProvider).value?.firstOrNull?.id;
});

class ChatState {
  const ChatState({this.messages = const [], this.isLoading = false, this.error});

  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<void> send(String text) async {
    if (state.isLoading) return;
    state = state.copyWith(
      messages: [...state.messages, ChatMessage(role: 'user', content: text)],
      clearError: true,
    );
    await _requestReply();
  }

  Future<void> retry() async {
    if (state.isLoading) return;
    state = state.copyWith(clearError: true);
    await _requestReply();
  }

  void clear() => state = const ChatState();

  Future<void> _requestReply() async {
    state = state.copyWith(isLoading: true);
    try {
      final modelId = ref.read(selectedModelProvider) ??
          (await ref.read(freeModelsProvider.future)).firstOrNull?.id;
      if (modelId == null) {
        throw const ApiException('No free model is available right now.');
      }

      final reply = await ref.read(chatServiceProvider).sendMessage(
            modelId: modelId,
            messages: state.messages,
          );
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(role: 'assistant', content: reply),
        ],
        isLoading: false,
      );
    } on ApiException catch (error) {
      state = state.copyWith(isLoading: false, error: error.message);
    }
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);
