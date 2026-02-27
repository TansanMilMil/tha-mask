import 'dart:convert';
import 'dart:typed_data';
import 'package:minio_new/minio.dart';
import 'package:tha_mask/core/constants.dart';
import 'package:tha_mask/models/app_settings.dart';

class S3Service {
  Minio? _minio;
  S3Config? _config;

  bool get isConfigured => _minio != null && _config != null;

  /// S3クライアントを設定する
  void configure(S3Config config) {
    _config = config;
    _minio = Minio(
      endPoint: config.effectiveEndpoint,
      accessKey: config.accessKey,
      secretKey: config.secretKey,
      region: config.region,
      useSSL: true,
    );
  }

  /// 接続テスト（バケットの存在確認）
  Future<bool> testConnection() async {
    if (_minio == null || _config == null) return false;
    try {
      await _minio!.bucketExists(_config!.bucket);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 暗号化済みVaultデータをS3にアップロードする
  Future<void> uploadVault(Uint8List encryptedData) async {
    _ensureConfigured();
    final stream = Stream<Uint8List>.value(encryptedData);
    await _minio!.putObject(
      _config!.bucket,
      AppConstants.s3VaultKey,
      stream,
      size: encryptedData.length,
    );
  }

  /// S3から暗号化済みVaultデータをダウンロードする
  Future<Uint8List?> downloadVault() async {
    _ensureConfigured();
    try {
      final stream = await _minio!.getObject(
        _config!.bucket,
        AppConstants.s3VaultKey,
      );
      final builder = BytesBuilder();
      await for (final chunk in stream) {
        builder.add(chunk);
      }
      return builder.toBytes();
    } on MinioError {
      return null;
    }
  }

  /// メタデータ（salt等）をS3にアップロードする
  Future<void> uploadMetadata(Map<String, dynamic> metadata) async {
    _ensureConfigured();
    final json = utf8.encode(jsonEncode(metadata));
    final stream = Stream<Uint8List>.value(Uint8List.fromList(json));
    await _minio!.putObject(
      _config!.bucket,
      AppConstants.s3MetadataKey,
      stream,
      size: json.length,
    );
  }

  /// S3からメタデータをダウンロードする
  Future<Map<String, dynamic>?> downloadMetadata() async {
    _ensureConfigured();
    try {
      final stream = await _minio!.getObject(
        _config!.bucket,
        AppConstants.s3MetadataKey,
      );
      final builder = BytesBuilder();
      await for (final chunk in stream) {
        builder.add(chunk);
      }
      final json = utf8.decode(builder.toBytes());
      return jsonDecode(json) as Map<String, dynamic>;
    } on MinioError {
      return null;
    }
  }

  /// Vaultファイルが存在するかチェックする
  Future<bool> vaultExists() async {
    _ensureConfigured();
    try {
      await _minio!.statObject(_config!.bucket, AppConstants.s3VaultKey);
      return true;
    } on MinioError {
      return false;
    }
  }

  void _ensureConfigured() {
    if (_minio == null || _config == null) {
      throw StateError('S3が設定されていません。先にconfigure()を呼び出してください。');
    }
  }
}
