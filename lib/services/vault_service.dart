import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:tha_mask/models/app_settings.dart';
import 'package:tha_mask/models/vault.dart';
import 'package:tha_mask/services/encryption_service.dart';
import 'package:tha_mask/services/s3_service.dart';
import 'package:tha_mask/services/secure_storage_service.dart';

class VaultService {
  final EncryptionService _encryption;
  final S3Service _s3;
  final SecureStorageService _storage;

  SecretKey? _currentKey;
  Vault? _currentVault;

  VaultService({
    required EncryptionService encryption,
    required S3Service s3,
    required SecureStorageService storage,
  })  : _encryption = encryption,
        _s3 = s3,
        _storage = storage;

  bool get isUnlocked => _currentKey != null && _currentVault != null;
  Vault? get currentVault => _currentVault;

  /// 初回セットアップ: Vaultの新規作成
  Future<void> createVault({
    required String masterPassword,
    required S3Config s3Config,
  }) async {
    // S3を設定
    _s3.configure(s3Config);

    // saltを生成
    final salt = await _encryption.generateSalt();

    // 鍵を導出
    final key = await _encryption.deriveKey(masterPassword, salt);

    // マスターパスワードのハッシュを保存
    final hash = await _encryption.hashMasterPassword(masterPassword, salt);
    await _storage.saveMasterPasswordHash(hash);
    await _storage.saveSalt(salt);
    await _storage.saveS3Config(s3Config);

    // 空のVaultを作成
    final vault = Vault.empty(salt: salt);
    _currentKey = key;
    _currentVault = vault;

    // S3に保存
    await _saveToS3(vault, key);

    // メタデータをS3に保存
    await _s3.uploadMetadata({'salt': salt, 'version': vault.version});

    // セットアップ完了
    await _storage.setSetupComplete();
  }

  /// Vaultのアンロック（ログイン）
  Future<bool> unlockVault(String masterPassword) async {
    final storedHash = await _storage.getMasterPasswordHash();
    final salt = await _storage.getSalt();
    if (storedHash == null || salt == null) return false;

    // パスワード検証
    final hash = await _encryption.hashMasterPassword(masterPassword, salt);
    if (hash != storedHash) return false;

    // S3設定を読み込み
    final s3Config = await _storage.getS3Config();
    if (!s3Config.isConfigured) return false;
    _s3.configure(s3Config);

    // 鍵を導出
    final key = await _encryption.deriveKey(masterPassword, salt);

    // S3からVaultをダウンロード
    final encryptedData = await _s3.downloadVault();
    if (encryptedData == null) {
      // S3にデータがない場合は空のVaultを作成
      final vault = Vault.empty(salt: salt);
      _currentKey = key;
      _currentVault = vault;
      return true;
    }

    // 復号
    final jsonString = await _encryption.decryptString(encryptedData, key);
    final vault = Vault.fromJsonString(jsonString);

    _currentKey = key;
    _currentVault = vault;
    return true;
  }

  /// Vaultを保存（暗号化してS3にアップロード）
  Future<void> saveVault(Vault vault) async {
    if (_currentKey == null) {
      throw StateError('Vaultがアンロックされていません');
    }
    _currentVault = vault;
    await _saveToS3(vault, _currentKey!);
  }

  /// Vaultをロック（メモリからクリア）
  void lockVault() {
    _currentKey = null;
    _currentVault = null;
  }

  /// マスターパスワードを変更する
  Future<void> changeMasterPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final salt = await _storage.getSalt();
    if (salt == null || _currentVault == null) {
      throw StateError('Vaultがアンロックされていません');
    }

    // 現在のパスワードを検証
    final currentHash = await _encryption.hashMasterPassword(currentPassword, salt);
    final storedHash = await _storage.getMasterPasswordHash();
    if (currentHash != storedHash) {
      throw ArgumentError('現在のマスターパスワードが正しくありません');
    }

    // 新しいsaltと鍵を生成
    final newSalt = await _encryption.generateSalt();
    final newKey = await _encryption.deriveKey(newPassword, newSalt);
    final newHash = await _encryption.hashMasterPassword(newPassword, newSalt);

    // Vaultを新しい鍵で再暗号化
    final updatedVault = Vault(
      services: _currentVault!.services,
      lastModified: DateTime.now().toUtc(),
      version: _currentVault!.version,
      salt: newSalt,
    );

    await _saveToS3(updatedVault, newKey);
    await _s3.uploadMetadata({'salt': newSalt, 'version': updatedVault.version});

    // ローカルストレージを更新
    await _storage.saveMasterPasswordHash(newHash);
    await _storage.saveSalt(newSalt);

    _currentKey = newKey;
    _currentVault = updatedVault;
  }

  /// 新しいデバイスでセットアップ（S3のメタデータからsaltを取得）
  Future<bool> setupFromExisting({
    required String masterPassword,
    required S3Config s3Config,
  }) async {
    _s3.configure(s3Config);

    // S3からメタデータを取得
    final metadata = await _s3.downloadMetadata();
    if (metadata == null) return false;

    final salt = metadata['salt'] as String?;
    if (salt == null) return false;

    // 鍵を導出
    final key = await _encryption.deriveKey(masterPassword, salt);

    // Vaultをダウンロードして復号を試みる
    final encryptedData = await _s3.downloadVault();
    if (encryptedData == null) return false;

    try {
      final jsonString = await _encryption.decryptString(encryptedData, key);
      final vault = Vault.fromJsonString(jsonString);

      // 成功したらローカルに保存
      final hash = await _encryption.hashMasterPassword(masterPassword, salt);
      await _storage.saveMasterPasswordHash(hash);
      await _storage.saveSalt(salt);
      await _storage.saveS3Config(s3Config);
      await _storage.setSetupComplete();

      _currentKey = key;
      _currentVault = vault;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveToS3(Vault vault, SecretKey key) async {
    final jsonString = vault.toJsonString();
    final encrypted = await _encryption.encryptString(jsonString, key);
    await _s3.uploadVault(Uint8List.fromList(encrypted));
  }
}
