// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SoftwareEntriesTable extends SoftwareEntries
    with TableInfo<$SoftwareEntriesTable, SoftwareEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoftwareEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 255),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _websiteMeta = const VerificationMeta(
    'website',
  );
  @override
  late final GeneratedColumn<String> website = GeneratedColumn<String>(
    'website',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 1024),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkTypeMeta = const VerificationMeta(
    'checkType',
  );
  @override
  late final GeneratedColumn<String> checkType = GeneratedColumn<String>(
    'check_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 32),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkConfigMeta = const VerificationMeta(
    'checkConfig',
  );
  @override
  late final GeneratedColumn<String> checkConfig = GeneratedColumn<String>(
    'check_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentVersionMeta = const VerificationMeta(
    'currentVersion',
  );
  @override
  late final GeneratedColumn<String> currentVersion = GeneratedColumn<String>(
    'current_version',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentVersionTypeMeta =
      const VerificationMeta('currentVersionType');
  @override
  late final GeneratedColumn<String> currentVersionType =
      GeneratedColumn<String>(
        'current_version_type',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 16),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('manual'),
      );
  static const VerificationMeta _currentVersionConfigMeta =
      const VerificationMeta('currentVersionConfig');
  @override
  late final GeneratedColumn<String> currentVersionConfig =
      GeneratedColumn<String>(
        'current_version_config',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notifyChannelsMeta = const VerificationMeta(
    'notifyChannels',
  );
  @override
  late final GeneratedColumn<String> notifyChannels = GeneratedColumn<String>(
    'notify_channels',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _latestVersionMeta = const VerificationMeta(
    'latestVersion',
  );
  @override
  late final GeneratedColumn<String> latestVersion = GeneratedColumn<String>(
    'latest_version',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCheckedAtMeta = const VerificationMeta(
    'lastCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCheckedAt =
      GeneratedColumn<DateTime>(
        'last_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latestFoundAtMeta = const VerificationMeta(
    'latestFoundAt',
  );
  @override
  late final GeneratedColumn<DateTime> latestFoundAt =
      GeneratedColumn<DateTime>(
        'latest_found_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<int> enabled = GeneratedColumn<int>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    website,
    checkType,
    checkConfig,
    currentVersion,
    currentVersionType,
    currentVersionConfig,
    notifyChannels,
    latestVersion,
    lastCheckedAt,
    latestFoundAt,
    enabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'software_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoftwareEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('website')) {
      context.handle(
        _websiteMeta,
        website.isAcceptableOrUnknown(data['website']!, _websiteMeta),
      );
    }
    if (data.containsKey('check_type')) {
      context.handle(
        _checkTypeMeta,
        checkType.isAcceptableOrUnknown(data['check_type']!, _checkTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_checkTypeMeta);
    }
    if (data.containsKey('check_config')) {
      context.handle(
        _checkConfigMeta,
        checkConfig.isAcceptableOrUnknown(
          data['check_config']!,
          _checkConfigMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkConfigMeta);
    }
    if (data.containsKey('current_version')) {
      context.handle(
        _currentVersionMeta,
        currentVersion.isAcceptableOrUnknown(
          data['current_version']!,
          _currentVersionMeta,
        ),
      );
    }
    if (data.containsKey('current_version_type')) {
      context.handle(
        _currentVersionTypeMeta,
        currentVersionType.isAcceptableOrUnknown(
          data['current_version_type']!,
          _currentVersionTypeMeta,
        ),
      );
    }
    if (data.containsKey('current_version_config')) {
      context.handle(
        _currentVersionConfigMeta,
        currentVersionConfig.isAcceptableOrUnknown(
          data['current_version_config']!,
          _currentVersionConfigMeta,
        ),
      );
    }
    if (data.containsKey('notify_channels')) {
      context.handle(
        _notifyChannelsMeta,
        notifyChannels.isAcceptableOrUnknown(
          data['notify_channels']!,
          _notifyChannelsMeta,
        ),
      );
    }
    if (data.containsKey('latest_version')) {
      context.handle(
        _latestVersionMeta,
        latestVersion.isAcceptableOrUnknown(
          data['latest_version']!,
          _latestVersionMeta,
        ),
      );
    }
    if (data.containsKey('last_checked_at')) {
      context.handle(
        _lastCheckedAtMeta,
        lastCheckedAt.isAcceptableOrUnknown(
          data['last_checked_at']!,
          _lastCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('latest_found_at')) {
      context.handle(
        _latestFoundAtMeta,
        latestFoundAt.isAcceptableOrUnknown(
          data['latest_found_at']!,
          _latestFoundAtMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoftwareEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoftwareEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      website: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website'],
      ),
      checkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_type'],
      )!,
      checkConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_config'],
      )!,
      currentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_version'],
      ),
      currentVersionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_version_type'],
      )!,
      currentVersionConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_version_config'],
      ),
      notifyChannels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_channels'],
      )!,
      latestVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_version'],
      ),
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checked_at'],
      ),
      latestFoundAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}latest_found_at'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SoftwareEntriesTable createAlias(String alias) {
    return $SoftwareEntriesTable(attachedDatabase, alias);
  }
}

