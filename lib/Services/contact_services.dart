import 'dart:convert';
import 'package:http/http.dart' as http;

class ContactApiService {
  static const String baseUrl = 'https://your-api.com/api';

  static Future<void> sendMessage({
    required String name,
    required String email,
    required String phone,
    required String message,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/contact'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'message': message,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send message');
    }
  }
}
