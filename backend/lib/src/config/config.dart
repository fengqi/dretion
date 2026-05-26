import 'dart:io';

class AppConfig {
  AppConfig._();

  late final String databaseUrl;
  late final String host;
  late final int port;
  late final String? adminPassword;
  late final String? adminToken;
  late final String dataDir;

  static AppConfig? _instance;

  static AppConfig get instance {
    if (_instance == null) {
      throw StateError('AppConfig not initialized. Call AppConfig.load() first.');
    }
    return _instance!;
  }

  factory AppConfig.load() {
    final config = AppConfig._();
    config.databaseUrl = Platform.environment['DRETION_DATABASE_URL'] ?? 'sqlite:dretion.db';
    config.host = Platform.environment['DRETION_HOST'] ?? '0.0.0.0';
    config.port = int.tryParse(Platform.environment['DRETION_PORT'] ?? '8080') ?? 8080;
    config.adminPassword = Platform.environment['DRETION_ADMIN_PASSWORD'];
    config.adminToken = Platform.environment['DRETION_ADMIN_TOKEN'];
    config.dataDir = Platform.environment['DRETION_DATA_DIR'] ?? '.';

    _instance = config;
    return config;
  }
}
