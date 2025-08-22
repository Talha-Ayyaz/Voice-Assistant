import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';

class GeminiService {
  final List<Map<String, String>> messages = [];

  Future<String> isArtPromptAPI(String prompt) async {
    try {
      final res = await http.post(
        Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$geminiAPIKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                  "Does this message want to generate an AI picture, image, art or anything similar? $prompt . Simply answer with a yes or no."
                }
              ]
            }
          ]
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        String content =
            data['candidates'][0]['content']['parts'][0]['text'] ?? '';
        content = content.trim();

        switch (content.toLowerCase()) {
          case 'yes':
          case 'yes.':
            return await dalleAPI(prompt); // Placeholder
          default:
            return await chatGeminiAPI(prompt);
        }
      }
      return 'An internal error occurred';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> chatGeminiAPI(String prompt) async {
    messages.add({'role': 'user', 'content': prompt});

    try {
      final res = await http.post(
        Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$geminiAPIKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ]
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        String content =
            data['candidates'][0]['content']['parts'][0]['text'] ?? '';
        content = content.trim();

        messages.add({'role': 'assistant', 'content': content});
        return content;
      }
      return 'An internal error occurred';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> dalleAPI(String prompt) async {
    // Gemini API doesn’t support image generation like DALL·E
    return "⚠️ Gemini API does not support image generation yet.";
  }
}
