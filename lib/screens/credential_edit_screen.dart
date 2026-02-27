import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/models/credential.dart';
import 'package:tha_mask/providers/vault_provider.dart';
import 'package:tha_mask/widgets/password_generator_widget.dart';

class CredentialEditScreen extends ConsumerStatefulWidget {
  final String serviceId;
  final String? credentialId; // null = 新規作成

  const CredentialEditScreen({
    super.key,
    required this.serviceId,
    this.credentialId,
  });

  @override
  ConsumerState<CredentialEditScreen> createState() => _CredentialEditScreenState();
}

class _CredentialEditScreenState extends ConsumerState<CredentialEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();
  bool _obscurePassword = true;
  bool _showGenerator = false;

  bool get isEditing => widget.credentialId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final service = ref.read(vaultProvider).vault?.services
          .where((s) => s.id == widget.serviceId)
          .firstOrNull;
      final credential = service?.credentials
          .where((c) => c.id == widget.credentialId)
          .firstOrNull;
      if (credential != null) {
        _labelController.text = credential.label;
        _usernameController.text = credential.username;
        _passwordController.text = credential.password;
        _notesController.text = credential.notes;
      }
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'アカウントを編集' : 'アカウントを追加'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ラベル
                TextFormField(
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'ラベル',
                    hintText: '例: 個人用、仕事用',
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                ),
                const SizedBox(height: 16),

                // ユーザー名
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'ユーザー名 *',
                    hintText: '例: user@example.com',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'ユーザー名は必須です' : null,
                ),
                const SizedBox(height: 16),

                // パスワード
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'パスワード *',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        IconButton(
                          icon: Icon(
                            _showGenerator ? Icons.close : Icons.auto_fix_high,
                          ),
                          tooltip: 'パスワード生成',
                          onPressed: () =>
                              setState(() => _showGenerator = !_showGenerator),
                        ),
                      ],
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'パスワードは必須です' : null,
                ),
                const SizedBox(height: 16),

                // パスワードジェネレーター
                if (_showGenerator) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: PasswordGeneratorWidget(
                        onPasswordGenerated: (password) {
                          _passwordController.text = password;
                          setState(() => _showGenerator = false);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // メモ
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'メモ',
                    hintText: '補足情報があれば入力',
                    prefixIcon: Icon(Icons.notes),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 32),

                // 保存ボタン
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? '変更を保存' : 'アカウントを追加'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notifier = ref.read(vaultProvider.notifier);

    if (isEditing) {
      final service = ref.read(vaultProvider).vault?.services
          .where((s) => s.id == widget.serviceId)
          .firstOrNull;
      final existing = service?.credentials
          .where((c) => c.id == widget.credentialId)
          .firstOrNull;
      if (existing != null) {
        final updated = existing.copyWith(
          label: _labelController.text.trim(),
          username: _usernameController.text.trim(),
          password: _passwordController.text,
          notes: _notesController.text.trim(),
        );
        await notifier.updateCredential(widget.serviceId, updated);
      }
    } else {
      final credential = Credential.create(
        label: _labelController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        notes: _notesController.text.trim(),
      );
      await notifier.addCredential(widget.serviceId, credential);
    }

    if (mounted) context.pop();
  }
}
