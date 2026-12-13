import 'package:berseri/core/supabase/supabase_service.dart';
import 'package:berseri/features/auth/google_sign_in_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client, this._googleSignIn);

  final SupabaseClient _client;
  final GoogleSignInService _googleSignIn;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{'full_name': fullName},
    );
  }

  Future<AuthResponse> signInWithGoogle() async {
    final idToken = await _googleSignIn.idToken();
    return _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  static String get passwordResetRedirect =>
      kIsWeb ? Uri.base.origin : 'berseri://reset-password';

  Future<void> sendPasswordResetEmail(String email) {
    return _client.auth.resetPasswordForEmail(
      email,
      redirectTo: passwordResetRedirect,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    await _googleSignIn.signOut();
  }

  Future<void> verifyPassword(String password) async {
    final email = currentEmail;
    if (email == null) throw AuthSessionMissingException();

    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<UserResponse> updatePassword(String password) {
    return _client.auth.updateUser(UserAttributes(password: password));
  }

  Future<UserResponse> updateEmail(String email) {
    return _client.auth.updateUser(UserAttributes(email: email));
  }

  String? get currentEmail => _client.auth.currentUser?.email;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(googleSignInServiceProvider),
  );
});
