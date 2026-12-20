import 'package:dio/dio.dart';

import '../models/ai_model.dart';
import '../models/chat_message.dart';
import 'api_exception.dart';

class ChatService {
  ChatService(this._dio);

  static const _systemPrompt =
      'You are a friendly geography and travel expert. Answer briefly and clearly. '
      'If you are not sure about something, say so.';

  final Dio _dio;

  Future<List<AiModel>> getFreeModels() async {
    try {
      final response = await _dio.get('/models');
      final data = (response.data as Map<String, dynamic>)['data'] as List;
      return data
          .map((item) => AiModel.fromJson(item as Map<String, dynamic>))
          .where((model) => model.id.endsWith(':free'))
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on TypeError {
      throw const ApiException('Failed to read data from the server.');
    }
  }

  /// The AI has no memory, so we send the whole conversation every time.
  Future<String> sendMessage({
    required String modelId,
    required List<ChatMessage> messages,
  }) async {
    try {
      final response = await _dio.post(
        '/chat/completions',
        data: {
          'model': modelId,
          'messages': [
            {'role': 'system', 'content': _systemPrompt},
            ...messages.map((message) => message.toJson()),
          ],
        },
      );
      final choices = (response.data as Map<String, dynamic>)['choices'] as List;
      if (choices.isEmpty) {
        throw const ApiException('The model sent an empty answer.');
      }
      final message =
          (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>;
      return message['content'] as String? ?? '';
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on TypeError {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
