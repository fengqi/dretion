import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_checker.dart';
import 'checker.dart';

class HtmlChecker implements Checker {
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

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode != 200) {
      throw Exception('HTML fetch error: ${response.statusCode}');
    }

    return response.body;
  }
}
