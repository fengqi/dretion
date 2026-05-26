import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_checker.dart';
import 'checker.dart';

class HtmlChecker implements Checker {
  @override
  Future<String> fetchRawData(String configJson, {String? githubToken}) async {
    final config = jsonDecode(configJson) as Map<String, dynamic>;
    final url = config['url'] as String;
    final method = (config['method'] as String?) ?? 'GET';

    final headers = <String, String>{
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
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

    final body = config['body'] as String?;

    final response = await sendHttpRequest(method, Uri.parse(url), headers: headers, body: body);
    if (response.statusCode != 200) {
      throw Exception('HTML fetch error: ${response.statusCode}');
    }

    return response.body;
  }
}
