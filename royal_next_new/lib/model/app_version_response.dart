class AppVersionResponse {
  const AppVersionResponse({
    required this.androidAppVersion,
    required this.iosAppVersion,
    required this.androidAppUrl,
    required this.iosAppUrl,
    required this.appUpdateMessage,
  });

  final String androidAppVersion;
  final String iosAppVersion;
  final String androidAppUrl;
  final String iosAppUrl;
  final String appUpdateMessage;

  factory AppVersionResponse.fromJson(Map<String, dynamic> json) {
    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
            'Missing or invalid "$key" in app version response.');
      }
      return value.trim();
    }

    return AppVersionResponse(
      androidAppVersion: requiredString('androidAppVersion'),
      iosAppVersion: requiredString('iosAppVersion'),
      androidAppUrl: requiredString('androidAppUrl'),
      iosAppUrl: requiredString('iosAppUrl'),
      appUpdateMessage: json['appUpdateMessage'] is String &&
              (json['appUpdateMessage'] as String).trim().isNotEmpty
          ? (json['appUpdateMessage'] as String).trim()
          : 'A new version of Royal Touch is available.',
    );
  }
}
