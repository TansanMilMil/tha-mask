import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tha_mask/models/app_settings.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ストレージキー
  static const _keyMasterPasswordHash = 'master_password_hash';
  static const _keySalt = 'salt';
  static const _keyS3Config = 's3_config';
  static const _keyAppSettings = 'app_settings';
  static const _keyIsSetupComplete = 'is_setup_complete';

  // --- マスターパスワードハッシュ ---
  Future<void> saveMasterPasswordHash(String hash) async {
    await _storage.write(key: _keyMasterPasswordHash, value: hash);
  }

  Future<String?> getMasterPasswordHash() async {
    return _storage.read(key: _keyMasterPasswordHash);
  }

  // --- Salt ---
  Future<void> saveSalt(String saltBase64) async {
    await _storage.write(key: _keySalt, value: saltBase64);
  }

  Future<String?> getSalt() async {
    return _storage.read(key: _keySalt);
  }

  // --- S3設定 ---
  Future<void> saveS3Config(S3Config config) async {
    await _storage.write(key: _keyS3Config, value: jsonEncode(config.toJson()));
  }

  Future<S3Config> getS3Config() async {
    final json = await _storage.read(key: _keyS3Config);
    if (json == null) return S3Config.empty;
    return S3Config.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  // --- アプリ設定 ---
  Future<void> saveAppSettings(AppSettings settings) async {
    await _storage.write(key: _keyAppSettings, value: settings.toJsonString());
  }

  Future<AppSettings> getAppSettings() async {
    final json = await _storage.read(key: _keyAppSettings);
    if (json == null) return const AppSettings();
    return AppSettings.fromJsonString(json);
  }

  // --- セットアップ完了フラグ ---
  Future<void> setSetupComplete() async {
    await _storage.write(key: _keyIsSetupComplete, value: 'true');
  }

  Future<bool> isSetupComplete() async {
    final value = await _storage.read(key: _keyIsSetupComplete);
    return value == 'true';
  }

  // --- 全データ削除（リセット用）---
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
