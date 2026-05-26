import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';

import 'package:backend/src/api/check_handler.dart';
import 'package:backend/src/api/router.dart';
import 'package:backend/src/auth/auth.dart';
import 'package:backend/src/config/config.dart';
import 'package:backend/src/database/database.dart';
import 'package:backend/src/scheduler/scheduler.dart';

Future<void> main(List<String> args) async {
  final config = AppConfig.load();

  print('Initializing database...');
  final db = createDatabase(config.databaseUrl);
  final auth = AuthService(
    adminPassword: config.adminPassword,
    adminToken: config.adminToken,
  );

  print('Setting up routes...');
  final apiRouter = createRouter(db, auth);

  final publicDir = '${config.dataDir}/public';
  final cascade = Cascade().add(apiRouter);

  if (Directory(publicDir).existsSync()) {
    final staticHandler = createStaticHandler(
      publicDir,
      serveFilesOutsidePath: true,
      defaultDocument: 'index.html',
    );

    final serverUri = Uri.parse('http://localhost:${config.port}');
    final spaRouter = Router()
      ..get('/admin/<path|.*>', _spaFallback(staticHandler, serverUri))
      ..get('/<path|.*>', _spaFallback(staticHandler, serverUri));

    cascade.add(spaRouter);
  }

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsMiddleware())
      .addHandler(cascade.handler);

  final ip = InternetAddress.anyIPv4;
  final server = await serve(handler, ip, config.port);
  print('Server listening on http://${ip.address}:${server.port}');

  final settings = await db.getSettings();
  final scheduler = AppScheduler();
  scheduler.start(Duration(minutes: settings.checkIntervalMinutes), () async {
    print('Running scheduled check...');
    final entries = await db.listSoftware();
    for (final entry in entries) {
      if (entry.enabled != 1) continue;
      try {
        await checkSoftwareById(db, entry.id);
      } catch (e) {
        print('Check error for ${entry.name}: $e');
      }
    }
  });

  final stop = Completer<void>();
  ProcessSignal.sigint.watch().listen((_) {
    print('Shutting down...');
    scheduler.stop();
    server.close();
    stop.complete();
  });
  await stop.future;
}

Middleware _corsMiddleware() {
  return (innerHandler) {
    return (request) async {
      if (request.method == 'OPTIONS') {
        return Response(204,
          headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type, Authorization',
          },
        );
      }
      final response = await innerHandler(request);
      return response.change(headers: {
        'Access-Control-Allow-Origin': '*',
        ...response.headers,
      });
    };
  };
}

Handler _spaFallback(Handler staticHandler, Uri baseUri) {
  return (Request request) async {
    final response = await staticHandler(request);
    if (response.statusCode == 404) {
      return staticHandler(Request('GET', baseUri.replace(path: '/index.html')));
    }
    return response;
  };
}
