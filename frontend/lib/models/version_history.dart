class VersionHistoryEntry {
  final int id;
  final String version;
  final DateTime detectedAt;
  final String? source;

  VersionHistoryEntry({
    required this.id,
    required this.version,
    required this.detectedAt,
    this.source,
  });

  factory VersionHistoryEntry.fromJson(Map<String, dynamic> json) {
    return VersionHistoryEntry(
      id: json['id'] as int,
      version: json['version'] as String,
      detectedAt: DateTime.parse(json['detected_at'] as String),
      source: json['source'] as String?,
    );
  }
}
