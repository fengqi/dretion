import 'dart:convert';

import 'package:http/http.dart' as http;

import 'notifier.dart';

class GotifyNotifier implements Notifier {
  @override
  Future<void> send(String title, String message, Map<String, dynamic> config) async {
    final server = (config['server'] as String? ?? '').replaceAll(RegExp(r'/+$'), '');
    final token = config['token'] as String?;

    if (server.isEmpty || token == null || token.isEmpty) {
      throw Exception('Gotify server or token not configured');
    }

    final url = '$server/message?token=$token';
    await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'message': message,
        'priority': 5,
      }),
    );
  }
}
