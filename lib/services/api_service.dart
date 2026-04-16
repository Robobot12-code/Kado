import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Replace this with your development host or device-accessible address.
  /// For an Android emulator, use 10.0.2.2 when running the server locally.
  final String baseUrl = 'http://10.0.2.2:3000/api';

  Future<Map<String, dynamic>> createSession(
    String content,
    int focusScore,
    String userId,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/sessions/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'content': content,
        'focusScore': focusScore,
        'userId': userId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to create session: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> fetchSessions() async {
    final response = await http.get(Uri.parse('$baseUrl/sessions'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load sessions: ${response.statusCode}');
    }

    return jsonDecode(response.body) as List<dynamic>;
  }
}
