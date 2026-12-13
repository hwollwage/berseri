import 'package:berseri/app/routes.dart';
import 'package:berseri/features/auth/auth_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authRedirect signed out', () {
    test('splash stays reachable', () {
      expect(authRedirect(splashPath, signedIn: false), isNull);
    });

    test('onboarding and auth pages stay reachable', () {
      expect(authRedirect(onboardingPath, signedIn: false), isNull);
      expect(authRedirect(loginPath, signedIn: false), isNull);
      expect(authRedirect(registerPath, signedIn: false), isNull);
      expect(authRedirect(forgotPasswordPath, signedIn: false), isNull);
      expect(authRedirect(resetPasswordPath, signedIn: false), isNull);
    });

    test('protected routes go to login', () {
      expect(authRedirect('/', signedIn: false), loginPath);
      expect(authRedirect('/profile', signedIn: false), loginPath);
      expect(authRedirect('/history', signedIn: false), loginPath);
    });
  });

  group('authRedirect signed in', () {
    test('splash stays reachable', () {
      expect(authRedirect(splashPath, signedIn: true), isNull);
    });

    test('guest-only routes bounce to home', () {
      expect(authRedirect(onboardingPath, signedIn: true), '/');
      expect(authRedirect(loginPath, signedIn: true), '/');
      expect(authRedirect(registerPath, signedIn: true), '/');
    });

    test('app routes stay reachable', () {
      expect(authRedirect('/', signedIn: true), isNull);
      expect(authRedirect('/profile', signedIn: true), isNull);
      expect(authRedirect('/change-password', signedIn: true), isNull);
    });

    test('reset page is reachable, forgot bounces home', () {
      expect(authRedirect(resetPasswordPath, signedIn: true), isNull);
      expect(authRedirect(forgotPasswordPath, signedIn: true), '/');
    });
  });

  group('authRedirect during password recovery', () {
    test('every route except reset goes to the reset page', () {
      expect(
        authRedirect('/', signedIn: true, recoveringPassword: true),
        resetPasswordPath,
      );
      expect(
        authRedirect(loginPath, signedIn: true, recoveringPassword: true),
        resetPasswordPath,
      );
    });

    test('reset page and splash stay put', () {
      expect(
        authRedirect(
          resetPasswordPath,
          signedIn: true,
          recoveringPassword: true,
        ),
        isNull,
      );
      expect(
        authRedirect(splashPath, signedIn: true, recoveringPassword: true),
        isNull,
      );
    });
  });
}
