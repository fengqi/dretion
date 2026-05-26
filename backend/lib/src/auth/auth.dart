import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class AuthService {
  final String? _password;
  final String? _staticToken;
  final Set<String> _sessionTokens = {};
  final Random _random = Random();

  AuthService._(this._password, this._staticToken);

  factory AuthService({String? adminPassword, String? adminToken}) {
    return AuthService._(adminPassword, adminToken);
  }

  String? login(String password) {
    if (_password == null) return null;
    final hash = sha256.convert(utf8.encode(password)).toString();
    final storedHash = sha256.convert(utf8.encode(_password)).toString();
    if (hash != storedHash) return null;
    return _createSession();
  }

  bool validateToken(String token) {
    if (_staticToken != null && token == _staticToken) return true;
    if (_sessionTokens.contains(token)) return true;
    return false;
  }

  String _createSession() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = base64Url.encode(bytes);
    _sessionTokens.add(token);
    return token;
  }
}
