import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/constants/constants.dart';

final geminiServiceProvider = Provider((ref) => GeminiService());

class GeminiService {
  static const List<String> _models = [
    'gemini-3.8-flash',
    'gemini-3.5-flash-lite',
  ];

  Future<String> summarizePost({
    required String title,
    required String communityName,
    String? description,
    String? link,
    List<String> comments = const [],
  }) async {
    final apiKey = Constants.geminiApiKey.trim();
    if (apiKey.isEmpty || apiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      throw Exception(
        'Gemini API key not configured. Add your key in lib/core/constants/constants.dart.',
      );
    }

    final buffer = StringBuffer()
      ..writeln('Community: r/$communityName')
      ..writeln('Post Title: $title');

    if (description != null && description.trim().isNotEmpty) {
      buffer.writeln('Post Body:\n${description.trim()}');
    }
    if (link != null && link.trim().isNotEmpty) {
      buffer.writeln('Shared Link: ${link.trim()}');
    }
    if (comments.isNotEmpty) {
      buffer.writeln('Comments:');
      for (final c in comments.take(15)) {
        buffer.writeln('- $c');
      }
    }

    final prompt = '''
Summarize the post below into a clear, accurate 3 to 4 bullet-point TL;DR.

Rules:
- Summarize ONLY the facts, topics, and points actually written in the post title, body, link, and comments below.
- Do not mention campus policies or complain about the topic—just summarize the text provided.
- Use plain bullet points (•) with no markdown bolding (**) or headers (#).
- Keep the total summary under 100 words.

${buffer.toString()}
''';

    Exception? lastError;

    for (final model in _models) {
      try {
        return await _callGenerateContent(
          apiKey: apiKey,
          model: model,
          prompt: prompt,
        ).timeout(const Duration(seconds: 12));
      } on TimeoutException {
        lastError = Exception(
          'Request timed out. Check emulator internet connection.',
        );
      } catch (e) {
        lastError = Exception(e.toString());
      }
    }

    throw lastError ?? Exception('Failed to generate AI summary.');
  }

  Future<String> _callGenerateContent({
    required String apiKey,
    required String model,
    required String prompt,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);

    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');

      final payload = jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt}
            ],
          }
        ],
        'generationConfig': {
          'temperature': 0.3,
          'maxOutputTokens': 1024,
        },
      });

      request.add(utf8.encode(payload));
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        String msg = 'HTTP ${response.statusCode}';
        try {
          final decodedError = jsonDecode(responseBody);
          msg = decodedError['error']?['message'] ?? msg;
        } catch (_) {}
        throw Exception('Gemini ($model): $msg');
      }

      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception('No summary returned by Gemini.');
      }

      final parts = candidates[0]['content']?['parts'] as List<dynamic>? ?? [];
      final text = parts
          .map((p) => (p['text'] ?? '').toString())
          .join()
          .replaceAll('**', '')
          .trim();

      if (text.isEmpty) {
        throw Exception('Empty summary response.');
      }
      return text;
    } finally {
      client.close(force: true);
    }
  }
}
