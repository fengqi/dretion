import 'dart:convert';

import 'package:http/http.dart' as http;

import 'checker.dart';

class GithubChecker implements Checker {
  @override
  Future<String> fetchRawData(String configJson, {String? githubToken}) async {
    final config = jsonDecode(configJson) as Map<String, dynamic>;
    final repo = config['repo'] as String;

    final url = 'https://api.github.com/repos/$repo/releases/latest';
    final headers = <String, String>{
      'Accept': 'application/vnd.github.v3+json',
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    };
    if (githubToken != null && githubToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $githubToken';
    }

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode != 200) {
      throw Exception('GitHub API error: ${response.statusCode} ${response.body}');
    }

    return response.body;
  }
}
