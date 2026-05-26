class Software {
  final int id;
  final String name;
  final String? website;
  final String checkType;
  final String? currentVersion;
  final String? latestVersion;
  final DateTime? lastCheckedAt;
  final DateTime? latestFoundAt;
  final bool enabled;

  Software({
    required this.id,
    required this.name,
    this.website,
    required this.checkType,
    this.currentVersion,
    this.latestVersion,
    this.lastCheckedAt,
    this.latestFoundAt,
    this.enabled = true,
  });

  factory Software.fromJson(Map<String, dynamic> json) {
    return Software(
      id: json['id'] as int,
      name: json['name'] as String,
      website: json['website'] as String?,
      checkType: json['check_type'] as String,
      currentVersion: json['current_version'] as String?,
      latestVersion: json['latest_version'] as String?,
      lastCheckedAt: json['last_checked_at'] != null
          ? DateTime.tryParse(json['last_checked_at'] as String)
          : null,
      latestFoundAt: json['latest_found_at'] != null
          ? DateTime.tryParse(json['latest_found_at'] as String)
          : null,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  bool get isOutdated {
    if (currentVersion == null || latestVersion == null) return false;
    return currentVersion != latestVersion;
  }

  bool get isUntracked {
    return currentVersion == null || currentVersion!.isEmpty;
  }
}
