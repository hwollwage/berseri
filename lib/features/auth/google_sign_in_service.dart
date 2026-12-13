import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInCancelled implements Exception {
  const GoogleSignInCancelled();
}

class GoogleSignInUnavailable implements Exception {
  const GoogleSignInUnavailable(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleSignInService {
  GoogleSignInService({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;

  Future<void>? _initialization;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<String> idToken() async {
    if (!isSupported) {
      throw const GoogleSignInUnavailable(
        'Google Sign-In is only available in the Android and iOS apps.',
      );
    }

    final serverClientId = _config('GOOGLE_SERVER_CLIENT_ID');
    final clientId = _config('GOOGLE_CLIENT_ID');

    if (defaultTargetPlatform == TargetPlatform.android &&
        serverClientId == null) {
      throw const GoogleSignInUnavailable(
        'Google Sign-In is not configured. Add GOOGLE_SERVER_CLIENT_ID to .env.',
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS && clientId == null) {
      throw const GoogleSignInUnavailable(
        'Google Sign-In is not configured. Add GOOGLE_CLIENT_ID to .env.',
      );
    }

    await (_initialization ??= _signIn.initialize(
      clientId: clientId,
      serverClientId: serverClientId,
    ));

    final GoogleSignInAccount account;
    try {
      account = await _signIn.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const GoogleSignInCancelled();
      }
      rethrow;
    }

    final token = account.authentication.idToken;
    if (token == null || token.isEmpty) {
      throw const GoogleSignInUnavailable(
        'Google did not return an ID token. Check the OAuth client '
        'configuration, package name and SHA-1 fingerprint.',
      );
    }
    return token;
  }

  Future<void> signOut() async {
    final initialization = _initialization;
    if (initialization == null) return;

    try {
      await initialization;
      await _signIn.signOut();
    } catch (_) {
      
    }
  }

  String? _config(String key) {
    if (!dotenv.isInitialized) return null;
    final value = dotenv.maybeGet(key)?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}

final googleSignInServiceProvider = Provider<GoogleSignInService>(
  (ref) => GoogleSignInService(),
);
