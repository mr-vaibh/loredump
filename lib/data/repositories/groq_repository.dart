import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/constants/prompt_constants.dart';
import '../../domain/entities/story_theme.dart';

class GroqRepository {
  final String apiKey;
  final http.Client _client;

  GroqRepository({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  String _systemPromptFor(StoryTheme theme, String? customPrompt) =>
      switch (theme) {
        StoryTheme.dramatic => PromptConstants.dramaticSystem,
        StoryTheme.darkComedy => PromptConstants.darkComedySystem,
        StoryTheme.thrillerNoir => PromptConstants.thrillerNoirSystem,
        StoryTheme.natureDocumentary => PromptConstants.natureDocumentarySystem,
        StoryTheme.romance => PromptConstants.romanceSystem,
        StoryTheme.cosmicHorror => PromptConstants.cosmicHorrorSystem,
        StoryTheme.custom => customPrompt ?? PromptConstants.dramaticSystem,
      };

  Future<String> generateStory({
    required Uint8List imageBytes,
    required StoryTheme theme,
    String? customPrompt,
    String? seriesContext,
  }) async {
    final base64Image = base64Encode(imageBytes);
    final systemPrompt = _systemPromptFor(theme, customPrompt);

    final userContent = seriesContext != null
        ? 'This photo is part of a series. Previous context: $seriesContext\n\nNow continue the story arc for this next photo.'
        : 'Write a story for this photo.';

    final body = jsonEncode({
      'model': AppConstants.defaultModel,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {
          'role': 'user',
          'content': [
            {
              'type': 'image_url',
              'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
            },
            {'type': 'text', 'text': userContent},
          ],
        },
      ],
      'max_tokens': 500,
      'temperature': 1.1,
    });

    final response = await _client.post(
      Uri.parse('${AppConstants.groqBaseUrl}/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode != 200) {
      throw GroqApiException(
        statusCode: response.statusCode,
        message: response.body,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['choices'][0]['message']['content'] as String;
  }

  void dispose() => _client.close();
}

class GroqApiException implements Exception {
  final int statusCode;
  final String message;
  const GroqApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'GroqApiException($statusCode): $message';
}
