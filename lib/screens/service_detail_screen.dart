import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/providers/vault_provider.dart';
import 'package:tha_mask/widgets/credential_tile.dart';

class ServiceDetailScreen extends ConsumerWidget {
  final String serviceId;

  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vaultState = ref.watch(vaultProvider);
    final service = vaultState.vault?.services
        .where((s) => s.id == serviceId)
        .firstOrNull;

    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('サービス詳細')),
        body: const Center(child: Text('サービスが見つかりません')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(service.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: '編集',
            onPressed: () => context.push('/service/${service.id}/edit'),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // サービス情報ヘッダー
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Text(
                            service.title.isNotEmpty
                                ? service.title[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (service.url.isNotEmpty)
                                Text(
                                  service.url,
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (service.category.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Chip(label: Text(service.category)),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // アカウント情報セクション
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  'アカウント情報 (${service.credentials.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () =>
                      context.push('/service/${service.id}/credential/new'),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('追加'),
                ),
              ],
            ),
          ),

          // Credential一覧
          Expanded(
            child: service.credentials.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_add_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 8),
                        const Text('アカウント情報がありません'),
                        const SizedBox(height: 4),
                        const Text('「追加」ボタンから登録してください'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: service.credentials.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final credential = service.credentials[index];
                      return CredentialTile(
                        credential: credential,
                        onEdit: () => context.push(
                          '/service/${service.id}/credential/${credential.id}',
                        ),
                        onDelete: () {
                          ref.read(vaultProvider.notifier).removeCredential(
                                service.id,
                                credential.id,
                              );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/service/${service.id}/credential/new'),
        tooltip: 'アカウントを追加',
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
