import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/session/session_controller.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  late MockAuthRepository auth;
  late InMemorySessionStore store;

  setUpAll(() => registerFallbackValue(UserRole.rancher));

  setUp(() {
    auth = MockAuthRepository();
    store = InMemorySessionStore();
  });

  Future<ProviderContainer> openSignUp(WidgetTester tester) async {
    final container = await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: auth,
      store: store,
    );
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> fill(
    WidgetTester tester, {
    String fullName = 'Ana Pérez',
    String username = 'ana',
    String email = '',
    String password = 'secret',
    String? confirm,
    bool terms = true,
  }) async {
    await tester.enterText(find.byKey(const Key('fullName')), fullName);
    await tester.enterText(find.byKey(const Key('username')), username);
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), password);
    await tester.enterText(
      find.byKey(const Key('confirmPassword')),
      confirm ?? password,
    );
    if (terms) {
      await tester.tap(find.byKey(const Key('terms')));
    }
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
  }

  void stubSignUp() {
    when(
      () => auth.signUp(
        username: any(named: 'username'),
        password: any(named: 'password'),
        fullName: any(named: 'fullName'),
        role: any(named: 'role'),
        email: any(named: 'email'),
      ),
    ).thenAnswer((_) async {});
  }

  testWidgets('is reached from sign-in and goes back to it', (tester) async {
    await openSignUp(tester);

    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
    'empty fields and missing terms are reported and nothing is sent',
    (tester) async {
      await openSignUp(tester);

      await submit(tester);

      expect(find.text('This field is required'), findsNWidgets(3));
      expect(
        find.text('You must accept the Terms of Service.'),
        findsOneWidget,
      );
      verifyNever(
        () => auth.signUp(
          username: any(named: 'username'),
          password: any(named: 'password'),
          fullName: any(named: 'fullName'),
          role: any(named: 'role'),
          email: any(named: 'email'),
        ),
      );
    },
  );

  testWidgets(
    'an email that does not look like one is refused, but it is optional',
    (tester) async {
      stubSignUp();
      when(() => auth.signIn(any(), any()))
          .thenAnswer((_) async => rancherSession);
      await openSignUp(tester);
      await fill(tester, email: 'not-an-email');

      await submit(tester);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('email')), '');
      await tester.pumpAndSettle();
      await submit(tester);
      verify(
        () => auth.signUp(
          username: 'ana',
          password: 'secret',
          fullName: 'Ana Pérez',
          role: UserRole.rancher,
          email: null,
        ),
      ).called(1);
    },
  );

  testWidgets('different passwords are refused', (tester) async {
    await openSignUp(tester);
    await fill(tester, confirm: 'other');

    await submit(tester);

    expect(find.text('The passwords do not match.'), findsOneWidget);
  });

  testWidgets('a veterinarian account is created and signed in', (
    tester,
  ) async {
    stubSignUp();
    when(() => auth.signIn('vera', 'secret'))
        .thenAnswer((_) async => veterinarianSession);
    await openSignUp(tester);
    await tester.tap(find.text('Veterinarian'));
    await tester.pumpAndSettle();
    await fill(
      tester,
      fullName: ' Vera Vet ',
      username: ' vera ',
      email: 'vera@example.com',
    );

    await submit(tester);

    verify(
      () => auth.signUp(
        username: 'vera',
        password: 'secret',
        fullName: 'Vera Vet',
        role: UserRole.veterinarian,
        email: 'vera@example.com',
      ),
    ).called(1);
    expect(store.session?.role, UserRole.veterinarian);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Create your account'), findsNothing);
  });

  for (final (error, message) in [
    (const EmailTakenError(), 'This email is already registered.'),
    (const UsernameTakenError(), 'This username is already taken.'),
    (
      const NetworkError(),
      'Could not reach the server. Check your connection and try again.',
    ),
  ]) {
    testWidgets(
      'a ${error.runtimeType} failure shows its message and keeps the form',
      (tester) async {
        when(
          () => auth.signUp(
            username: any(named: 'username'),
            password: any(named: 'password'),
            fullName: any(named: 'fullName'),
            role: any(named: 'role'),
            email: any(named: 'email'),
          ),
        ).thenThrow(AppException(error));
        final container = await openSignUp(tester);
        await fill(tester);

        await submit(tester);

        expect(find.text(message), findsOneWidget);
        expect(find.text('Create your account'), findsOneWidget);
        expect(container.read(sessionControllerProvider), isA<SignedOut>());
        verifyNever(() => auth.signIn(any(), any()));
      },
    );
  }
}
