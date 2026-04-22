import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class VoicebotApiService {
  // Send message to custom backend agent and return response as stream
  Stream<String> streamChat(String message, List<Map<String, dynamic>> history) async* {
    final url = Uri.parse('${ApiService.baseUrl}/users/agent/chat/');
    
    final body = jsonEncode({
      'message': message,
    });

    try {
      final headers = await ApiService.getAuthHeaders();
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      bool isHtml = response.body.contains('<!DOCTYPE') || response.body.contains('<html');

      if (response.statusCode == 401 || isHtml) {
        // Try refreshing token
        final refreshResult = await ApiService.refreshAccessToken();
        if (refreshResult['success'] == true) {
          final newHeaders = await ApiService.getAuthHeaders();
          final retryResponse = await http.post(
            url,
            headers: newHeaders,
            body: body,
          );
          
          if (retryResponse.body.contains('<!DOCTYPE') || retryResponse.body.contains('<html')) {
            throw Exception('Session expired or API endpoint invalid.');
          }

          if (retryResponse.statusCode == 200 || retryResponse.statusCode == 201) {
            final data = jsonDecode(retryResponse.body);
            yield data['reply']?.toString() ?? "Sorry, I couldn't process your request.";
          } else {
             throw Exception('Failed after retry. Status: ${retryResponse.statusCode}');
          }
        } else {
          throw Exception('Session expired');
        }
      } else if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data != null && data['reply'] != null) {
          // Yield the full string as a single chunk
          yield data['reply'].toString();
        } else {
          yield "Sorry, I couldn't process your request.";
        }
      } else {
        throw Exception('Failed to get chat response. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
