import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/admin/dashboard_page.dart';
import '../screens/admin/login_page.dart';
import '../screens/admin/settings_page.dart';
import '../screens/admin/software_form_page.dart';
import '../screens/public/software_detail_page.dart';
import '../screens/public/software_list_page.dart';
import '../services/api_service.dart';

const _kAdminTokenKey = 'admin_token';

ApiService get apiService => _routerApiService;
ApiService _routerApiService = ApiService('');

String? pendingAdminRedirect;

final appReadyListenable = ValueNotifier(false);

void initRouter(ApiService service) {
  _routerApiService = service;
}

Future<String?> _getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_kAdminTokenKey);
}

final router = GoRouter(
  initialLocation: '/',
  refreshListenable: appReadyListenable,
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const SoftwareListPage(),
    ),
    GoRoute(
      path: '/software/:id',
      builder: (_, state) => SoftwareDetailPage(
        id: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/admin/login',
      builder: (_, __) => const LoginPage(),
    ),
    GoRoute(
      path: '/admin',
      builder: (_, __) => const DashboardPage(),
      redirect: _adminGuard,
    ),
    GoRoute(
      path: '/admin/settings',
      builder: (_, __) => const SettingsPage(),
      redirect: _adminGuard,
    ),
    GoRoute(
      path: '/admin/software/new',
      builder: (_, __) => const SoftwareFormPage(),
      redirect: _adminGuard,
    ),
    GoRoute(
      path: '/admin/software/:id/edit',
      builder: (_, state) => SoftwareFormPage(
        editId: int.parse(state.pathParameters['id']!),
      ),
      redirect: _adminGuard,
    ),
  ],
);

Future<String?> _adminGuard(BuildContext context, GoRouterState state) async {
  if (apiService.hasToken()) return null;
  final token = await _getToken();
  if (token == null || token.isEmpty) {
    pendingAdminRedirect = state.uri.toString();
    return '/admin/login';
  }
  apiService.setToken(token);
  return null;
}