class SoftwareEntry extends DataClass implements Insertable<SoftwareEntry> {
  final int id;
  final String name;
  final String? website;
  final String checkType;
  final String checkConfig;
  final String? currentVersion;
  final String currentVersionType;
  final String? currentVersionConfig;
  final String notifyChannels;
  final String? latestVersion;
  final DateTime? lastCheckedAt;
  final DateTime? latestFoundAt;
  final int enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SoftwareEntry({
    required this.id,
    required this.name,
    this.website,
    required this.checkType,
    required this.checkConfig,
    this.currentVersion,
    required this.currentVersionType,
    this.currentVersionConfig,
    required this.notifyChannels,
    this.latestVersion,
    this.lastCheckedAt,
    this.latestFoundAt,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || website != null) {
      map['website'] = Variable<String>(website);
    }
    map['check_type'] = Variable<String>(checkType);
    map['check_config'] = Variable<String>(checkConfig);
    if (!nullToAbsent || currentVersion != null) {
      map['current_version'] = Variable<String>(currentVersion);
    }
    map['current_version_type'] = Variable<String>(currentVersionType);
    if (!nullToAbsent || currentVersionConfig != null) {
      map['current_version_config'] = Variable<String>(currentVersionConfig);
    }
    map['notify_channels'] = Variable<String>(notifyChannels);
    if (!nullToAbsent || latestVersion != null) {
      map['latest_version'] = Variable<String>(latestVersion);
    }
    if (!nullToAbsent || lastCheckedAt != null) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt);
    }
    if (!nullToAbsent || latestFoundAt != null) {
      map['latest_found_at'] = Variable<DateTime>(latestFoundAt);
    }
    map['enabled'] = Variable<int>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SoftwareEntriesCompanion toCompanion(bool nullToAbsent) {
    return SoftwareEntriesCompanion(
      id: Value(id),
      name: Value(name),
      website: website == null && nullToAbsent
          ? const Value.absent()
          : Value(website),
      checkType: Value(checkType),
      checkConfig: Value(checkConfig),
      currentVersion: currentVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(currentVersion),
      currentVersionType: Value(currentVersionType),
      currentVersionConfig: currentVersionConfig == null && nullToAbsent
          ? const Value.absent()
          : Value(currentVersionConfig),
      notifyChannels: Value(notifyChannels),
      latestVersion: latestVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(latestVersion),
      lastCheckedAt: lastCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAt),
      latestFoundAt: latestFoundAt == null && nullToAbsent
          ? const Value.absent()
          : Value(latestFoundAt),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SoftwareEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoftwareEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      website: serializer.fromJson<String?>(json['website']),
      checkType: serializer.fromJson<String>(json['checkType']),
      checkConfig: serializer.fromJson<String>(json['checkConfig']),
      currentVersion: serializer.fromJson<String?>(json['currentVersion']),
      currentVersionType: serializer.fromJson<String>(
        json['currentVersionType'],
      ),
      currentVersionConfig: serializer.fromJson<String?>(
        json['currentVersionConfig'],
      ),
      notifyChannels: serializer.fromJson<String>(json['notifyChannels']),
      latestVersion: serializer.fromJson<String?>(json['latestVersion']),
      lastCheckedAt: serializer.fromJson<DateTime?>(json['lastCheckedAt']),
      latestFoundAt: serializer.fromJson<DateTime?>(json['latestFoundAt']),
      enabled: serializer.fromJson<int>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'website': serializer.toJson<String?>(website),
      'checkType': serializer.toJson<String>(checkType),
      'checkConfig': serializer.toJson<String>(checkConfig),
      'currentVersion': serializer.toJson<String?>(currentVersion),
      'currentVersionType': serializer.toJson<String>(currentVersionType),
      'currentVersionConfig': serializer.toJson<String?>(currentVersionConfig),
      'notifyChannels': serializer.toJson<String>(notifyChannels),
      'latestVersion': serializer.toJson<String?>(latestVersion),
      'lastCheckedAt': serializer.toJson<DateTime?>(lastCheckedAt),
      'latestFoundAt': serializer.toJson<DateTime?>(latestFoundAt),
      'enabled': serializer.toJson<int>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SoftwareEntry copyWith({
    int? id,
    String? name,
    Value<String?> website = const Value.absent(),
    String? checkType,
    String? checkConfig,
    Value<String?> currentVersion = const Value.absent(),
    String? currentVersionType,
    Value<String?> currentVersionConfig = const Value.absent(),
    String? notifyChannels,
    Value<String?> latestVersion = const Value.absent(),
    Value<DateTime?> lastCheckedAt = const Value.absent(),
    Value<DateTime?> latestFoundAt = const Value.absent(),
    int? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SoftwareEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    website: website.present ? website.value : this.website,
    checkType: checkType ?? this.checkType,
    checkConfig: checkConfig ?? this.checkConfig,
    currentVersion: currentVersion.present
        ? currentVersion.value
        : this.currentVersion,
    currentVersionType: currentVersionType ?? this.currentVersionType,
    currentVersionConfig: currentVersionConfig.present
        ? currentVersionConfig.value
        : this.currentVersionConfig,
    notifyChannels: notifyChannels ?? this.notifyChannels,
    latestVersion: latestVersion.present
        ? latestVersion.value
        : this.latestVersion,
    lastCheckedAt: lastCheckedAt.present
        ? lastCheckedAt.value
        : this.lastCheckedAt,
    latestFoundAt: latestFoundAt.present
        ? latestFoundAt.value
        : this.latestFoundAt,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SoftwareEntry copyWithCompanion(SoftwareEntriesCompanion data) {
    return SoftwareEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      website: data.website.present ? data.website.value : this.website,
      checkType: data.checkType.present ? data.checkType.value : this.checkType,
      checkConfig: data.checkConfig.present
          ? data.checkConfig.value
          : this.checkConfig,
      currentVersion: data.currentVersion.present
          ? data.currentVersion.value
          : this.currentVersion,
      currentVersionType: data.currentVersionType.present
          ? data.currentVersionType.value
          : this.currentVersionType,
      currentVersionConfig: data.currentVersionConfig.present
          ? data.currentVersionConfig.value
          : this.currentVersionConfig,
      notifyChannels: data.notifyChannels.present
          ? data.notifyChannels.value
          : this.notifyChannels,
      latestVersion: data.latestVersion.present
          ? data.latestVersion.value
          : this.latestVersion,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      latestFoundAt: data.latestFoundAt.present
          ? data.latestFoundAt.value
          : this.latestFoundAt,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoftwareEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('website: $website, ')
          ..write('checkType: $checkType, ')
          ..write('checkConfig: $checkConfig, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('currentVersionType: $currentVersionType, ')
          ..write('currentVersionConfig: $currentVersionConfig, ')
          ..write('notifyChannels: $notifyChannels, ')
          ..write('latestVersion: $latestVersion, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('latestFoundAt: $latestFoundAt, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    website,
    checkType,
    checkConfig,
    currentVersion,
    currentVersionType,
    currentVersionConfig,
    notifyChannels,
    latestVersion,
    lastCheckedAt,
    latestFoundAt,
    enabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoftwareEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.website == this.website &&
          other.checkType == this.checkType &&
          other.checkConfig == this.checkConfig &&
          other.currentVersion == this.currentVersion &&
          other.currentVersionType == this.currentVersionType &&
          other.currentVersionConfig == this.currentVersionConfig &&
          other.notifyChannels == this.notifyChannels &&
          other.latestVersion == this.latestVersion &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.latestFoundAt == this.latestFoundAt &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SoftwareEntriesCompanion extends UpdateCompanion<SoftwareEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> website;
  final Value<String> checkType;
  final Value<String> checkConfig;
  final Value<String?> currentVersion;
  final Value<String> currentVersionType;
  final Value<String?> currentVersionConfig;
  final Value<String> notifyChannels;
  final Value<String?> latestVersion;
  final Value<DateTime?> lastCheckedAt;
  final Value<DateTime?> latestFoundAt;
  final Value<int> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SoftwareEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.website = const Value.absent(),
    this.checkType = const Value.absent(),
    this.checkConfig = const Value.absent(),
    this.currentVersion = const Value.absent(),
    this.currentVersionType = const Value.absent(),
    this.currentVersionConfig = const Value.absent(),
    this.notifyChannels = const Value.absent(),
    this.latestVersion = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.latestFoundAt = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SoftwareEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.website = const Value.absent(),
    required String checkType,
    required String checkConfig,
    this.currentVersion = const Value.absent(),
    this.currentVersionType = const Value.absent(),
    this.currentVersionConfig = const Value.absent(),
    this.notifyChannels = const Value.absent(),
    this.latestVersion = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.latestFoundAt = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       checkType = Value(checkType),
       checkConfig = Value(checkConfig),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SoftwareEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? website,
    Expression<String>? checkType,
    Expression<String>? checkConfig,
    Expression<String>? currentVersion,
    Expression<String>? currentVersionType,
    Expression<String>? currentVersionConfig,
    Expression<String>? notifyChannels,
    Expression<String>? latestVersion,
    Expression<DateTime>? lastCheckedAt,
    Expression<DateTime>? latestFoundAt,
    Expression<int>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (website != null) 'website': website,
      if (checkType != null) 'check_type': checkType,
      if (checkConfig != null) 'check_config': checkConfig,
      if (currentVersion != null) 'current_version': currentVersion,
      if (currentVersionType != null)
        'current_version_type': currentVersionType,
      if (currentVersionConfig != null)
        'current_version_config': currentVersionConfig,
      if (notifyChannels != null) 'notify_channels': notifyChannels,
      if (latestVersion != null) 'latest_version': latestVersion,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (latestFoundAt != null) 'latest_found_at': latestFoundAt,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SoftwareEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? website,
    Value<String>? checkType,
    Value<String>? checkConfig,
    Value<String?>? currentVersion,
    Value<String>? currentVersionType,
    Value<String?>? currentVersionConfig,
    Value<String>? notifyChannels,
    Value<String?>? latestVersion,
    Value<DateTime?>? lastCheckedAt,
    Value<DateTime?>? latestFoundAt,
    Value<int>? enabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SoftwareEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      website: website ?? this.website,
      checkType: checkType ?? this.checkType,
      checkConfig: checkConfig ?? this.checkConfig,
      currentVersion: currentVersion ?? this.currentVersion,
      currentVersionType: currentVersionType ?? this.currentVersionType,
      currentVersionConfig: currentVersionConfig ?? this.currentVersionConfig,
      notifyChannels: notifyChannels ?? this.notifyChannels,
      latestVersion: latestVersion ?? this.latestVersion,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      latestFoundAt: latestFoundAt ?? this.latestFoundAt,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (checkType.present) {
      map['check_type'] = Variable<String>(checkType.value);
    }
    if (checkConfig.present) {
      map['check_config'] = Variable<String>(checkConfig.value);
    }
    if (currentVersion.present) {
      map['current_version'] = Variable<String>(currentVersion.value);
    }
    if (currentVersionType.present) {
      map['current_version_type'] = Variable<String>(currentVersionType.value);
    }
    if (currentVersionConfig.present) {
      map['current_version_config'] = Variable<String>(
        currentVersionConfig.value,
      );
    }
    if (notifyChannels.present) {
      map['notify_channels'] = Variable<String>(notifyChannels.value);
    }
    if (latestVersion.present) {
      map['latest_version'] = Variable<String>(latestVersion.value);
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt.value);
    }
    if (latestFoundAt.present) {
      map['latest_found_at'] = Variable<DateTime>(latestFoundAt.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoftwareEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('website: $website, ')
          ..write('checkType: $checkType, ')
          ..write('checkConfig: $checkConfig, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('currentVersionType: $currentVersionType, ')
          ..write('currentVersionConfig: $currentVersionConfig, ')
          ..write('notifyChannels: $notifyChannels, ')
          ..write('latestVersion: $latestVersion, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('latestFoundAt: $latestFoundAt, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $VersionHistoryTable extends VersionHistory
    with TableInfo<$VersionHistoryTable, VersionHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VersionHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _softwareIdMeta = const VerificationMeta(
    'softwareId',
  );
  @override
  late final GeneratedColumn<int> softwareId = GeneratedColumn<int>(
    'software_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 255),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    softwareId,
    version,
    detectedAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'version_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<VersionHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('software_id')) {
      context.handle(
        _softwareIdMeta,
        softwareId.isAcceptableOrUnknown(data['software_id']!, _softwareIdMeta),
      );
    } else if (isInserting) {
      context.missing(_softwareIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VersionHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VersionHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      softwareId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}software_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $VersionHistoryTable createAlias(String alias) {
    return $VersionHistoryTable(attachedDatabase, alias);
  }
}

class VersionHistoryData extends DataClass
    implements Insertable<VersionHistoryData> {
  final int id;
  final int softwareId;
  final String version;
  final DateTime detectedAt;
  final String? source;
  const VersionHistoryData({
    required this.id,
    required this.softwareId,
    required this.version,
    required this.detectedAt,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['software_id'] = Variable<int>(softwareId);
    map['version'] = Variable<String>(version);
    map['detected_at'] = Variable<DateTime>(detectedAt);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  VersionHistoryCompanion toCompanion(bool nullToAbsent) {
    return VersionHistoryCompanion(
      id: Value(id),
      softwareId: Value(softwareId),
      version: Value(version),
      detectedAt: Value(detectedAt),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory VersionHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VersionHistoryData(
      id: serializer.fromJson<int>(json['id']),
      softwareId: serializer.fromJson<int>(json['softwareId']),
      version: serializer.fromJson<String>(json['version']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'softwareId': serializer.toJson<int>(softwareId),
      'version': serializer.toJson<String>(version),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'source': serializer.toJson<String?>(source),
    };
  }

  VersionHistoryData copyWith({
    int? id,
    int? softwareId,
    String? version,
    DateTime? detectedAt,
    Value<String?> source = const Value.absent(),
  }) => VersionHistoryData(
    id: id ?? this.id,
    softwareId: softwareId ?? this.softwareId,
    version: version ?? this.version,
    detectedAt: detectedAt ?? this.detectedAt,
    source: source.present ? source.value : this.source,
  );
  VersionHistoryData copyWithCompanion(VersionHistoryCompanion data) {
    return VersionHistoryData(
      id: data.id.present ? data.id.value : this.id,
      softwareId: data.softwareId.present
          ? data.softwareId.value
          : this.softwareId,
      version: data.version.present ? data.version.value : this.version,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VersionHistoryData(')
          ..write('id: $id, ')
          ..write('softwareId: $softwareId, ')
          ..write('version: $version, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, softwareId, version, detectedAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VersionHistoryData &&
          other.id == this.id &&
          other.softwareId == this.softwareId &&
          other.version == this.version &&
          other.detectedAt == this.detectedAt &&
          other.source == this.source);
}

class VersionHistoryCompanion extends UpdateCompanion<VersionHistoryData> {
  final Value<int> id;
  final Value<int> softwareId;
  final Value<String> version;
  final Value<DateTime> detectedAt;
  final Value<String?> source;
  const VersionHistoryCompanion({
    this.id = const Value.absent(),
    this.softwareId = const Value.absent(),
    this.version = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.source = const Value.absent(),
  });
  VersionHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int softwareId,
    required String version,
    required DateTime detectedAt,
    this.source = const Value.absent(),
  }) : softwareId = Value(softwareId),
       version = Value(version),
       detectedAt = Value(detectedAt);
  static Insertable<VersionHistoryData> custom({
    Expression<int>? id,
    Expression<int>? softwareId,
    Expression<String>? version,
    Expression<DateTime>? detectedAt,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (softwareId != null) 'software_id': softwareId,
      if (version != null) 'version': version,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (source != null) 'source': source,
    });
  }

  VersionHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? softwareId,
    Value<String>? version,
    Value<DateTime>? detectedAt,
    Value<String?>? source,
  }) {
    return VersionHistoryCompanion(
      id: id ?? this.id,
      softwareId: softwareId ?? this.softwareId,
      version: version ?? this.version,
      detectedAt: detectedAt ?? this.detectedAt,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (softwareId.present) {
      map['software_id'] = Variable<int>(softwareId.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersionHistoryCompanion(')
          ..write('id: $id, ')
          ..write('softwareId: $softwareId, ')
          ..write('version: $version, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _githubTokenMeta = const VerificationMeta(
    'githubToken',
  );
  @override
  late final GeneratedColumn<String> githubToken = GeneratedColumn<String>(
    'github_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkIntervalMinutesMeta =
      const VerificationMeta('checkIntervalMinutes');
  @override
  late final GeneratedColumn<int> checkIntervalMinutes = GeneratedColumn<int>(
    'check_interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(360),
  );
  static const VerificationMeta _notifyConfigMeta = const VerificationMeta(
    'notifyConfig',
  );
  @override
  late final GeneratedColumn<String> notifyConfig = GeneratedColumn<String>(
    'notify_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    githubToken,
    checkIntervalMinutes,
    notifyConfig,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('github_token')) {
      context.handle(
        _githubTokenMeta,
        githubToken.isAcceptableOrUnknown(
          data['github_token']!,
          _githubTokenMeta,
        ),
      );
    }
    if (data.containsKey('check_interval_minutes')) {
      context.handle(
        _checkIntervalMinutesMeta,
        checkIntervalMinutes.isAcceptableOrUnknown(
          data['check_interval_minutes']!,
          _checkIntervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('notify_config')) {
      context.handle(
        _notifyConfigMeta,
        notifyConfig.isAcceptableOrUnknown(
          data['notify_config']!,
          _notifyConfigMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      githubToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}github_token'],
      ),
      checkIntervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_interval_minutes'],
      )!,
      notifyConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_config'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final int id;
  final String? githubToken;
  final int checkIntervalMinutes;
  final String notifyConfig;
  const Setting({
    required this.id,
    this.githubToken,
    required this.checkIntervalMinutes,
    required this.notifyConfig,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || githubToken != null) {
      map['github_token'] = Variable<String>(githubToken);
    }
    map['check_interval_minutes'] = Variable<int>(checkIntervalMinutes);
    map['notify_config'] = Variable<String>(notifyConfig);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      githubToken: githubToken == null && nullToAbsent
          ? const Value.absent()
          : Value(githubToken),
      checkIntervalMinutes: Value(checkIntervalMinutes),
      notifyConfig: Value(notifyConfig),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<int>(json['id']),
      githubToken: serializer.fromJson<String?>(json['githubToken']),
      checkIntervalMinutes: serializer.fromJson<int>(
        json['checkIntervalMinutes'],
      ),
      notifyConfig: serializer.fromJson<String>(json['notifyConfig']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'githubToken': serializer.toJson<String?>(githubToken),
      'checkIntervalMinutes': serializer.toJson<int>(checkIntervalMinutes),
      'notifyConfig': serializer.toJson<String>(notifyConfig),
    };
  }

  Setting copyWith({
    int? id,
    Value<String?> githubToken = const Value.absent(),
    int? checkIntervalMinutes,
    String? notifyConfig,
  }) => Setting(
    id: id ?? this.id,
    githubToken: githubToken.present ? githubToken.value : this.githubToken,
    checkIntervalMinutes: checkIntervalMinutes ?? this.checkIntervalMinutes,
    notifyConfig: notifyConfig ?? this.notifyConfig,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      githubToken: data.githubToken.present
          ? data.githubToken.value
          : this.githubToken,
      checkIntervalMinutes: data.checkIntervalMinutes.present
          ? data.checkIntervalMinutes.value
          : this.checkIntervalMinutes,
      notifyConfig: data.notifyConfig.present
          ? data.notifyConfig.value
          : this.notifyConfig,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('githubToken: $githubToken, ')
          ..write('checkIntervalMinutes: $checkIntervalMinutes, ')
          ..write('notifyConfig: $notifyConfig')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, githubToken, checkIntervalMinutes, notifyConfig);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.githubToken == this.githubToken &&
          other.checkIntervalMinutes == this.checkIntervalMinutes &&
          other.notifyConfig == this.notifyConfig);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<int> id;
  final Value<String?> githubToken;
  final Value<int> checkIntervalMinutes;
  final Value<String> notifyConfig;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.githubToken = const Value.absent(),
    this.checkIntervalMinutes = const Value.absent(),
    this.notifyConfig = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.githubToken = const Value.absent(),
    this.checkIntervalMinutes = const Value.absent(),
    this.notifyConfig = const Value.absent(),
  });
  static Insertable<Setting> custom({
    Expression<int>? id,
    Expression<String>? githubToken,
    Expression<int>? checkIntervalMinutes,
    Expression<String>? notifyConfig,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (githubToken != null) 'github_token': githubToken,
      if (checkIntervalMinutes != null)
        'check_interval_minutes': checkIntervalMinutes,
      if (notifyConfig != null) 'notify_config': notifyConfig,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<String?>? githubToken,
    Value<int>? checkIntervalMinutes,
    Value<String>? notifyConfig,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      githubToken: githubToken ?? this.githubToken,
      checkIntervalMinutes: checkIntervalMinutes ?? this.checkIntervalMinutes,
      notifyConfig: notifyConfig ?? this.notifyConfig,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (githubToken.present) {
      map['github_token'] = Variable<String>(githubToken.value);
    }
    if (checkIntervalMinutes.present) {
      map['check_interval_minutes'] = Variable<int>(checkIntervalMinutes.value);
    }
    if (notifyConfig.present) {
      map['notify_config'] = Variable<String>(notifyConfig.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('githubToken: $githubToken, ')
          ..write('checkIntervalMinutes: $checkIntervalMinutes, ')
          ..write('notifyConfig: $notifyConfig')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SoftwareEntriesTable softwareEntries = $SoftwareEntriesTable(
    this,
  );
  late final $VersionHistoryTable versionHistory = $VersionHistoryTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    softwareEntries,
    versionHistory,
    settings,
  ];
}

typedef $$SoftwareEntriesTableCreateCompanionBuilder =
    SoftwareEntriesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> website,
      required String checkType,
      required String checkConfig,
      Value<String?> currentVersion,
      Value<String> currentVersionType,
      Value<String?> currentVersionConfig,
      Value<String> notifyChannels,
      Value<String?> latestVersion,
      Value<DateTime?> lastCheckedAt,
      Value<DateTime?> latestFoundAt,
      Value<int> enabled,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$SoftwareEntriesTableUpdateCompanionBuilder =
    SoftwareEntriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> website,
      Value<String> checkType,
      Value<String> checkConfig,
      Value<String?> currentVersion,
      Value<String> currentVersionType,
      Value<String?> currentVersionConfig,
      Value<String> notifyChannels,
      Value<String?> latestVersion,
      Value<DateTime?> lastCheckedAt,
      Value<DateTime?> latestFoundAt,
      Value<int> enabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$SoftwareEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SoftwareEntriesTable> {
  $$SoftwareEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkType => $composableBuilder(
    column: $table.checkType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkConfig => $composableBuilder(
    column: $table.checkConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentVersionType => $composableBuilder(
    column: $table.currentVersionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentVersionConfig => $composableBuilder(
    column: $table.currentVersionConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyChannels => $composableBuilder(
    column: $table.notifyChannels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get latestFoundAt => $composableBuilder(
    column: $table.latestFoundAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SoftwareEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SoftwareEntriesTable> {
  $$SoftwareEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkType => $composableBuilder(
    column: $table.checkType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkConfig => $composableBuilder(
    column: $table.checkConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentVersionType => $composableBuilder(
    column: $table.currentVersionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentVersionConfig => $composableBuilder(
    column: $table.currentVersionConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyChannels => $composableBuilder(
    column: $table.notifyChannels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get latestFoundAt => $composableBuilder(
    column: $table.latestFoundAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SoftwareEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoftwareEntriesTable> {
  $$SoftwareEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get website =>
      $composableBuilder(column: $table.website, builder: (column) => column);

  GeneratedColumn<String> get checkType =>
      $composableBuilder(column: $table.checkType, builder: (column) => column);

  GeneratedColumn<String> get checkConfig => $composableBuilder(
    column: $table.checkConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentVersionType => $composableBuilder(
    column: $table.currentVersionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentVersionConfig => $composableBuilder(
    column: $table.currentVersionConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notifyChannels => $composableBuilder(
    column: $table.notifyChannels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestVersion => $composableBuilder(
    column: $table.latestVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get latestFoundAt => $composableBuilder(
    column: $table.latestFoundAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SoftwareEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoftwareEntriesTable,
          SoftwareEntry,
          $$SoftwareEntriesTableFilterComposer,
          $$SoftwareEntriesTableOrderingComposer,
          $$SoftwareEntriesTableAnnotationComposer,
          $$SoftwareEntriesTableCreateCompanionBuilder,
          $$SoftwareEntriesTableUpdateCompanionBuilder,
          (
            SoftwareEntry,
            BaseReferences<_$AppDatabase, $SoftwareEntriesTable, SoftwareEntry>,
          ),
          SoftwareEntry,
          PrefetchHooks Function()
        > {
  $$SoftwareEntriesTableTableManager(
    _$AppDatabase db,
    $SoftwareEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoftwareEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoftwareEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoftwareEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> website = const Value.absent(),
                Value<String> checkType = const Value.absent(),
                Value<String> checkConfig = const Value.absent(),
                Value<String?> currentVersion = const Value.absent(),
                Value<String> currentVersionType = const Value.absent(),
                Value<String?> currentVersionConfig = const Value.absent(),
                Value<String> notifyChannels = const Value.absent(),
                Value<String?> latestVersion = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> latestFoundAt = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SoftwareEntriesCompanion(
                id: id,
                name: name,
                website: website,
                checkType: checkType,
                checkConfig: checkConfig,
                currentVersion: currentVersion,
                currentVersionType: currentVersionType,
                currentVersionConfig: currentVersionConfig,
                notifyChannels: notifyChannels,
                latestVersion: latestVersion,
                lastCheckedAt: lastCheckedAt,
                latestFoundAt: latestFoundAt,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> website = const Value.absent(),
                required String checkType,
                required String checkConfig,
                Value<String?> currentVersion = const Value.absent(),
                Value<String> currentVersionType = const Value.absent(),
                Value<String?> currentVersionConfig = const Value.absent(),
                Value<String> notifyChannels = const Value.absent(),
                Value<String?> latestVersion = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> latestFoundAt = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => SoftwareEntriesCompanion.insert(
                id: id,
                name: name,
                website: website,
                checkType: checkType,
                checkConfig: checkConfig,
                currentVersion: currentVersion,
                currentVersionType: currentVersionType,
                currentVersionConfig: currentVersionConfig,
                notifyChannels: notifyChannels,
                latestVersion: latestVersion,
                lastCheckedAt: lastCheckedAt,
                latestFoundAt: latestFoundAt,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SoftwareEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoftwareEntriesTable,
      SoftwareEntry,
      $$SoftwareEntriesTableFilterComposer,
      $$SoftwareEntriesTableOrderingComposer,
      $$SoftwareEntriesTableAnnotationComposer,
      $$SoftwareEntriesTableCreateCompanionBuilder,
      $$SoftwareEntriesTableUpdateCompanionBuilder,
      (
        SoftwareEntry,
        BaseReferences<_$AppDatabase, $SoftwareEntriesTable, SoftwareEntry>,
      ),
      SoftwareEntry,
      PrefetchHooks Function()
    >;
typedef $$VersionHistoryTableCreateCompanionBuilder =
    VersionHistoryCompanion Function({
      Value<int> id,
      required int softwareId,
      required String version,
      required DateTime detectedAt,
      Value<String?> source,
    });
typedef $$VersionHistoryTableUpdateCompanionBuilder =
    VersionHistoryCompanion Function({
      Value<int> id,
      Value<int> softwareId,
      Value<String> version,
      Value<DateTime> detectedAt,
      Value<String?> source,
    });

class $$VersionHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $VersionHistoryTable> {
  $$VersionHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VersionHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $VersionHistoryTable> {
  $$VersionHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VersionHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $VersionHistoryTable> {
  $$VersionHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get softwareId => $composableBuilder(
    column: $table.softwareId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$VersionHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VersionHistoryTable,
          VersionHistoryData,
          $$VersionHistoryTableFilterComposer,
          $$VersionHistoryTableOrderingComposer,
          $$VersionHistoryTableAnnotationComposer,
          $$VersionHistoryTableCreateCompanionBuilder,
          $$VersionHistoryTableUpdateCompanionBuilder,
          (
            VersionHistoryData,
            BaseReferences<
              _$AppDatabase,
              $VersionHistoryTable,
              VersionHistoryData
            >,
          ),
          VersionHistoryData,
          PrefetchHooks Function()
        > {
  $$VersionHistoryTableTableManager(
    _$AppDatabase db,
    $VersionHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VersionHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VersionHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VersionHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> softwareId = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<String?> source = const Value.absent(),
              }) => VersionHistoryCompanion(
                id: id,
                softwareId: softwareId,
                version: version,
                detectedAt: detectedAt,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int softwareId,
                required String version,
                required DateTime detectedAt,
                Value<String?> source = const Value.absent(),
              }) => VersionHistoryCompanion.insert(
                id: id,
                softwareId: softwareId,
                version: version,
                detectedAt: detectedAt,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VersionHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VersionHistoryTable,
      VersionHistoryData,
      $$VersionHistoryTableFilterComposer,
      $$VersionHistoryTableOrderingComposer,
      $$VersionHistoryTableAnnotationComposer,
      $$VersionHistoryTableCreateCompanionBuilder,
      $$VersionHistoryTableUpdateCompanionBuilder,
      (
        VersionHistoryData,
        BaseReferences<_$AppDatabase, $VersionHistoryTable, VersionHistoryData>,
      ),
      VersionHistoryData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<String?> githubToken,
      Value<int> checkIntervalMinutes,
      Value<String> notifyConfig,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<String?> githubToken,
      Value<int> checkIntervalMinutes,
      Value<String> notifyConfig,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get githubToken => $composableBuilder(
    column: $table.githubToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkIntervalMinutes => $composableBuilder(
    column: $table.checkIntervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyConfig => $composableBuilder(
    column: $table.notifyConfig,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get githubToken => $composableBuilder(
    column: $table.githubToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkIntervalMinutes => $composableBuilder(
    column: $table.checkIntervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyConfig => $composableBuilder(
    column: $table.notifyConfig,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get githubToken => $composableBuilder(
    column: $table.githubToken,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkIntervalMinutes => $composableBuilder(
    column: $table.checkIntervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notifyConfig => $composableBuilder(
    column: $table.notifyConfig,
    builder: (column) => column,
  );
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> githubToken = const Value.absent(),
                Value<int> checkIntervalMinutes = const Value.absent(),
                Value<String> notifyConfig = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                githubToken: githubToken,
                checkIntervalMinutes: checkIntervalMinutes,
                notifyConfig: notifyConfig,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> githubToken = const Value.absent(),
                Value<int> checkIntervalMinutes = const Value.absent(),
                Value<String> notifyConfig = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                githubToken: githubToken,
                checkIntervalMinutes: checkIntervalMinutes,
                notifyConfig: notifyConfig,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SoftwareEntriesTableTableManager get softwareEntries =>
      $$SoftwareEntriesTableTableManager(_db, _db.softwareEntries);
  $$VersionHistoryTableTableManager get versionHistory =>
      $$VersionHistoryTableTableManager(_db, _db.versionHistory);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
