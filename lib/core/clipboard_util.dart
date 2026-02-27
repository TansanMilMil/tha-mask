import 'dart:async';
import 'package:flutter/services.dart';
import 'package:tha_mask/core/constants.dart';

class ClipboardUtil {
  ClipboardUtil._();

  static Timer? _clearTimer;

  /// クリップボードにテキストをコピーし、指定秒後に自動クリアする
  static Future<void> copyWithAutoClear(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _clearTimer?.cancel();
    _clearTimer = Timer(
      const Duration(seconds: AppConstants.clipboardClearSeconds),
      () async {
        await Clipboard.setData(const ClipboardData(text: ''));
      },
    );
  }

  static void dispose() {
    _clearTimer?.cancel();
    _clearTimer = null;
  }
}
