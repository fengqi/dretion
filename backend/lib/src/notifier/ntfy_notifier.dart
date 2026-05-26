import 'package:http/http.dart' as http;

import 'notifier.dart';

class NtfyNotifier implements Notifier {
  @override
  Future<void> send(String title, String message, Map<String, dynamic> config) async {
    final server = (config['server'] as String? ?? 'https://ntfy.sh').replaceAll(RegExp(r'/+$'), '');
    final topic = config['topic'] as String?;

    if (topic == null || topic.isEmpty) {
      throw Exception('ntfy topic not configured');
    }

    final url = '$server/$topic';
    await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'text/plain'},
      body: '$title\n$message',
    );
  }
}
