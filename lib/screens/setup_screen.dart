import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tha_mask/core/constants.dart';
import 'package:tha_mask/models/app_settings.dart';
import 'package:tha_mask/providers/auth_provider.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _accessKeyController = TextEditingController();
  final _secretKeyController = TextEditingController();
  final _bucketController = TextEditingController();
  final _regionController = TextEditingController(text: 'ap-northeast-1');
  final _endpointController = TextEditingController();
  bool _obscurePassword = true;
  bool _isExistingVault = false;
  int _currentStep = 0;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _accessKeyController.dispose();
    _secretKeyController.dispose();
    _bucketController.dispose();
    _regionController.dispose();
    _endpointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('初回セットアップ')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${AppConstants.appName} へようこそ',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // 新規/既存切り替え
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('新規作成'),
                        icon: Icon(Icons.add),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('既存のVaultから復元'),
                        icon: Icon(Icons.cloud_download),
                      ),
                    ],
                    selected: {_isExistingVault},
                    onSelectionChanged: (v) =>
                        setState(() => _isExistingVault = v.first),
                  ),
                  const SizedBox(height: 24),

                  // エラーメッセージ
                  if (authState.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            authState.errorMessage!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // ステッパー
                  Stepper(
                    currentStep: _currentStep,
                    onStepContinue: _onStepContinue,
                    onStepCancel: _currentStep > 0
                        ? () => setState(() => _currentStep--)
                        : null,
                    controlsBuilder: (context, details) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(
                          children: [
                            if (details.currentStep < 1)
                              FilledButton(
                                onPressed: details.onStepContinue,
                                child: const Text('次へ'),
                              )
                            else
                              FilledButton(
                                onPressed: isLoading ? null : details.onStepContinue,
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(_isExistingVault ? '復元' : 'セットアップ開始'),
                              ),
                            if (details.onStepCancel != null) ...[
                              const SizedBox(width: 12),
                              TextButton(
                                onPressed: details.onStepCancel,
                                child: const Text('戻る'),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                    steps: [
                      // Step 1: AWS S3設定
                      Step(
                        title: const Text('AWS S3 設定'),
                        subtitle: const Text('パスワードデータの保存先を設定'),
                        isActive: _currentStep >= 0,
                        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                        content: Column(
                          children: [
                            TextFormField(
                              controller: _accessKeyController,
                              decoration: const InputDecoration(
                                labelText: 'アクセスキー *',
                                hintText: 'AKIAXXXXXXXXXXXXXXXX',
                              ),
                              validator: (v) => v == null || v.isEmpty ? '必須項目です' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _secretKeyController,
                              decoration: const InputDecoration(
                                labelText: 'シークレットキー *',
                              ),
                              obscureText: true,
                              validator: (v) => v == null || v.isEmpty ? '必須項目です' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _bucketController,
                              decoration: const InputDecoration(
                                labelText: 'バケット名 *',
                                hintText: 'my-password-bucket',
                              ),
                              validator: (v) => v == null || v.isEmpty ? '必須項目です' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _regionController,
                              decoration: const InputDecoration(
                                labelText: 'リージョン *',
                                hintText: 'ap-northeast-1',
                              ),
                              validator: (v) => v == null || v.isEmpty ? '必須項目です' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _endpointController,
                              decoration: const InputDecoration(
                                labelText: 'カスタムエンドポイント（任意）',
                                hintText: 's3.ap-northeast-1.amazonaws.com',
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Step 2: マスターパスワード設定
                      Step(
                        title: const Text('マスターパスワード'),
                        subtitle: Text(_isExistingVault ? '既存のパスワードを入力' : '新しいパスワードを設定'),
                        isActive: _currentStep >= 1,
                        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                        content: Column(
                          children: [
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'マスターパスワード *',
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return '必須項目です';
                                if (!_isExistingVault && v.length < 8) {
                                  return '8文字以上で設定してください';
                                }
                                return null;
                              },
                            ),
                            if (!_isExistingVault) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _confirmController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'パスワード確認 *',
                                ),
                                validator: (v) {
                                  if (v != _passwordController.text) {
                                    return 'パスワードが一致しません';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 12),
                            Card(
                              color: Theme.of(context).colorScheme.tertiaryContainer,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onTertiaryContainer,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'マスターパスワードは復元できません。\n安全な場所に記録してください。',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onTertiaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onStepContinue() {
    if (_currentStep == 0) {
      // AWS設定のバリデーション
      if (_accessKeyController.text.isEmpty ||
          _secretKeyController.text.isEmpty ||
          _bucketController.text.isEmpty ||
          _regionController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('すべての必須項目を入力してください')),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_formKey.currentState?.validate() ?? false) {
        _submit();
      }
    }
  }

  Future<void> _submit() async {
    final s3Config = S3Config(
      accessKey: _accessKeyController.text.trim(),
      secretKey: _secretKeyController.text.trim(),
      bucket: _bucketController.text.trim(),
      region: _regionController.text.trim(),
      endpoint: _endpointController.text.trim(),
    );
    final password = _passwordController.text;

    if (_isExistingVault) {
      await ref.read(authProvider.notifier).setupFromExisting(
            masterPassword: password,
            s3Config: s3Config,
          );
    } else {
      await ref.read(authProvider.notifier).setup(
            masterPassword: password,
            s3Config: s3Config,
          );
    }
  }
}
