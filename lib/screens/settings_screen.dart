import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/models/app_settings.dart';
import 'package:tha_mask/providers/auth_provider.dart';
import 'package:tha_mask/providers/settings_provider.dart';
import 'package:tha_mask/providers/vault_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(settingsProvider.notifier).loadSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // AWS S3設定セクション
          _buildSectionHeader(context, 'AWS S3 設定'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud),
              title: const Text('S3接続設定'),
              subtitle: Text(
                settings.s3Config.isConfigured
                    ? 'バケット: ${settings.s3Config.bucket}'
                    : '未設定',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showS3Settings(context, settings.s3Config),
            ),
          ),
          const SizedBox(height: 24),

          // セキュリティ設定
          _buildSectionHeader(context, 'セキュリティ'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.timer),
                  title: const Text('オートロック'),
                  subtitle: Text('${settings.appSettings.autoLockMinutes}分'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showAutoLockDialog(context, settings.appSettings),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.content_paste),
                  title: const Text('クリップボード自動クリア'),
                  subtitle: Text('${settings.appSettings.clipboardClearSeconds}秒'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.password),
                  title: const Text('マスターパスワード変更'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showChangePasswordDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ツール
          _buildSectionHeader(context, 'ツール'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.auto_fix_high),
                  title: const Text('パスワード生成'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/generator'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // アプリ情報
          _buildSectionHeader(context, 'アプリ情報'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('バージョン'),
                  subtitle: Text('1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever,
                      color: Theme.of(context).colorScheme.error),
                  title: Text(
                    'アプリデータをリセット',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () => _showResetDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showS3Settings(BuildContext context, S3Config currentConfig) {
    final accessKeyCtl = TextEditingController(text: currentConfig.accessKey);
    final secretKeyCtl = TextEditingController(text: currentConfig.secretKey);
    final bucketCtl = TextEditingController(text: currentConfig.bucket);
    final regionCtl = TextEditingController(text: currentConfig.region);
    final endpointCtl = TextEditingController(text: currentConfig.endpoint);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AWS S3 設定'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: accessKeyCtl,
                decoration: const InputDecoration(labelText: 'アクセスキー'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: secretKeyCtl,
                decoration: const InputDecoration(labelText: 'シークレットキー'),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bucketCtl,
                decoration: const InputDecoration(labelText: 'バケット名'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: regionCtl,
                decoration: const InputDecoration(labelText: 'リージョン'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: endpointCtl,
                decoration: const InputDecoration(labelText: 'カスタムエンドポイント（任意）'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          OutlinedButton(
            onPressed: () async {
              final config = S3Config(
                accessKey: accessKeyCtl.text.trim(),
                secretKey: secretKeyCtl.text.trim(),
                bucket: bucketCtl.text.trim(),
                region: regionCtl.text.trim(),
                endpoint: endpointCtl.text.trim(),
              );
              final result = await ref
                  .read(settingsProvider.notifier)
                  .testS3Connection(config);
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(result ? '接続成功' : '接続に失敗しました'),
                  ),
                );
              }
            },
            child: const Text('接続テスト'),
          ),
          FilledButton(
            onPressed: () {
              final config = S3Config(
                accessKey: accessKeyCtl.text.trim(),
                secretKey: secretKeyCtl.text.trim(),
                bucket: bucketCtl.text.trim(),
                region: regionCtl.text.trim(),
                endpoint: endpointCtl.text.trim(),
              );
              ref.read(settingsProvider.notifier).saveS3Config(config);
              Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _showAutoLockDialog(BuildContext context, AppSettings currentSettings) {
    final options = [1, 3, 5, 10, 15, 30];
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('オートロック時間'),
        children: options
            .map(
              (min) => SimpleDialogOption(
                onPressed: () {
                  ref.read(settingsProvider.notifier).saveAppSettings(
                        currentSettings.copyWith(autoLockMinutes: min),
                      );
                  Navigator.pop(ctx);
                },
                child: Row(
                  children: [
                    if (min == currentSettings.autoLockMinutes)
                      Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                    else
                      const SizedBox(width: 24),
                    const SizedBox(width: 12),
                    Text('$min分'),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtl = TextEditingController();
    final newCtl = TextEditingController();
    final confirmCtl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('マスターパスワード変更'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '現在のパスワード'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newCtl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '新しいパスワード'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmCtl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '新しいパスワード（確認）'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () async {
              if (newCtl.text != confirmCtl.text) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('新しいパスワードが一致しません')),
                );
                return;
              }
              if (newCtl.text.length < 8) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('パスワードは8文字以上で設定してください')),
                );
                return;
              }
              try {
                await ref.read(vaultServiceProvider).changeMasterPassword(
                      currentPassword: currentCtl.text,
                      newPassword: newCtl.text,
                    );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('マスターパスワードを変更しました')),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('エラー: $e')),
                  );
                }
              }
            },
            child: const Text('変更'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('アプリデータをリセット'),
        content: const Text(
          'ローカルに保存されたすべての設定データが削除されます。\n'
          'S3上のデータは削除されません。\n\n'
          'この操作は元に戻せません。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(secureStorageServiceProvider).deleteAll();
              if (ctx.mounted) Navigator.pop(ctx);
              ref.read(authProvider.notifier).lock();
              ref.read(vaultProvider.notifier).clear();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('リセット'),
          ),
        ],
      ),
    );
  }
}
