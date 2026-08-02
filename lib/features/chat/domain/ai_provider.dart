import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class AiMessage {
  final String role;
  final String content;

  const AiMessage({required this.role, required this.content});

  Map<String, String> toJson() => {'role': role, 'content': content};
}

enum AiProviderType { llamaCloud, openAi, gemini, groq, deepSeek, openRouter, together, custom }

extension AiProviderTypeX on AiProviderType {
  String get label => switch (this) {
    AiProviderType.llamaCloud => 'Llama Cloud',
    AiProviderType.openAi => 'OpenAI',
    AiProviderType.gemini => 'Google Gemini',
    AiProviderType.groq => 'Groq',
    AiProviderType.deepSeek => 'DeepSeek',
    AiProviderType.openRouter => 'OpenRouter',
    AiProviderType.together => 'Together AI',
    AiProviderType.custom => 'Custom OpenAI-compatible',
  };

  String get defaultBaseUrl => switch (this) {
    AiProviderType.llamaCloud => 'https://api.llamacloud.com/v1',
    AiProviderType.openAi => 'https://api.openai.com/v1',
    AiProviderType.gemini => 'https://generativelanguage.googleapis.com/v1beta/openai',
    AiProviderType.groq => 'https://api.groq.com/openai/v1',
    AiProviderType.deepSeek => 'https://api.deepseek.com',
    AiProviderType.openRouter => 'https://openrouter.ai/api/v1',
    AiProviderType.together => 'https://api.together.xyz/v1',
    AiProviderType.custom => '',
  };

  String get defaultModel => switch (this) {
    AiProviderType.llamaCloud => 'llama-cloud-llm',
    AiProviderType.openAi => 'gpt-4o-mini',
    AiProviderType.gemini => 'gemini-2.0-flash',
    AiProviderType.groq => 'llama-3.1-70b-versatile',
    AiProviderType.deepSeek => 'deepseek-chat',
    AiProviderType.openRouter => 'openai/gpt-4o-mini',
    AiProviderType.together => 'meta-llama/Llama-3-70b-chat-hf',
    AiProviderType.custom => '',
  };

  String get defaultApiKeyUrl => switch (this) {
    AiProviderType.llamaCloud => 'https://cloud.llamaindex.ai/api-key',
    AiProviderType.openAi => 'https://platform.openai.com/api-keys',
    AiProviderType.gemini => 'https://aistudio.google.com/app/apikey',
    AiProviderType.groq => 'https://console.groq.com/keys',
    AiProviderType.deepSeek => 'https://platform.deepseek.com/api_keys',
    AiProviderType.openRouter => 'https://openrouter.ai/keys',
    AiProviderType.together => 'https://api.together.xyz/settings/api-keys',
    AiProviderType.custom => '',
  };

  IconData get icon => switch (this) {
    AiProviderType.llamaCloud => Icons.cloud,
    AiProviderType.openAi => Icons.auto_awesome,
    AiProviderType.gemini => Icons.diamond,
    AiProviderType.groq => Icons.bolt,
    AiProviderType.deepSeek => Icons.psychology,
    AiProviderType.openRouter => Icons.route,
    AiProviderType.together => Icons.group_work,
    AiProviderType.custom => Icons.settings_input_component,
  };

  String get description => switch (this) {
    AiProviderType.llamaCloud => 'Default • LlamaIndex Cloud LLM',
    AiProviderType.openAi => 'GPT-4o, GPT-4o-mini, o1 & more',
    AiProviderType.gemini => 'Gemini 2.0 Flash, Pro & more',
    AiProviderType.groq => 'Ultra-fast inference (Llama, Mixtral)',
    AiProviderType.deepSeek => 'DeepSeek Chat & Reasoning',
    AiProviderType.openRouter => 'Multi-model gateway',
    AiProviderType.together => 'Open-source model hosting',
    AiProviderType.custom => 'Any OpenAI-compatible endpoint',
  };
}

class AiProviderException implements Exception {
  final String message;

  const AiProviderException(this.message);

  @override
  String toString() => message;
}

abstract class AiProvider {
  Future<AiMessage> chat({required List<AiMessage> messages});

  Future<String> summarize(String text) =>
      _singlePrompt('Summarize this document clearly:\n\n$text');
  Future<String> explain(String text) =>
      _singlePrompt('Explain this text in simple language:\n\n$text');
  Future<String> translate(String text, String language) =>
      _singlePrompt('Translate this text to $language:\n\n$text');
  Future<String> quiz(String text) => _singlePrompt(
    'Create a short quiz with answers from this text:\n\n$text',
  );
  Future<String> flashcards(String text) =>
      _singlePrompt('Create study flashcards from this text:\n\n$text');

  Future<String> _singlePrompt(String prompt) async {
    final response = await chat(
      messages: [AiMessage(role: 'user', content: prompt)],
    );
    return response.content;
  }
}

class OpenAiCompatibleProvider extends AiProvider {
  final Dio _dio;
  final String apiKey;
  final String model;
  final String baseUrl;

  OpenAiCompatibleProvider({
    required this.apiKey,
    required this.model,
    required this.baseUrl,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  Future<AiMessage> chat({required List<AiMessage> messages}) async {
    if (apiKey.trim().isEmpty) {
      throw const AiProviderException(
        'Add an API key in Settings before using AI.',
      );
    }
    if (model.trim().isEmpty) {
      throw const AiProviderException(
        'Choose a model in Settings before using AI.',
      );
    }
    if (baseUrl.trim().isEmpty) {
      throw const AiProviderException('Add a provider endpoint in Settings.');
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '${baseUrl.replaceFirst(RegExp(r'/$'), '')}/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': model,
          'messages': messages.map((message) => message.toJson()).toList(),
        },
      );
      final content = response.data?['choices']?[0]?['message']?['content'];
      if (content is! String || content.trim().isEmpty) {
        throw const AiProviderException(
          'The provider returned an empty response.',
        );
      }
      return AiMessage(role: 'assistant', content: content.trim());
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final dynamic data = error.response?.data;
      String? detail;
      if (data is Map) {
        if (data['error'] is Map) {
          detail = data['error']['message']?.toString() ?? data['error'].toString();
        } else if (data['error'] != null) {
          detail = data['error'].toString();
        } else {
          detail = data.toString();
        }
      } else if (data != null) {
        detail = data.toString();
      }
      
      throw AiProviderException(
        detail == null
            ? 'AI request failed${status == null ? '' : ' ($status)'}.'
            : 'AI request failed ($status): $detail',
      );
    }
  }
}
