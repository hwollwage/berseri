import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRecovery extends ChangeNotifier {
  AuthRecovery(Stream<AuthState> changes) {
    _subscription = changes.listen(
      (state) {
        switch (state.event) {
          case AuthChangeEvent.passwordRecovery:
            _active = true;
          case AuthChangeEvent.userUpdated:
          case AuthChangeEvent.signedOut:
            _active = false;
          default:
            break;
        }
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Auth state change error: $error');
      },
    );
  }

  late final StreamSubscription<AuthState> _subscription;

  bool _active = false;

  bool get active => _active;

  void clear() {
    if (!_active) return;
    _active = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final authRecovery = AuthRecovery(
  Supabase.instance.client.auth.onAuthStateChange,
);
