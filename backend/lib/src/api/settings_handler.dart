import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:drift/drift.dart';

import '../database/database.dart';

Response _json(int status, Map<String, dynamic> body) {
  return Response(status,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
}

Handler settingsGetHandler(AppDatabase db) {
  return (Request request) async {
    final s = await db.getSettings();
    final notifyConfig = jsonDecode(s.notifyConfig) as Map<String, dynamic>;

    return _json(200, {'ok': true, 'data': {
      'github_token': s.githubToken != null ? '********' : null,
      'check_interval_minutes': s.checkIntervalMinutes,
      'notify_config': notifyConfig,
    }});
  };
}

Handler settingsUpdateHandler(AppDatabase db) {
  return (Request request) async {
    final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;

    final companion = SettingsCompanion(
      id: const Value(1),
      githubToken: body.containsKey('github_token') ? Value(body['github_token'] as String?) : Value.absent(),
      checkIntervalMinutes: body['check_interval_minutes'] != null ? Value(body['check_interval_minutes'] as int) : Value.absent(),
      notifyConfig: body['notify_config'] != null ? Value(jsonEncode(body['notify_config'])) : Value.absent(),
    );

    await db.saveSettings(companion);
    return _json(200, {'ok': true});
  };
}
