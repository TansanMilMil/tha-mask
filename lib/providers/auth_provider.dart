import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tha_mask/models/app_settings.dart';
import 'package:tha_mask/services/encryption_service.dart';
import 'package:tha_mask/services/s3_service.dart';
import 'package:tha_mask/services/secure_storage_service.dart';
import 'package:tha_mask/services/vault_service.dart';

// サービスのプロバイダ
final encryptionServiceProvider = Provider((_) => EncryptionService());
final s3ServiceProvider = Provider((_) => S3Service());
final secureStorageServiceProvider = Provider((_) => SecureStorageService());

final vaultServiceProvider = Provider((ref) {
  return VaultService(
    encryption: ref.read(encryptionServiceProvider),
    s3: ref.read(s3ServiceProvider),
    storage: ref.read(secureStorageServiceProvider),
  );
});

// 認証状態
enum AuthStatus {
  unknown,    // 初期状態（チェック中）
  needsSetup, // 初回セットアップが必要
  locked,     // ロック中（パスワード入力待ち）
  unlocked,   // アンロック済み
  loading,    // 処理中
  error,      // エラー
}

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final int failedAttempts;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.errorMessage,
    this.failedAttempts = 0,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    int? failedAttempts,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      failedAttempts: failedAttempts ?? this.failedAttempts,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final VaultService _vaultService;
  final SecureStorageService _storage;

  AuthNotifier(this._vaultService, this._storage) : super(const AuthState()) {
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    final isSetup = await _storage.isSetupComplete();
    if (isSetup) {
      state = state.copyWith(status: AuthStatus.locked);
    } else {
      state = state.copyWith(status: AuthStatus.needsSetup);
    }
  }

  /// 初回セットアップ
  Future<bool> setup({
    required String masterPassword,
    required S3Config s3Config,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      await _vaultService.createVault(
        masterPassword: masterPassword,
        s3Config: s3Config,
      );
      state = state.copyWith(status: AuthStatus.unlocked);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.needsSetup,
        errorMessage: 'セットアップに失敗しました: $e',
      );
      return false;
    }
  }

  /// 既存のVaultから復元セットアップ
  Future<bool> setupFromExisting({
    required String masterPassword,
    required S3Config s3Config,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final success = await _vaultService.setupFromExisting(
        masterPassword: masterPassword,
        s3Config: s3Config,
      );
      if (success) {
        state = state.copyWith(status: AuthStatus.unlocked, failedAttempts: 0);
      } else {
        state = state.copyWith(
          status: AuthStatus.needsSetup,
          errorMessage: 'マスターパスワードが正しくないか、Vaultが見つかりません',
        );
      }
      return success;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.needsSetup,
        errorMessage: 'エラー: $e',
      );
      return false;
    }
  }

  /// アンロック（ログイン）
  Future<bool> unlock(String masterPassword) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final success = await _vaultService.unlockVault(masterPassword);
      if (success) {
        state = state.copyWith(status: AuthStatus.unlocked, failedAttempts: 0);
      } else {
        final attempts = state.failedAttempts + 1;
        state = state.copyWith(
          status: AuthStatus.locked,
          errorMessage: 'マスターパスワードが正しくありません',
          failedAttempts: attempts,
        );
      }
      return success;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.locked,
        errorMessage: 'エラー: $e',
      );
      return false;
    }
  }

  /// ロック
  void lock() {
    _vaultService.lockVault();
    state = state.copyWith(status: AuthStatus.locked, errorMessage: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(vaultServiceProvider),
    ref.read(secureStorageServiceProvider),
  );
});
