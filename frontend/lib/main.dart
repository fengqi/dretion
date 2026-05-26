import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart' show usePathUrlStrategy;
import 'package:shared_preferences/shared_preferences.dart';

import 'services/api_service.dart';
import 'router/router.dart';
import 'theme/app_theme.dart';

const String _kBaseUrlKey = 'base_url';
const String _kThemeKey = 'theme_name';
const String _kAdminTokenKey = 'admin_token';

void main() {
  usePathUrlStrategy();
  runApp(const DretionApp());
}

class DretionApp extends StatefulWidget {
  const DretionApp({super.key});

  @override
  State<DretionApp> createState() => _DretionAppState();
}

class _DretionAppState extends State<DretionApp> {
  String _themeName = 'light';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var baseUrl = prefs.getString(_kBaseUrlKey) ?? '';
      final token = prefs.getString(_kAdminTokenKey);
      final theme = prefs.getString(_kThemeKey) ?? 'light';

      if (baseUrl.isEmpty) {
        baseUrl = await _showBaseUrlDialog(prefs) ?? 'http://localhost:8080';
      }

      final svc = ApiService(baseUrl);
      if (token != null) {
        svc.setToken(token);
      }
      initRouter(svc);

      if (!mounted) return;
      setState(() {
        _themeName = theme;
        _ready = true;
      });
      appReadyListenable.value = true;
    } catch (e) {
      final svc = ApiService('http://localhost:8080');
      initRouter(svc);
      if (!mounted) return;
      setState(() => _ready = true);
      appReadyListenable.value = true;
    }
  }

  Future<String?> _showBaseUrlDialog(SharedPreferences prefs) async {
    final controller = TextEditingController(text: 'http://localhost:8080');
    final url = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('配置服务器'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('请设置 Dretion 服务器地址'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: '服务器地址',
                border: OutlineInputBorder(),
                hintText: 'http://localhost:8080',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('使用默认'),
          ),
          FilledButton(
            onPressed: () {
              final v = controller.text.trim();
              Navigator.pop(ctx, v.isNotEmpty ? v : null);
            },
            child: const Text('连接'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (url != null) {
      await prefs.setString(_kBaseUrlKey, url);
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'dretion',
      theme: AppTheme.themeFromName(_themeName),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      builder: (context, child) {
        if (!_ready) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return child!;
      },
    );
  }
}
