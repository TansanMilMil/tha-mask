import 'package:flutter/material.dart';
import 'package:tha_mask/core/clipboard_util.dart';
import 'package:tha_mask/widgets/password_generator_widget.dart';

class PasswordGeneratorScreen extends StatelessWidget {
  const PasswordGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('パスワード生成')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: PasswordGeneratorWidget(
            onPasswordGenerated: (password) {
              ClipboardUtil.copyWithAutoClear(password);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('パスワードをコピーしました（30秒後に自動クリア）'),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
