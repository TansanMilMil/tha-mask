import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/core/constants.dart';
import 'package:tha_mask/models/service_entry.dart';
import 'package:tha_mask/providers/vault_provider.dart';

class ServiceEditScreen extends ConsumerStatefulWidget {
  final String? serviceId; // null = 新規作成

  const ServiceEditScreen({super.key, this.serviceId});

  @override
  ConsumerState<ServiceEditScreen> createState() => _ServiceEditScreenState();
}

class _ServiceEditScreenState extends ConsumerState<ServiceEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  String _category = '';

  bool get isEditing => widget.serviceId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final service = ref.read(vaultProvider).vault?.services
          .where((s) => s.id == widget.serviceId)
          .firstOrNull;
      if (service != null) {
        _titleController.text = service.title;
        _urlController.text = service.url;
        _category = service.category;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'サービスを編集' : 'サービスを追加'),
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
                // サービス名
                TextFormField(
                  controller: _titleController,
                  autofocus: !isEditing,
                  decoration: const InputDecoration(
                    labelText: 'サービス名 *',
                    hintText: '例: Google, Amazon, GitHub',
                    prefixIcon: Icon(Icons.language),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'サービス名は必須です' : null,
                ),
                const SizedBox(height: 16),

                // URL
                TextFormField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    hintText: 'https://example.com',
                    prefixIcon: Icon(Icons.link),
                  ),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 16),

                // カテゴリ
                DropdownButtonFormField<String>(
                  initialValue: _category.isEmpty ? null : _category,
                  decoration: const InputDecoration(
                    labelText: 'カテゴリ',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('なし')),
                    ...AppConstants.defaultCategories.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? ''),
                ),
                const SizedBox(height: 32),

                // 保存ボタン
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? '変更を保存' : 'サービスを追加'),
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

    final title = _titleController.text.trim();
    final url = _urlController.text.trim();
    final notifier = ref.read(vaultProvider.notifier);

    if (isEditing) {
      final service = ref.read(vaultProvider).vault?.services
          .where((s) => s.id == widget.serviceId)
          .firstOrNull;
      if (service != null) {
        await notifier.updateService(
          service.copyWith(title: title, url: url, category: _category),
        );
      }
    } else {
      final service = ServiceEntry.create(
        title: title,
        url: url,
        category: _category,
      );
      await notifier.addService(service);
    }

    if (mounted) context.pop();
  }
}
