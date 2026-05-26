import 'package:drift/drift.dart';

class SoftwareEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(max: 255)();
  TextColumn get website => text().withLength(max: 1024).nullable()();
  TextColumn get checkType => text().withLength(max: 32)();
  TextColumn get checkConfig => text()();
  TextColumn get currentVersion => text().withLength(max: 64).nullable()();
  TextColumn get currentVersionType => text().withLength(max: 16).withDefault(const Constant('manual'))();
  TextColumn get currentVersionConfig => text().nullable()();
  TextColumn get notifyChannels => text().withDefault(const Constant('[]'))();
  TextColumn get latestVersion => text().withLength(max: 64).nullable()();
  DateTimeColumn get lastCheckedAt => dateTime().nullable()();
  DateTimeColumn get latestFoundAt => dateTime().nullable()();
  IntColumn get enabled => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class VersionHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get softwareId => integer()();
  TextColumn get version => text().withLength(max: 64)();
  DateTimeColumn get detectedAt => dateTime()();
  TextColumn get source => text().withLength(max: 255).nullable()();
}

class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get githubToken => text().nullable()();
  IntColumn get checkIntervalMinutes => integer().withDefault(const Constant(360))();
  TextColumn get notifyConfig => text().withDefault(const Constant('{}'))();

  @override
  @override
  Set<Column> get primaryKey => {id};
}
