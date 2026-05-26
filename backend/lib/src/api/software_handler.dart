import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../database/database.dart';

Response _json(int status, Map<String, dynamic> body) {
  return Response(status,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
}

Map<String, dynamic> _entryToJson(SoftwareEntry e) {
  return {
    'id': e.id,
    'name': e.name,
    'website': e.website,
    'check_type': e.checkType,
    'current_version': e.currentVersion,
    'latest_version': e.latestVersion,
    'last_checked_at': e.lastCheckedAt?.toIso8601String(),
    'latest_found_at': e.latestFoundAt?.toIso8601String(),
    'enabled': e.enabled == 1,
  };
}

Handler softwareHandler(AppDatabase db) {
  return (Request request) async {
    final params = request.url.queryParameters;
    final filter = params['filter'];

    final entries = await db.listSoftware(filter: filter);
    final list = entries.map(_entryToJson).toList();

    return _json(200, {'ok': true, 'data': list});
  };
}

Handler softwareDetailHandler(AppDatabase db) {
  return (Request request) async {
    final id = int.tryParse(request.params['id'] ?? '');
    if (id == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'Invalid id'}});
    }

    final entry = await db.getSoftware(id);
    if (entry == null) {
      return _json(404, {'ok': false, 'error': {'code': 'NOT_FOUND', 'message': 'Software not found'}});
    }

    final history = await db.getVersionHistory(id);

    return _json(200, {
      'ok': true,
      'data': {
        ..._entryToJson(entry),
        'check_config': entry.checkConfig,
        'current_version_type': entry.currentVersionType,
        'current_version_config': entry.currentVersionConfig,
        'notify_channels': entry.notifyChannels,
        'history': history.map((h) => {
          'id': h.id,
          'version': h.version,
          'detected_at': h.detectedAt.toIso8601String(),
          'source': h.source,
        }).toList(),
      },
    });
  };
}
