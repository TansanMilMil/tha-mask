class AppConstants {
  AppConstants._();

  static const String appName = 'ThaMask';

  // 暗号化設定
  static const int pbkdf2Iterations = 600000;
  static const int saltLength = 32;
  static const int keyLength = 32; // AES-256
  static const int nonceLength = 12; // GCM nonce

  // S3設定
  static const String s3VaultKey = 'tha-mask-vault.enc';
  static const String s3MetadataKey = 'tha-mask-vault-metadata.json';

  // セキュリティ設定
  static const int clipboardClearSeconds = 30;
  static const int autoLockMinutes = 5;
  static const int maxLoginAttempts = 5;
  static const int lockoutMinutes = 5;

  // Vault
  static const int vaultVersion = 1;

  // カテゴリ
  static const List<String> defaultCategories = [
    'SNS',
    'メール',
    'ショッピング',
    '金融',
    '仕事',
    'ゲーム',
    'その他',
  ];
}
