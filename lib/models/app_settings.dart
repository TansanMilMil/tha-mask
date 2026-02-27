import 'dart:convert';
import 'package:tha_mask/core/constants.dart';

class S3Config {
  final String accessKey;
  final String secretKey;
  final String bucket;
  final String region;
  final String endpoint;

  const S3Config({
    required this.accessKey,
    required this.secretKey,
    required this.bucket,
    required this.region,
    this.endpoint = '',
  });

  bool get isConfigured =>
      accessKey.isNotEmpty &&
      secretKey.isNotEmpty &&
      bucket.isNotEmpty &&
      region.isNotEmpty;

  String get effectiveEndpoint =>
      endpoint.isNotEmpty ? endpoint : 's3.$region.amazonaws.com';

  Map<String, dynamic> toJson() => {
        'accessKey': accessKey,
        'secretKey': secretKey,
        'bucket': bucket,
        'region': region,
        'endpoint': endpoint,
      };

  factory S3Config.fromJson(Map<String, dynamic> json) => S3Config(
        accessKey: json['accessKey'] as String? ?? '',
        secretKey: json['secretKey'] as String? ?? '',
        bucket: json['bucket'] as String? ?? '',
        region: json['region'] as String? ?? '',
        endpoint: json['endpoint'] as String? ?? '',
      );

  static const empty = S3Config(
    accessKey: '',
    secretKey: '',
    bucket: '',
    region: '',
  );
}

class AppSettings {
  final int autoLockMinutes;
  final int clipboardClearSeconds;

  const AppSettings({
    this.autoLockMinutes = AppConstants.autoLockMinutes,
    this.clipboardClearSeconds = AppConstants.clipboardClearSeconds,
  });

  AppSettings copyWith({
    int? autoLockMinutes,
    int? clipboardClearSeconds,
  }) {
    return AppSettings(
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      clipboardClearSeconds: clipboardClearSeconds ?? this.clipboardClearSeconds,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory AppSettings.fromJsonString(String jsonString) =>
      AppSettings.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  Map<String, dynamic> toJson() => {
        'autoLockMinutes': autoLockMinutes,
        'clipboardClearSeconds': clipboardClearSeconds,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        autoLockMinutes: json['autoLockMinutes'] as int? ?? AppConstants.autoLockMinutes,
        clipboardClearSeconds:
            json['clipboardClearSeconds'] as int? ?? AppConstants.clipboardClearSeconds,
      );
}
