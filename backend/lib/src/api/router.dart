import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../auth/auth.dart';
import '../database/database.dart';
import 'admin_handler.dart';
import 'auth_handler.dart';
import 'check_handler.dart';
import 'settings_handler.dart';
import 'software_handler.dart';

Middleware _adminAuth(AuthService auth) {
  return (innerHandler) {
    return (Request request) async {
      final authHeader = request.headers['authorization'];
      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response(401, headers: {'Content-Type': 'application/json'},
          body: '{"ok":false,"error":{"code":"UNAUTHORIZED","message":"Missing authorization"}}');
      }

      final token = authHeader.substring(7);
      if (!auth.validateToken(token)) {
        return Response(401, headers: {'Content-Type': 'application/json'},
          body: '{"ok":false,"error":{"code":"UNAUTHORIZED","message":"Invalid token"}}');
      }

      return innerHandler(request);
    };
  };
}

Router createRouter(AppDatabase db, AuthService auth) {
  final router = Router();

  // 公开接口
  router.get('/api/software', softwareHandler(db));
  router.get('/api/software/<id>', softwareDetailHandler(db));

  // 管理接口
  router.post('/api/admin/login', authLoginHandler(auth));

  final authMiddleware = _adminAuth(auth);
  router.get('/api/admin/software', authMiddleware(adminSoftwareListHandler(db)));
  router.post('/api/admin/software', authMiddleware(adminSoftwareCreateHandler(db)));
  router.put('/api/admin/software/<id>', authMiddleware(adminSoftwareUpdateHandler(db)));
  router.delete('/api/admin/software/<id>', authMiddleware(adminSoftwareDeleteHandler(db)));
  router.get('/api/admin/settings', authMiddleware(settingsGetHandler(db)));
  router.put('/api/admin/settings', authMiddleware(settingsUpdateHandler(db)));
  router.post('/api/admin/check/<id>', authMiddleware(checkSingleHandler(db)));
  router.post('/api/admin/check-all', authMiddleware(checkAllHandler(db)));

  return router;
}
