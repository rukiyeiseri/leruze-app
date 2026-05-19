import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';


class GeminiClient {
  GeminiClient._();

  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static List<String> get _models {
    final raw = dotenv.env['GEMINI_MODELS'] ?? '';
    return raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  static Future<String> generate({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    final models = _models;
    for (final modelId in models) {
      final model = GenerativeModel(
        model: modelId,
        apiKey: _apiKey,
        systemInstruction: Content.text(systemPrompt),
      );
      try {
        final response = await model.generateContent([Content.text(userPrompt)]);
        debugPrint('[GeminiClient:$modelId] OK');
        return response.text ?? '';
      } catch (e) {
        final err = e.toString();
        if (_isQuotaError(err)) {
          debugPrint('[GeminiClient:$modelId] quota exceeded → next model');
          continue;
        }
        rethrow;
      }
    }
    throw Exception('All Gemini models quota exceeded');
  }

  static bool _isQuotaError(String error) =>
      error.contains('quota') ||
      error.contains('RESOURCE_EXHAUSTED') ||
      error.contains('429');
}
