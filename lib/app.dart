import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tha_mask/core/theme.dart';
import 'package:tha_mask/providers/auth_provider.dart';
import 'package:tha_mask/screens/credential_edit_screen.dart';
import 'package:tha_mask/screens/login_screen.dart';
import 'package:tha_mask/screens/password_generator_screen.dart';
import 'package:tha_mask/screens/service_detail_screen.dart';
import 'package:tha_mask/screens/service_edit_screen.dart';
import 'package:tha_mask/screens/service_list_screen.dart';
import 'package:tha_mask/screens/settings_screen.dart';
import 'package:tha_mask/screens/setup_screen.dart';
import 'package:tha_mask/widgets/inactivity_wrapper.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    refreshListenable: _AuthStateListenable(ref),
    redirect: (context, state) {
      final status = authState.status;
      final path = state.matchedLocation;

      if (status == AuthStatus.unknown) return null;

      if (status == AuthStatus.needsSetup && path != '/setup') {
        return '/setup';
      }

      if (status == AuthStatus.locked && path != '/login') {
        return '/login';
      }

      if (status == AuthStatus.unlocked) {
        if (path == '/login' || path == '/setup') {
          return '/';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ServiceListScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const SetupScreen(),
      ),
      GoRoute(
        path: '/service/new',
        builder: (context, state) => const ServiceEditScreen(),
      ),
      GoRoute(
        path: '/service/:serviceId',
        builder: (context, state) => ServiceDetailScreen(
          serviceId: state.pathParameters['serviceId']!,
        ),
      ),
      GoRoute(
        path: '/service/:serviceId/edit',
        builder: (context, state) => ServiceEditScreen(
          serviceId: state.pathParameters['serviceId'],
        ),
      ),
      GoRoute(
        path: '/service/:serviceId/credential/new',
        builder: (context, state) => CredentialEditScreen(
          serviceId: state.pathParameters['serviceId']!,
        ),
      ),
      GoRoute(
        path: '/service/:serviceId/credential/:credentialId',
        builder: (context, state) => CredentialEditScreen(
          serviceId: state.pathParameters['serviceId']!,
          credentialId: state.pathParameters['credentialId'],
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/generator',
        builder: (context, state) => const PasswordGeneratorScreen(),
      ),
    ],
  );
});

class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(this._ref) {
    _ref.listen(authProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
}

class ThaMaskApp extends ConsumerWidget {
  const ThaMaskApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_routerProvider);

    return InactivityWrapper(
      child: MaterialApp.router(
        title: 'ThaMask',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
