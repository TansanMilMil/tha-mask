import 'package:flutter/material.dart';
import 'package:tha_mask/core/clipboard_util.dart';
import 'package:tha_mask/models/credential.dart';

class CredentialTile extends StatefulWidget {
  final Credential credential;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CredentialTile({
    super.key,
    required this.credential,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<CredentialTile> createState() => _CredentialTileState();
}

class _CredentialTileState extends State<CredentialTile> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cred = widget.credential;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ラベル行
            if (cred.label.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Chip(
                  label: Text(cred.label),
                  visualDensity: VisualDensity.compact,
                ),
              ),

            // ユーザー名行
            _buildField(
              context,
              icon: Icons.person_outline,
              label: 'ユーザー名',
              value: cred.username,
              onCopy: () => _copy(context, cred.username, 'ユーザー名'),
            ),
            const SizedBox(height: 8),

            // パスワード行
            _buildField(
              context,
              icon: Icons.lock_outline,
              label: 'パスワード',
              value: _showPassword ? cred.password : '••••••••',
              onCopy: () => _copy(context, cred.password, 'パスワード'),
              trailing: IconButton(
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                ),
                onPressed: () => setState(() => _showPassword = !_showPassword),
                tooltip: _showPassword ? 'パスワードを隠す' : 'パスワードを表示',
              ),
            ),

            // メモ
            if (cred.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                cred.notes,
                style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
              ),
            ],

            // 操作ボタン
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('編集'),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: Icon(Icons.delete, size: 18, color: colorScheme.error),
                  label: Text('削除', style: TextStyle(color: colorScheme.error)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onCopy,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(value, style: const TextStyle(fontSize: 15)),
            ],
          ),
        ),
        ?trailing,
        IconButton(
          icon: const Icon(Icons.copy, size: 20),
          onPressed: onCopy,
          tooltip: 'コピー',
        ),
      ],
    );
  }

  void _copy(BuildContext context, String text, String label) {
    ClipboardUtil.copyWithAutoClear(text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$labelをコピーしました（30秒後に自動クリア）'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('削除の確認'),
        content: const Text('このアカウント情報を削除してもよろしいですか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }
}
