class AppSettings {
  final String? githubToken;
  final int checkIntervalMinutes;
  final Map<String, dynamic> notifyConfig;

  AppSettings({
    this.githubToken,
    this.checkIntervalMinutes = 360,
    this.notifyConfig = const {},
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      githubToken: json['github_token'] as String?,
      checkIntervalMinutes: json['check_interval_minutes'] as int? ?? 360,
      notifyConfig: json['notify_config'] as Map<String, dynamic>? ?? {},
    );
  }
}
