import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class VoicebotApiService {
  // TODO: Replace with your actual OpenAI API Key
  static const String openAiApiKey = 'YOUR_OPENAI_API_KEY'; 

  // Stream chat response from OpenAI SSE endpoint
  Stream<String> streamChat(String message, List<Map<String, dynamic>> history) async* {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    
    // Map local history to OpenAI format.
    // Assume history might have roles like 'human' or 'user', and 'assistant'
    final List<Map<String, dynamic>> messages = [
      {'role': 'system', 'content': 'You are a helpful and concise voice assistant.'},
      ...history.map((msg) {
        String role = msg['role']?.toString().toLowerCase().contains('user') == true ? 'user' : 'assistant';
        return {
          'role': role,
          'content': msg['content'] ?? '',
        };
      }),
      {'role': 'user', 'content': message},
    ];

    final body = jsonEncode({
      'model': 'gpt-3.5-turbo', // Or 'gpt-4o' if you have access
      'messages': messages,
      'stream': true, // Essential for streaming SSE response
    });

    try {
      final request = http.Request('POST', url)
        ..headers['Content-Type'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $openAiApiKey'
        ..body = body;

      final response = await http.Client().send(request);

      if (response.statusCode == 200) {
        final stream = response.stream.transform(utf8.decoder);

        await for (final chunk in stream) {
          // Parse SSE format: "data: {"choices": [{"delta": {"content": "..."}}]}\n\n"
          final lines = chunk.split('\n');
          for (final line in lines) {
            if (line.startsWith('data: ')) {
              final dataStr = line.substring(6).trim();
              if (dataStr.isNotEmpty && dataStr != '[DONE]') {
                try {
                  final data = jsonDecode(dataStr);
                  if (data['choices'] != null && data['choices'].isNotEmpty) {
                    final delta = data['choices'][0]['delta'];
                    if (delta['content'] != null) {
                      yield delta['content'];
                    }
                  }
                } catch (e) {
                  print('Error decoding chunk: $e');
                }
              }
            }
          }
        }
      } else {
        throw Exception('Failed to stream chat. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get TTS audio stream using OpenAI TTS directly
  Future<Stream<List<int>>> getTtsAudio(String text) async {
    final url = Uri.parse('https://api.openai.com/v1/audio/speech');
    final body = jsonEncode({
      'model': 'tts-1',
      'input': text,
      'voice': 'alloy', // Options: alloy, echo, fable, onyx, nova, shimmer
    });

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openAiApiKey',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      return Stream.value(response.bodyBytes);
    } else {
      throw Exception('Failed to get TTS audio: ${response.statusCode}');
    }
  }
}
