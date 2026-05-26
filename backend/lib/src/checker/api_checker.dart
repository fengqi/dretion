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

Future<http.Response> sendHttpRequest(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
}) async {
  switch (method.toUpperCase()) {
    case 'GET':
      return http.get(uri, headers: headers);
    case 'POST':
      return http.post(uri, headers: headers, body: body);
    case 'PUT':
      return http.put(uri, headers: headers, body: body);
    case 'PATCH':
      return http.patch(uri, headers: headers, body: body);
    case 'DELETE':
      return http.delete(uri, headers: headers);
    case 'HEAD':
      return http.head(uri, headers: headers);
    default:
      return http.get(uri, headers: headers);
  }
}

class ApiChecker implements Checker {
  @override
  Future<String> fetchRawData(String configJson, {String? githubToken}) async {
    final config = jsonDecode(configJson) as Map<String, dynamic>;
    final url = config['url'] as String;
    final method = (config['method'] as String?) ?? 'GET';

    final headers = <String, String>{
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      'Accept': 'application/json, text/plain, */*',
      'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
    };

    final contentType = config['content_type'] as String?;
    if (contentType != null && contentType.isNotEmpty) {
      headers['Content-Type'] = contentType;
    }

    final customHeaders = config['headers'] as Map<String, dynamic>?;
    if (customHeaders != null) {
      for (final entry in customHeaders.entries) {
        if (entry.value is String) {
          headers[entry.key] = entry.value as String;
        }
      }
    }

    final auth = config['auth'] as Map<String, dynamic>?;
    if (auth != null) {
      headers.addAll(buildAuthHeaders(auth));
    }
    if ((config['use_github_token'] as bool?) == true && githubToken != null && githubToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $githubToken';
    }

    final body = config['body'] as String?;

    final response = await sendHttpRequest(method, Uri.parse(url), headers: headers, body: body);
    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode} ${response.body}');
    }

    return response.body;
  }
}
