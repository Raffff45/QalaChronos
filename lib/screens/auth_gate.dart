import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_theme.dart';
import '../services/supabase_config.dart';
import '../state/app_scope.dart';
import 'auth_screen.dart';
import 'main_shell.dart';

/// The only entry into the signed-in part of the application.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthState>? _subscription;
  String? _userId;
  bool _registerFirst = true;

  @override
  void initState() {
    super.initState();
    if (!SupabaseConfig.ready) return;
    _userId = Supabase.instance.client.auth.currentSession?.user.id;
    _registerFirst = _userId == null;
    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen(
      (_) => _syncSession(),
      onError: (Object error, StackTrace stack) {
        debugPrint('Auth session stream error');
        _syncSession();
      },
    );
  }

  void _syncSession() {
    if (!mounted || !SupabaseConfig.ready) return;
    final next = Supabase.instance.client.auth.currentSession?.user.id;
    if (next == _userId) return;
    setState(() {
      if (_userId != null || next != null) _registerFirst = false;
      _userId = next;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    if (!SupabaseConfig.ready) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.cloud_off_outlined, size: 64, color: gold),
                const SizedBox(height: 20),
                Text(t('Не удалось подключить аккаунты', 'Аккаунттарға қосылу мүмкін болмады', 'Could not connect accounts'), style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(t('Проверьте интернет, URL и публичный ключ Supabase. Затем перезапустите приложение.', 'Интернетті, Supabase URL мекенжайын және ашық кілтті тексеріңіз. Қолданбаны қайта іске қосыңыз.', 'Check your connection, Supabase URL and publishable key. Then restart the app.'), textAlign: TextAlign.center),
              ]),
            ),
          ),
        ),
      );
    }

    final uid = _userId;
    // Replace rather than stack screens: a signed-out user cannot go back to
    // the main menu. The private navigator and its routes are disposed too.
    return TweenAnimationBuilder<double>(
      key: ValueKey(uid == null ? 'signed-out' : 'account:$uid'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero : const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      ),
      child: uid == null
          ? AuthScreen(register: _registerFirst, requiredAccess: true, onSignedIn: _syncSession)
          : _SignedInArea(key: ValueKey(uid)),
    );
  }
}

class _SignedInArea extends StatefulWidget {
  const _SignedInArea({super.key});

  @override
  State<_SignedInArea> createState() => _SignedInAreaState();
}

class _SignedInAreaState extends State<_SignedInArea> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => _navigator.currentState?.pop(result),
      child: Navigator(
        key: _navigator,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const MainShell(),
        ),
      ),
    );
  }
}
