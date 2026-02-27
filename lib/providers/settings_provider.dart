import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tha_mask/models/app_settings.dart';
import 'package:tha_mask/providers/auth_provider.dart';

class SettingsState {
  final AppSettings appSettings;
  final S3Config s3Config;
  final bool isLoading;

  const SettingsState({
    this.appSettings = const AppSettings(),
    this.s3Config = S3Config.empty,
    this.isLoading = false,
  });

  SettingsState copyWith({
    AppSettings? appSettings,
    S3Config? s3Config,
    bool? isLoading,
  }) {
    return SettingsState(
      appSettings: appSettings ?? this.appSettings,
      s3Config: s3Config ?? this.s3Config,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref _ref;

  SettingsNotifier(this._ref) : super(const SettingsState());

  /// ストレージから設定を読み込む
  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    final storage = _ref.read(secureStorageServiceProvider);
    final appSettings = await storage.getAppSettings();
    final s3Config = await storage.getS3Config();
    state = state.copyWith(
      appSettings: appSettings,
      s3Config: s3Config,
      isLoading: false,
    );
  }

  /// アプリ設定を保存
  Future<void> saveAppSettings(AppSettings settings) async {
    final storage = _ref.read(secureStorageServiceProvider);
    await storage.saveAppSettings(settings);
    state = state.copyWith(appSettings: settings);
  }

  /// S3設定を保存
  Future<void> saveS3Config(S3Config config) async {
    final storage = _ref.read(secureStorageServiceProvider);
    await storage.saveS3Config(config);
    final s3 = _ref.read(s3ServiceProvider);
    s3.configure(config);
    state = state.copyWith(s3Config: config);
  }

  /// S3接続テスト
  Future<bool> testS3Connection(S3Config config) async {
    final s3 = _ref.read(s3ServiceProvider);
    s3.configure(config);
    return s3.testConnection();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
