import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:drift/drift.dart';

import '../database/database.dart';

Response _json(int status, Map<String, dynamic> body) {
  return Response(status,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
}

Handler adminSoftwareListHandler(AppDatabase db) {
  return (Request request) async {
    final entries = await db.listSoftware();
    final list = entries.map((e) => {
      'id': e.id,
      'name': e.name,
      'website': e.website,
      'check_type': e.checkType,
      'check_config': e.checkConfig,
      'current_version': e.currentVersion,
      'current_version_type': e.currentVersionType,
      'current_version_config': e.currentVersionConfig,
      'latest_version': e.latestVersion,
      'notify_channels': e.notifyChannels,
      'last_checked_at': e.lastCheckedAt?.toIso8601String(),
      'enabled': e.enabled == 1,
    }).toList();

    return _json(200, {'ok': true, 'data': list});
  };
}

Handler adminSoftwareCreateHandler(AppDatabase db) {
  return (Request request) async {
    final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;

    final name = body['name'] as String?;
    if (name == null || name.trim().isEmpty) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'name is required'}});
    }

    final checkType = body['check_type'] as String?;
    if (checkType == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'check_type is required'}});
    }

    final now = DateTime.now();
    final id = await db.insertSoftware(SoftwareEntriesCompanion(
      name: Value(name.trim()),
      website: Value(body['website'] as String?),
      checkType: Value(checkType),
      checkConfig: Value(jsonEncode(body['check_config'] ?? {})),
      currentVersion: Value(body['current_version'] as String?),
      currentVersionType: Value(body['current_version_type'] as String? ?? 'manual'),
      currentVersionConfig: Value(body['current_version_config'] != null ? jsonEncode(body['current_version_config']) : null),
      notifyChannels: Value(jsonEncode(body['notify_channels'] ?? [])),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));

    return _json(201, {'ok': true, 'data': {'id': id}});
  };
}

Handler adminSoftwareUpdateHandler(AppDatabase db) {
  return (Request request) async {
    final id = int.tryParse(request.params['id'] ?? '');
    if (id == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'Invalid id'}});
    }

    final existing = await db.getSoftware(id);
    if (existing == null) {
      return _json(404, {'ok': false, 'error': {'code': 'NOT_FOUND', 'message': 'Software not found'}});
    }

    final body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;

    final companion = SoftwareEntriesCompanion(
      name: body['name'] != null ? Value(body['name'] as String) : Value.absent(),
      website: body.containsKey('website') ? Value(body['website'] as String?) : Value.absent(),
      checkType: body['check_type'] != null ? Value(body['check_type'] as String) : Value.absent(),
      checkConfig: body['check_config'] != null ? Value(jsonEncode(body['check_config'])) : Value.absent(),
      currentVersion: body.containsKey('current_version') ? Value(body['current_version'] as String?) : Value.absent(),
      currentVersionType: body['current_version_type'] != null ? Value(body['current_version_type'] as String) : Value.absent(),
      currentVersionConfig: body.containsKey('current_version_config') ? Value(body['current_version_config'] != null ? jsonEncode(body['current_version_config']) : null) : Value.absent(),
      notifyChannels: body['notify_channels'] != null ? Value(jsonEncode(body['notify_channels'])) : Value.absent(),
      updatedAt: Value(DateTime.now()),
    );

    final ok = await db.updateSoftware(id, companion);
    return _json(200, {'ok': ok});
  };
}

Handler adminSoftwareDeleteHandler(AppDatabase db) {
  return (Request request) async {
    final id = int.tryParse(request.params['id'] ?? '');
    if (id == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'Invalid id'}});
    }

    final ok = await db.deleteSoftware(id);
    return _json(200, {'ok': ok});
  };
}
