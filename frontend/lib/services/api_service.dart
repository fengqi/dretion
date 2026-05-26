import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/settings.dart';
import '../models/software.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException({this.statusCode, required this.message});

  bool get isAuthError => statusCode == 401;

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  final String _baseUrl;
  final http.Client _client;
  String? _token;

  ApiService(String baseUrl, {http.Client? client})
      : _baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  Map<String, String> get _headers {
    final h = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_token != null) {
      h['Authorization'] = 'Bearer $_token';
    }
    return h;
  }

  bool hasToken() => _token != null && _token!.isNotEmpty;

  void setToken(String token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  Future<Map<String, dynamic>> _request(
    Future<http.Response> Function() fn,
  ) async {
    try {
      final response = await fn().timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) {
        throw ApiException(statusCode: 401, message: '认证已过期，请重新登录');
      }
      if (response.statusCode >= 400) {
        var msg = '请求失败 (${response.statusCode})';
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          final errMsg =
              (body['error'] as Map<String, dynamic>?)?['message'] as String?;
          if (errMsg != null) msg = errMsg;
        } catch (_) {}
        throw ApiException(statusCode: response.statusCode, message: msg);
      }
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw NetworkException('无法连接到服务器，请检查网络连接和服务器地址');
    } on TimeoutException {
      throw NetworkException('请求超时，请稍后重试');
    } on FormatException {
      throw NetworkException('服务器返回数据格式异常');
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    return _request(() => _client.get(
          Uri.parse('$_baseUrl$path'),
          headers: _headers,
        ));
  }

  Future<Map<String, dynamic>> _post(String path,
      {Map<String, dynamic>? body}) async {
    return _request(() => _client.post(
          Uri.parse('$_baseUrl$path'),
          headers: _headers,
          body: body != null ? jsonEncode(body) : null,
        ));
  }

  Future<Map<String, dynamic>> _put(String path,
      {Map<String, dynamic>? body}) async {
    return _request(() => _client.put(
          Uri.parse('$_baseUrl$path'),
          headers: _headers,
          body: body != null ? jsonEncode(body) : null,
        ));
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    return _request(() => _client.delete(
          Uri.parse('$_baseUrl$path'),
          headers: _headers,
        ));
  }

  Future<List<Software>> getSoftwareList({String? filter}) async {
    final query = filter != null ? '?filter=$filter' : '';
    final result = await _get('/api/software$query');
    final list = result['data'] as List<dynamic>;
    return list.map((e) => Software.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getSoftwareDetail(int id) async {
    final result = await _get('/api/software/$id');
    return result['data'] as Map<String, dynamic>;
  }

  Future<String> login(String password) async {
    final result = await _post('/api/admin/login', body: {'password': password});
    if (result['ok'] != true) {
      throw ApiException(
        statusCode: null,
        message: result['error']?['message'] ?? 'Login failed',
      );
    }
    final token = result['data']['token'] as String;
    _token = token;
    return token;
  }

  Future<List<Software>> adminGetSoftwareList() async {
    final result = await _get('/api/admin/software');
    final list = result['data'] as List<dynamic>;
    return list.map((e) => Software.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<int> createSoftware(Map<String, dynamic> data) async {
    final result = await _post('/api/admin/software', body: data);
    return result['data']['id'] as int;
  }

  Future<void> updateSoftware(int id, Map<String, dynamic> data) async {
    await _put('/api/admin/software/$id', body: data);
  }

  Future<void> deleteSoftware(int id) async {
    await _delete('/api/admin/software/$id');
  }

  Future<Map<String, dynamic>> checkSoftware(int id) async {
    final result = await _post('/api/admin/check/$id');
    return result;
  }

  Future<List<Map<String, dynamic>>> checkAll() async {
    final result = await _post('/api/admin/check-all');
    return (result['data'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<AppSettings> getSettings() async {
    final result = await _get('/api/admin/settings');
    return AppSettings.fromJson(result['data'] as Map<String, dynamic>);
  }

  Future<void> updateSettings(Map<String, dynamic> data) async {
    await _put('/api/admin/settings', body: data);
  }
}
