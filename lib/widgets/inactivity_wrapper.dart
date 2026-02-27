import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tha_mask/providers/auth_provider.dart';
import 'package:tha_mask/providers/settings_provider.dart';
import 'package:tha_mask/providers/vault_provider.dart';

/// ユーザー操作がない場合に自動ロックするラッパーウィジェット
class InactivityWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const InactivityWrapper({super.key, required this.child});

  @override
  ConsumerState<InactivityWrapper> createState() => _InactivityWrapperState();
}

class _InactivityWrapperState extends ConsumerState<InactivityWrapper>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _lock();
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    final authState = ref.read(authProvider);
    if (authState.status != AuthStatus.unlocked) return;

    final settings = ref.read(settingsProvider);
    _timer = Timer(
      Duration(minutes: settings.appSettings.autoLockMinutes),
      _lock,
    );
  }

  void _lock() {
    _timer?.cancel();
    final authState = ref.read(authProvider);
    if (authState.status == AuthStatus.unlocked) {
      ref.read(authProvider.notifier).lock();
      ref.read(vaultProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _resetTimer(),
      onPointerMove: (_) => _resetTimer(),
      behavior: HitTestBehavior.translucent,
      child: widget.child,
    );
  }
}
