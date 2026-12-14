import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

abstract class AiService {
  Future<String> ask(String prompt);
}

class AiException implements Exception {
  AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class FirebaseAiService implements AiService {
  FirebaseAiService({String modelName = 'gemini-3.5-flash-lite'})
    : _model = FirebaseAI.googleAI().generativeModel(
        model: modelName,
        systemInstruction: Content.system(
          'You are a concise hotel reservation concierge in Sarawak, Malaysia. '
          'Help guests with room choices, check-in details, and nearby stays.',
        ),
      );

  final GenerativeModel _model;

  @override
  Future<String> ask(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) {
      throw AiException('Please enter a question first.');
    }

    try {
      final response = await _model
          .generateContent([Content.text(trimmed)])
          .timeout(const Duration(seconds: 20));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw AiException('No response returned.');
      }
      return text;
    } on TimeoutException {
      throw AiException('Request timed out. Please try again.');
    } on FirebaseAIException catch (e) {
      if (e.message.toLowerCase().contains('quota')) {
        throw AiException('Rate limit reached. Wait a moment and try again.');
      }
      throw AiException(e.message);
    } catch (e) {
      throw AiException('Unable to reach AI Concierge: $e');
    }
  }
}
