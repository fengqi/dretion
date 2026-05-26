import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [SoftwareEntries, VersionHistory, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await into(settings).insert(const SettingsCompanion(
          id: Value(1),
          notifyConfig: Value('{}'),
        ));
      },
    );
  }

  Future<Setting> getSettings() async {
    final s = await select(settings).getSingleOrNull();
    return s ?? const Setting(id: 1, checkIntervalMinutes: 360, notifyConfig: '{}');
  }

  Future<void> saveSettings(SettingsCompanion data) async {
    await into(settings).insert(data, mode: InsertMode.insertOrReplace);
  }

  Future<List<SoftwareEntry>> listSoftware({String? filter}) async {
    final query = select(softwareEntries);
    switch (filter) {
      case 'outdated':
        query.where((t) => t.latestVersion.isNotNull() & t.currentVersion.isNotNull());
      case 'untracked':
        query.where((t) => t.currentVersion.isNull());
    }
    query.orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]);
    return query.get();
  }

  Future<SoftwareEntry?> getSoftware(int id) async {
    return (select(softwareEntries)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertSoftware(SoftwareEntriesCompanion data) async {
    return into(softwareEntries).insert(data);
  }

  Future<bool> updateSoftware(int id, SoftwareEntriesCompanion data) async {
    final count = await (update(softwareEntries)..where((t) => t.id.equals(id))).write(data);
    return count > 0;
  }

  Future<bool> deleteSoftware(int id) async {
    final count = await (delete(softwareEntries)..where((t) => t.id.equals(id))).go();
    return count > 0;
  }

  Future<List<VersionHistoryData>> getVersionHistory(int softwareId) async {
    return (select(versionHistory)
      ..where((t) => t.softwareId.equals(softwareId))
      ..orderBy([(t) => OrderingTerm(expression: t.detectedAt, mode: OrderingMode.desc)])
    ).get();
  }

  Future<void> addVersionHistory(int softwareId, String version, {String? source}) async {
    await into(versionHistory).insert(VersionHistoryCompanion(
      softwareId: Value(softwareId),
      version: Value(version),
      detectedAt: Value(DateTime.now()),
      source: Value(source),
    ));
  }

  Future<void> updateLatestVersion(int softwareId, String version, {String? source}) async {
    await (update(softwareEntries)..where((t) => t.id.equals(softwareId))).write(
      SoftwareEntriesCompanion(
        latestVersion: Value(version),
        latestFoundAt: Value(DateTime.now()),
        lastCheckedAt: Value(DateTime.now()),
      ),
    );
    await addVersionHistory(softwareId, version, source: source);
  }

  Future<void> markChecked(int softwareId) async {
    await (update(softwareEntries)..where((t) => t.id.equals(softwareId))).write(
      SoftwareEntriesCompanion(lastCheckedAt: Value(DateTime.now())),
    );
  }
}

QueryExecutor _createExecutor(String databaseUrl) {
  final uri = Uri.parse(databaseUrl);
  if (uri.scheme == 'sqlite') {
    final path = uri.path.isEmpty ? 'dretion.db' : uri.path;
    final dir = Directory(path).parent;
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return NativeDatabase(File(path));
  }
  throw ArgumentError('Unsupported database URL scheme: ${uri.scheme}');
}

AppDatabase createDatabase(String databaseUrl) {
  return AppDatabase(_createExecutor(databaseUrl));
}
