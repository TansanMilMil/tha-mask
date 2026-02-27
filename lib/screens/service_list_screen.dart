import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/providers/auth_provider.dart';
import 'package:tha_mask/providers/vault_provider.dart';
import 'package:tha_mask/widgets/service_tile.dart';

class ServiceListScreen extends ConsumerStatefulWidget {
  const ServiceListScreen({super.key});

  @override
  ConsumerState<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends ConsumerState<ServiceListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Vaultデータを読み込み
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vaultProvider.notifier).loadVault();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultProvider);
    final services = vaultState.filteredServices;
    final categories = vaultState.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ThaMask'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock),
            tooltip: 'ロック',
            onPressed: () {
              ref.read(authProvider.notifier).lock();
              ref.read(vaultProvider.notifier).clear();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '設定',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 検索バー
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'サービスを検索...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      ref.read(vaultProvider.notifier).setSearchQuery('');
                    },
                  ),
              ],
              onChanged: (query) {
                ref.read(vaultProvider.notifier).setSearchQuery(query);
              },
            ),
          ),

          // カテゴリフィルタ
          if (categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('すべて'),
                      selected: vaultState.categoryFilter == null,
                      onSelected: (_) {
                        ref.read(vaultProvider.notifier).setCategoryFilter(null);
                      },
                    ),
                  ),
                  ...categories.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: vaultState.categoryFilter == cat,
                        onSelected: (_) {
                          ref.read(vaultProvider.notifier).setCategoryFilter(
                                vaultState.categoryFilter == cat ? null : cat,
                              );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // 保存中インジケータ
          if (vaultState.isSaving)
            const LinearProgressIndicator(),

          // エラーメッセージ
          if (vaultState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(vaultState.errorMessage!),
                ),
              ),
            ),

          // サービス一覧
          Expanded(
            child: services.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.vpn_key_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          vaultState.searchQuery.isNotEmpty
                              ? '検索結果はありません'
                              : 'サービスが登録されていません',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (vaultState.searchQuery.isEmpty) ...[
                          const SizedBox(height: 8),
                          const Text('右下の + ボタンから追加してください'),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: services.length,
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return ServiceTile(
                        service: service,
                        onTap: () => context.push('/service/${service.id}'),
                        onDelete: () {
                          ref.read(vaultProvider.notifier).removeService(service.id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/service/new'),
        tooltip: 'サービスを追加',
        child: const Icon(Icons.add),
      ),
    );
  }
}
