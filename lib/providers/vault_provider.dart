import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tha_mask/models/credential.dart';
import 'package:tha_mask/models/service_entry.dart';
import 'package:tha_mask/models/vault.dart';
import 'package:tha_mask/providers/auth_provider.dart';

class VaultState {
  final Vault? vault;
  final String searchQuery;
  final String? categoryFilter;
  final bool isSaving;
  final String? errorMessage;

  const VaultState({
    this.vault,
    this.searchQuery = '',
    this.categoryFilter,
    this.isSaving = false,
    this.errorMessage,
  });

  VaultState copyWith({
    Vault? vault,
    String? searchQuery,
    String? categoryFilter,
    bool? isSaving,
    String? errorMessage,
    bool clearCategoryFilter = false,
  }) {
    return VaultState(
      vault: vault ?? this.vault,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: clearCategoryFilter ? null : (categoryFilter ?? this.categoryFilter),
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }

  /// フィルタ・検索適用後のサービス一覧
  List<ServiceEntry> get filteredServices {
    if (vault == null) return [];
    var services = vault!.services;

    if (categoryFilter != null && categoryFilter!.isNotEmpty) {
      services = services.where((s) => s.category == categoryFilter).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      services = services.where((s) {
        if (s.title.toLowerCase().contains(query)) return true;
        if (s.url.toLowerCase().contains(query)) return true;
        return s.credentials.any((c) =>
            c.username.toLowerCase().contains(query) ||
            c.label.toLowerCase().contains(query));
      }).toList();
    }

    // タイトルでソート
    services.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return services;
  }

  /// 全カテゴリ一覧
  List<String> get categories {
    if (vault == null) return [];
    final cats = vault!.services
        .map((s) => s.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return cats;
  }
}

class VaultNotifier extends StateNotifier<VaultState> {
  final Ref _ref;

  VaultNotifier(this._ref) : super(const VaultState());

  /// Vaultサービスから現在のVaultを読み込む
  void loadVault() {
    final vaultService = _ref.read(vaultServiceProvider);
    if (vaultService.currentVault != null) {
      state = state.copyWith(vault: vaultService.currentVault);
    }
  }

  /// 検索クエリを設定
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// カテゴリフィルタを設定
  void setCategoryFilter(String? category) {
    if (category == null) {
      state = state.copyWith(clearCategoryFilter: true);
    } else {
      state = state.copyWith(categoryFilter: category);
    }
  }

  // --- サービス操作 ---

  Future<void> addService(ServiceEntry service) async {
    if (state.vault == null) return;
    final updated = state.vault!.addService(service);
    await _saveAndUpdate(updated);
  }

  Future<void> updateService(ServiceEntry service) async {
    if (state.vault == null) return;
    final updated = state.vault!.updateService(service);
    await _saveAndUpdate(updated);
  }

  Future<void> removeService(String serviceId) async {
    if (state.vault == null) return;
    final updated = state.vault!.removeService(serviceId);
    await _saveAndUpdate(updated);
  }

  // --- Credential操作 ---

  Future<void> addCredential(String serviceId, Credential credential) async {
    if (state.vault == null) return;
    final service = state.vault!.services.firstWhere((s) => s.id == serviceId);
    final updatedService = service.addCredential(credential);
    final updated = state.vault!.updateService(updatedService);
    await _saveAndUpdate(updated);
  }

  Future<void> updateCredential(String serviceId, Credential credential) async {
    if (state.vault == null) return;
    final service = state.vault!.services.firstWhere((s) => s.id == serviceId);
    final updatedService = service.updateCredential(credential);
    final updated = state.vault!.updateService(updatedService);
    await _saveAndUpdate(updated);
  }

  Future<void> removeCredential(String serviceId, String credentialId) async {
    if (state.vault == null) return;
    final service = state.vault!.services.firstWhere((s) => s.id == serviceId);
    final updatedService = service.removeCredential(credentialId);
    final updated = state.vault!.updateService(updatedService);
    await _saveAndUpdate(updated);
  }

  /// Vaultを保存してstateを更新
  Future<void> _saveAndUpdate(Vault vault) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final vaultService = _ref.read(vaultServiceProvider);
      await vaultService.saveVault(vault);
      state = state.copyWith(vault: vault, isSaving: false);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: '保存に失敗しました: $e',
      );
    }
  }

  /// ロック時にクリア
  void clear() {
    state = const VaultState();
  }
}

final vaultProvider = StateNotifierProvider<VaultNotifier, VaultState>((ref) {
  return VaultNotifier(ref);
});
