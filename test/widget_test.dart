import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fr/main.dart' as app;
import 'package:fr/pages/account_pages.dart';
import 'package:fr/shared/main_share.dart';

class _User extends Fake implements User {}

class _Credential extends Fake implements UserCredential {}

class _Auth extends Fake implements FirebaseAuth {
  _Auth({this.user, this.correctPassword = 'correct-password'});

  User? user;
  final String correctPassword;
  final changes = StreamController<User?>.broadcast();
  Completer<void>? initialState;
  Completer<void>? pendingSignIn;
  FirebaseAuthException? signInError;
  Object? signOutError;
  int signInCalls = 0;
  String? receivedEmail;
  String? receivedPassword;

  @override
  User? get currentUser => user;

  @override
  Stream<User?> authStateChanges() async* {
    if (initialState != null) await initialState!.future;
    yield user;
    yield* changes.stream;
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    receivedEmail = email;
    receivedPassword = password;
    if (pendingSignIn != null) await pendingSignIn!.future;
    if (signInError != null) throw signInError!;
    if (email != 'test@example.com' || password != correctPassword) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    user = _User();
    changes.add(user);
    return _Credential();
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) throw signOutError!;
    user = null;
    changes.add(null);
  }
}

Widget _testApp(_Auth auth) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AppStore(auth: auth)..initialize()),
    Provider(create: (_) => const AiService()),
  ],
  child: const app.HollyBizApp(),
);

Future<void> _openApp(WidgetTester tester, _Auth auth) async {
  addTearDown(auth.changes.close);
  await tester.pumpWidget(_testApp(auth));
  await tester.pumpAndSettle();
}

Future<void> _fillCredentials(
  WidgetTester tester, {
  String email = 'test@example.com',
  String password = 'correct-password',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Invalid input stays signed out and never reaches Firebase', (
    tester,
  ) async {
    final auth = _Auth();
    await _openApp(tester, auth);
    await _submit(tester);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.signInCalls, 0);
    expect(find.byType(HomePage), findsNothing);

    await _fillCredentials(tester, email: 'invalid-email');
    await _submit(tester);
    expect(auth.signInCalls, 0);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );
  });

  testWidgets(
    'Wrong password is rejected; valid sign-in preserves navigation',
    (tester) async {
      final auth = _Auth();
      await _openApp(tester, auth);
      await _fillCredentials(tester, password: 'wrong-password');
      await _submit(tester);
      expect(find.text('Email or password is incorrect.'), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);

      await _fillCredentials(tester);
      await _submit(tester);
      expect(find.byType(HomePage), findsOneWidget);
      for (final label in ['Sales', 'Stock']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).body,
          isA<SizedBox>(),
        );
      }
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      for (final label in [
        'Product costing',
        'Event finances',
        'Financial records',
        'Performance',
        'Compare events',
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).body,
          isA<SizedBox>(),
        );
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('MYR'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AI insights'));
      await tester.pumpAndSettle();
      expect(find.text('AI is not connected yet.'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(SignInPage))).canPop(),
        isFalse,
      );
    },
  );

  testWidgets(
    'Restored session waits for Firebase and sign-out clears private routes',
    (tester) async {
      final auth = _Auth(user: _User())..initialState = Completer<void>();
      addTearDown(auth.changes.close);
      await tester.pumpWidget(_testApp(auth));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(SignInPage), findsNothing);
      auth.initialState!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(find.byType(SettingsPage), findsNothing);
      Navigator.of(tester.element(find.byType(SignInPage)))
          .pushNamed('/settings');
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsNothing);
    },
  );

  testWidgets(
    'Pending login disables repeat submits; email trims but password does not',
    (tester) async {
      final auth = _Auth(correctPassword: 'correct-password ')
        ..pendingSignIn = Completer<void>();
      await _openApp(tester, auth);
      await _fillCredentials(
        tester,
        email: ' test@example.com ',
        password: 'correct-password ',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(find.text('Signing in...'), findsOneWidget);
      expect(auth.signInCalls, 1);
      expect(auth.receivedEmail, 'test@example.com');
      expect(auth.receivedPassword, 'correct-password ');
      auth.pendingSignIn!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
    },
  );

  testWidgets('Network failure shows an error and allows retry', (
    tester,
  ) async {
    final auth = _Auth()
      ..signInError = FirebaseAuthException(code: 'network-request-failed');
    await _openApp(tester, auth);
    await _fillCredentials(tester);
    await _submit(tester);
    expect(
      find.text('Unable to connect. Check your internet connection.'),
      findsOneWidget,
    );
    expect(find.byType(HomePage), findsNothing);
    auth.signInError = null;
    await _submit(tester);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Failed sign-out keeps the session and allows retry', (
    tester,
  ) async {
    final auth = _Auth(user: _User())
      ..signOutError = Exception('Sign-out failed');
    await _openApp(tester, auth);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(MorePage), findsOneWidget);
    expect(find.text('Could not sign out. Please try again.'), findsOneWidget);
    auth.signOutError = null;
    ScaffoldMessenger.of(tester.element(find.byType(MorePage)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
  });

  test('AI remains a reserved interface', () async {
    await expectLater(
      const AiService().analyze([]),
      throwsA(isA<UnimplementedError>()),
    );
  });
}
