import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:drift/drift.dart';

import '../checker/api_checker.dart';
import '../checker/checker.dart';
import '../checker/github_checker.dart';
import '../checker/html_checker.dart';
import '../database/database.dart';
import '../extractor/css_selector_extractor.dart';
import '../extractor/extractor.dart';
import '../extractor/json_path_extractor.dart';
import '../notifier/email_notifier.dart';
import '../notifier/gotify_notifier.dart';
import '../notifier/notifier.dart';
import '../notifier/ntfy_notifier.dart';

Response _json(int status, Map<String, dynamic> body) {
  return Response(status,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
}

int _compareVersions(String a, String b) {
  final aParts = a.split('.');
  final bParts = b.split('.');
  final len = aParts.length > bParts.length ? aParts.length : bParts.length;
  for (var i = 0; i < len; i++) {
    final aNum = int.tryParse(i < aParts.length ? aParts[i] : '0');
    final bNum = int.tryParse(i < bParts.length ? bParts[i] : '0');
    if (aNum != null && bNum != null) {
      if (aNum > bNum) return 1;
      if (aNum < bNum) return -1;
    } else {
      final aStr = i < aParts.length ? aParts[i] : '';
      final bStr = i < bParts.length ? bParts[i] : '';
      final cmp = aStr.compareTo(bStr);
      if (cmp != 0) return cmp < 0 ? -1 : 1;
    }
  }
  return 0;
}

Future<void> checkSoftwareById(AppDatabase db, int id) async {
  final entry = await db.getSoftware(id);
  if (entry == null) return;
  await _checkAndRespond(db, entry);
}

Checker _getChecker(String type) {
  switch (type) {
    case 'github_release':
      return GithubChecker();
    case 'api':
      return ApiChecker();
    case 'html_scrape':
      return HtmlChecker();
    default:
      throw ArgumentError('Unknown check type: $type');
  }
}

Extractor _getExtractor(String checkType, Map<String, dynamic> config) {
  switch (checkType) {
    case 'github_release':
      return JsonPathExtractor();
    case 'api':
      return JsonPathExtractor();
    case 'html_scrape':
      return CssSelectorExtractor();
    default:
      throw ArgumentError('Unknown check type: $checkType');
  }
}

String _getExpression(String checkType, Map<String, dynamic> config) {
  switch (checkType) {
    case 'github_release':
      return config['expression'] as String? ?? '.tag_name';
    case 'api':
      return config['expression'] as String? ?? '.version';
    case 'html_scrape':
      return config['selector'] as String? ?? '';
    default:
      throw ArgumentError('Unknown check type: $checkType');
  }
}

Future<void> _notify(
  AppDatabase db,
  SoftwareEntry entry,
  String currentVersion,
  String latestVersion,
) async {
  final settings = await db.getSettings();
  final notifyConfig = jsonDecode(settings.notifyConfig) as Map<String, dynamic>;
  final channels = jsonDecode(entry.notifyChannels) as List<dynamic>;

  final title = 'dretion: ${entry.name} 有新版本';
  final message = '${entry.name}: $currentVersion → $latestVersion';

  final notifiers = <String, Notifier>{
    'ntfy': NtfyNotifier(),
    'gotify': GotifyNotifier(),
    'email': EmailNotifier(),
  };

  for (final channel in channels) {
    final name = channel as String;
    final notifier = notifiers[name];
    final config = notifyConfig[name] as Map<String, dynamic>?;

    if (notifier != null && config != null) {
      try {
        await notifier.send(title, message, config);
      } catch (_) {
      }
    }
  }
}

Handler checkSingleHandler(AppDatabase db) {
  return (Request request) async {
    final id = int.tryParse(request.params['id'] ?? '');
    if (id == null) {
      return _json(400, {'ok': false, 'error': {'code': 'BAD_REQUEST', 'message': 'Invalid id'}});
    }

    final entry = await db.getSoftware(id);
    if (entry == null) {
      return _json(404, {'ok': false, 'error': {'code': 'NOT_FOUND', 'message': 'Software not found'}});
    }

    return _checkAndRespond(db, entry);
  };
}

Future<String?> _fetchVersion(String checkType, String configJson, {String? githubToken}) async {
  final config = jsonDecode(configJson) as Map<String, dynamic>;
  final checker = _getChecker(checkType);
  final rawData = await checker.fetchRawData(configJson, githubToken: githubToken);
  final extractor = _getExtractor(checkType, config);
  final expression = _getExpression(checkType, config);
  if (expression.isEmpty) return null;
  return extractor.extract(rawData, expression);
}

Future<Response> _checkAndRespond(AppDatabase db, SoftwareEntry entry) async {
  try {
    final settings = await db.getSettings();
    final token = settings.githubToken;

    // Fetch latest version
    final latestVersion = await _fetchVersion(entry.checkType, entry.checkConfig, githubToken: token);

    if (latestVersion == null) {
      await db.markChecked(entry.id);
      return _json(200, {'ok': true, 'data': {
        'checked': true,
        'version_found': null,
        'message': 'Could not extract latest version',
      }});
    }
    await db.updateLatestVersion(entry.id, latestVersion, source: entry.checkType);

    // Fetch current deployed version if not manual
    var currentVersion = entry.currentVersion;
    if (entry.currentVersionType != 'manual' && entry.currentVersionConfig != null) {
      final fetched = await _fetchVersion(entry.currentVersionType, entry.currentVersionConfig!, githubToken: token);
      if (fetched != null) {
        currentVersion = fetched;
        await db.updateSoftware(entry.id, SoftwareEntriesCompanion(
          currentVersion: Value(currentVersion),
        ));
      }
    }

    var isDifferent = false;
    if (currentVersion != null && currentVersion.isNotEmpty) {
      isDifferent = _compareVersions(latestVersion, currentVersion) != 0;
    }

    if (isDifferent) {
      await _notify(db, entry, currentVersion!, latestVersion);
    }

    return _json(200, {'ok': true, 'data': {
      'checked': true,
      'version_found': latestVersion,
      'current_version': currentVersion,
      'is_different': isDifferent,
    }});
  } catch (e) {
    return _json(500, {'ok': false, 'error': {'code': 'CHECK_ERROR', 'message': e.toString()}});
  }
}

Handler checkAllHandler(AppDatabase db) {
  return (Request request) async {
    final entries = await db.listSoftware();
    final results = <Map<String, dynamic>>[];

    for (final entry in entries) {
      if (entry.enabled != 1) continue;
      try {
        final response = await _checkAndRespond(db, entry);
        final body = jsonDecode(await response.readAsString()) as Map<String, dynamic>;
        results.add({
          'id': entry.id,
          'name': entry.name,
          ...body['data'] as Map<String, dynamic>,
        });
      } catch (e) {
        results.add({
          'id': entry.id,
          'name': entry.name,
          'error': e.toString(),
        });
      }
    }

    return _json(200, {'ok': true, 'data': results});
  };
}
