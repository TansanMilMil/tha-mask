import 'dart:math';
import 'package:flutter/material.dart';

class PasswordGeneratorWidget extends StatefulWidget {
  final void Function(String password)? onPasswordGenerated;

  const PasswordGeneratorWidget({super.key, this.onPasswordGenerated});

  @override
  State<PasswordGeneratorWidget> createState() => _PasswordGeneratorWidgetState();
}

class _PasswordGeneratorWidgetState extends State<PasswordGeneratorWidget> {
  double _length = 16;
  bool _useUppercase = true;
  bool _useLowercase = true;
  bool _useNumbers = true;
  bool _useSymbols = true;
  String _generatedPassword = '';

  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _numbers = '0123456789';
  static const _symbols = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    var chars = '';
    if (_useUppercase) chars += _uppercase;
    if (_useLowercase) chars += _lowercase;
    if (_useNumbers) chars += _numbers;
    if (_useSymbols) chars += _symbols;

    if (chars.isEmpty) {
      chars = _lowercase;
    }

    final random = Random.secure();
    final password = List.generate(
      _length.round(),
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    setState(() => _generatedPassword = password);
  }

  double get _strength {
    var charsetSize = 0;
    if (_useUppercase) charsetSize += 26;
    if (_useLowercase) charsetSize += 26;
    if (_useNumbers) charsetSize += 10;
    if (_useSymbols) charsetSize += 27;
    if (charsetSize == 0) charsetSize = 26;

    final entropy = _length * (log(charsetSize) / log(2));
    return (entropy / 128).clamp(0.0, 1.0);
  }

  Color get _strengthColor {
    if (_strength < 0.3) return Colors.red;
    if (_strength < 0.6) return Colors.orange;
    if (_strength < 0.8) return Colors.yellow.shade700;
    return Colors.green;
  }

  String get _strengthLabel {
    if (_strength < 0.3) return '弱い';
    if (_strength < 0.6) return '普通';
    if (_strength < 0.8) return '強い';
    return '非常に強い';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 生成されたパスワード表示
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(
            _generatedPassword,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 強度インジケータ
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: _strength,
                backgroundColor: Colors.grey.shade300,
                color: _strengthColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _strengthLabel,
              style: TextStyle(color: _strengthColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 長さスライダー
        Row(
          children: [
            const Text('長さ: '),
            Text('${_length.round()}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: Slider(
                value: _length,
                min: 4,
                max: 64,
                divisions: 60,
                onChanged: (v) {
                  setState(() => _length = v);
                  _generate();
                },
              ),
            ),
          ],
        ),

        // 文字種チェックボックス
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('大文字 (A-Z)'),
              selected: _useUppercase,
              onSelected: (v) {
                setState(() => _useUppercase = v);
                _generate();
              },
            ),
            FilterChip(
              label: const Text('小文字 (a-z)'),
              selected: _useLowercase,
              onSelected: (v) {
                setState(() => _useLowercase = v);
                _generate();
              },
            ),
            FilterChip(
              label: const Text('数字 (0-9)'),
              selected: _useNumbers,
              onSelected: (v) {
                setState(() => _useNumbers = v);
                _generate();
              },
            ),
            FilterChip(
              label: const Text('記号 (!@#\$...)'),
              selected: _useSymbols,
              onSelected: (v) {
                setState(() => _useSymbols = v);
                _generate();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ボタン行
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _generate,
                icon: const Icon(Icons.refresh),
                label: const Text('再生成'),
              ),
            ),
            const SizedBox(width: 12),
            if (widget.onPasswordGenerated != null)
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.onPasswordGenerated!(_generatedPassword),
                  icon: const Icon(Icons.check),
                  label: const Text('使用する'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
