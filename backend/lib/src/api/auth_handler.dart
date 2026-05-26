import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../auth/auth.dart';

Response _json(int status, Map<String, dynamic> body) {
  return Response(status,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
}

Handler authLoginHandler(AuthService auth) {
  return (Request request) async {
    final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
    final password = body['password'] as String?;

    if (password == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'password is required'}});
    }

    final sessionToken = auth.login(password);
    if (sessionToken == null) {
      return _json(401, {'ok': false, 'error': {'code': 'UNAUTHORIZED', 'message': 'Invalid credentials'}});
    }

    return _json(200, {'ok': true, 'data': {'token': sessionToken}});
  };
}
