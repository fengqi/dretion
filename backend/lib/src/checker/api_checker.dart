import 'dart:convert';

import 'package:http/http.dart' as http;

import 'checker.dart';

Map<String, String> buildAuthHeaders(Map<String, dynamic> auth) {
  if (auth.isEmpty) return {};

  final type = auth['type'] as String?;
  switch (type) {
    case 'basic':
      final user = auth['username'] as String? ?? '';
      final pass = auth['password'] as String? ?? '';
      final encoded = base64Encode(utf8.encode('$user:$pass'));
      return {'Authorization': 'Basic $encoded'};
    case 'bearer':
      final token = auth['token'] as String? ?? '';
      if (token.isNotEmpty) {
        return {'Authorization': 'Bearer $token'};
      }
      return {};
    case 'header':
      final headers = auth['headers'] as List<dynamic>? ?? [];
      final result = <String, String>{};
      for (final h in headers) {
        final entry = h as Map<String, dynamic>;
        final key = entry['key'] as String?;
        final value = entry['value'] as String?;
        if (key != null && value != null) {
          result[key] = value;
        }
      }
      return result;
    default:
      return {};
  }
}

class ApiChecker implements Checker {
  @override
  Future<String> fetchRawData(String configJson, {String? githubToken}) async {
    final config = jsonDecode(configJson) as Map<String, dynamic>;
    final url = config['url'] as String;

    final headers = <String, String>{
      'User-Agent': 'dretion/1.0',
    };

    final auth = config['auth'] as Map<String, dynamic>?;
    if (auth != null) {
      headers.addAll(buildAuthHeaders(auth));
    }
    if ((config['use_github_token'] as bool?) == true && githubToken != null && githubToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $githubToken';
    }

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode} ${response.body}');
    }

    return response.body;
  }
}
