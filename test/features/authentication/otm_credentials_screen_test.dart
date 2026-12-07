import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/authentication/data/repositories/mock_otm_identity_repository.dart';
import 'package:volt/features/authentication/domain/repositories/otm_identity_repository.dart';
import 'package:volt/features/authentication/presentation/bloc/otm_credentials_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/otm_credentials_screen.dart';

class _StubOtmIdentityRepository implements OtmIdentityRepository {
  _StubOtmIdentityRepository(this.outcome);

  final OtmIdentityOutcome outcome;

  @override
  Future<OtmIdentityOutcome> authenticate({
    required String username,
    required String password,
  }) async {
    return outcome;
  }
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  OtmIdentityRepository? repository,
  OtmCredentialsPreviewMode previewMode = OtmCredentialsPreviewMode.none,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: '/otm',
    routes: [
      GoRoute(
        path: '/otm',
        builder: (context, state) => BlocProvider(
          // Each helper invocation represents a fresh route mount. The unique
          // key prevents Provider from retaining a previous BLoC instance.
          key: UniqueKey(),
          create: (_) => OtmCredentialsBloc(
            repository: repository ?? const MockOtmIdentityRepository(
              responseDelay: Duration.zero,
            ),
            previewMode: previewMode,
          ),
          child: const OtmCredentialsScreen(),
        ),
      ),
      GoRoute(
        path: '/sign-in/location-consent',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Location consent test route')),
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Sign-in methods test route')),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pump();
}

void main() {
  testWidgets('S-04 ready state shows the seeded OTM account and masked password',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('Sign in to VOLT'), findsOneWidget);
    expect(find.text('northline.transport'), findsOneWidget);
    expect(find.text('Contact your administrator for password help.'),
        findsOneWidget);
    final TextField passwordField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('s04_password')),
    );
    expect(passwordField.obscureText, isTrue);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('password visibility control reveals and masks password',
      (tester) async {
    // Use a handset-sized viewport. The form is scrollable on compact screens,
    // so bring the password control into view before interacting with it.
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpScreen(tester, previewMode: OtmCredentialsPreviewMode.ready);

    final Finder toggleFinder =
        find.byKey(const ValueKey<String>('s04_toggle_password'));
    await tester.ensureVisible(toggleFinder);
    await tester.pumpAndSettle();

    final IconButton toggle = tester.widget<IconButton>(toggleFinder);
    expect(toggle.onPressed, isNotNull);

    await tester.tap(toggleFinder);
    await tester.pump();
    expect(
      tester.widget<TextField>(
        find.byKey(const ValueKey<String>('s04_password')),
      ).obscureText,
      isFalse,
    );

    await tester.ensureVisible(toggleFinder);
    await tester.pumpAndSettle();
    await tester.tap(toggleFinder);
    await tester.pump();
    expect(
      tester.widget<TextField>(
        find.byKey(const ValueKey<String>('s04_password')),
      ).obscureText,
      isTrue,
    );
    expect(find.byKey(const ValueKey<String>('s04_sign_in')), findsOneWidget);
  });

  testWidgets('clearing required inputs displays field-level validation',
      (tester) async {
    await _pumpScreen(tester);

    await tester.enterText(
      find.byKey(const ValueKey<String>('s04_username')),
      '',
    );
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('s04_password')),
      '',
    );
    await tester.pump();

    expect(find.text('Username is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('required fields preview shows field-level validation',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.requiredFieldsMissing,
    );

    expect(find.text('Username is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid credentials show the rejection banner',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.invalidCredentials,
    );

    expect(find.text('Credentials not accepted'), findsOneWidget);
    expect(find.text('Check your username and password.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid credentials banner lays out without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.invalidCredentials,
    );

    expect(find.text('Credentials not accepted'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('locked and inactive previews mount independently',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.accountLocked,
    );
    expect(find.text('Account locked'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.accountInactive,
    );
    expect(find.text('Account inactive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful mock login shows identity verification state',
      (tester) async {
    await _pumpScreen(
      tester,
      repository: _StubOtmIdentityRepository(
        OtmIdentityOutcome.authenticated,
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s04_sign_in')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Identity verified'), findsOneWidget);
    expect(find.textContaining('Operational access remains'), findsOneWidget);
    expect(find.text('Continue to location consent'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('locked and inactive accounts show administrator guidance',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.accountLocked,
    );
    expect(find.text('Account locked'), findsOneWidget);
    expect(find.text('Contact the authorised OTM administrator. VOLT cannot change account status.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);

    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.accountInactive,
    );
    expect(find.text('Account inactive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('network failure offers retry action', (tester) async {
    await _pumpScreen(
      tester,
      previewMode: OtmCredentialsPreviewMode.networkFailed,
    );

    expect(find.text('Unable to connect'), findsOneWidget);
    expect(find.text('Retry sign-in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
