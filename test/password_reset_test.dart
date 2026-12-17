import 'dart:async';

import 'package:berseri/features/auth/auth_recovery.dart';
import 'package:berseri/features/auth/auth_repository.dart';
import 'package:berseri/features/auth/forgot_password_page.dart';
import 'package:berseri/features/auth/reset_password_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  String? sentTo;
  int updateCalls = 0;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    sentTo = email;
  }

  @override
  Future<UserResponse> updatePassword(String password) {
    updateCalls++;
    throw UnimplementedError();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Widget _page(AuthRepository repository, Widget home) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(home: home),
  );
}

void main() {
  test('recovery flag tracks auth events until cleared', () async {
    final controller = StreamController<AuthState>();
    addTearDown(controller.close);

    final recovery = AuthRecovery(controller.stream);
    addTearDown(recovery.dispose);

    controller.add(const AuthState(AuthChangeEvent.passwordRecovery, null));
    await pumpEventQueue();
    expect(recovery.active, isTrue);

    recovery.clear();
    expect(recovery.active, isFalse);

    controller.add(const AuthState(AuthChangeEvent.passwordRecovery, null));
    await pumpEventQueue();
    expect(recovery.active, isTrue);

    controller.add(const AuthState(AuthChangeEvent.userUpdated, null));
    await pumpEventQueue();
    expect(recovery.active, isFalse);
  });

  testWidgets('forgot password validates then sends the reset email', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(_page(repository, const ForgotPasswordPage()));

    await tester.tap(find.text('Send reset link'));
    await tester.pump();

    expect(repository.sentTo, isNull);
    expect(find.text('Please enter your email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'user@example.com');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(repository.sentTo, 'user@example.com');
    expect(find.text('Reset link sent'), findsOneWidget);
    expect(
      find.textContaining('We sent it to user@example.com.'),
      findsOneWidget,
    );
  });

  testWidgets('reset password rejects mismatched passwords', (tester) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(_page(repository, const ResetPasswordPage()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'newpass1!');
    await tester.enterText(fields.at(1), 'newpass2!');
    await tester.tap(find.text('Save new password'));
    await tester.pump();

    expect(repository.updateCalls, 0);
    expect(find.text('New passwords do not match.'), findsOneWidget);
  });
}
