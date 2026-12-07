import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/authentication/domain/repositories/vbl_corporate_identity_repository.dart';
import 'package:volt/features/authentication/presentation/bloc/vbl_sso_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/vbl_sso_screen.dart';

class _FakeVblCorporateIdentityRepository
    implements VblCorporateIdentityRepository {
  _FakeVblCorporateIdentityRepository(this.outcome);

  final VblCorporateIdentityOutcome outcome;

  @override
  Future<VblCorporateIdentityOutcome> beginCorporateSignIn() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return outcome;
  }
}

void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    VblCorporateIdentityOutcome outcome =
        VblCorporateIdentityOutcome.verified,
    VblSsoPreviewMode previewMode = VblSsoPreviewMode.none,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => VblSsoBloc(
            repository: _FakeVblCorporateIdentityRepository(outcome),
            previewMode: previewMode,
          ),
          child: const VblSsoScreen(),
        ),
      ),
    );
  }

  testWidgets('S-03 ready state keeps corporate credentials with VBL',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text('Sign in with VBL Account'), findsOneWidget);
    expect(
      find.text('Your corporate credentials stay with the identity provider.'),
      findsOneWidget,
    );
    expect(
      find.text('Password recovery is managed by the corporate identity service.'),
      findsOneWidget,
    );
    expect(find.text('Sign in with VBL'), findsOneWidget);
    expect(find.text('Corporate sign-in failed'), findsNothing);
  });

  testWidgets('sign-in hand-off progresses from connecting to verified',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey<String>('s03_primary_action')));
    await tester.pump();
    expect(find.text('Connecting to VBL'), findsOneWidget);
    expect(find.text('Connecting...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 110));
    expect(find.text('Identity verified'), findsOneWidget);
    expect(find.text('Continue to location consent'), findsOneWidget);
    expect(
      find.textContaining('Operational access remains'),
      findsOneWidget,
    );
  });

  testWidgets('failed corporate hand-off offers retry', (tester) async {
    await pumpScreen(
      tester,
      outcome: VblCorporateIdentityOutcome.failed,
    );

    await tester.tap(find.byKey(const ValueKey<String>('s03_primary_action')));
    await tester.pump();
    expect(find.text('Connecting to VBL'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 110));
    expect(find.text('Corporate sign-in failed'), findsOneWidget);
    expect(find.text('Retry sign-in'), findsOneWidget);
    expect(
      find.textContaining('identity provider\'s help route.'),
      findsOneWidget,
    );
  });

  testWidgets('preview mode can display the identity-verified state',
      (tester) async {
    await pumpScreen(
      tester,
      previewMode: VblSsoPreviewMode.authenticated,
    );

    expect(find.text('Identity verified'), findsOneWidget);
    expect(find.text('Continue to location consent'), findsOneWidget);
  });


  testWidgets('preview mode can display the connecting state', (tester) async {
    await pumpScreen(
      tester,
      previewMode: VblSsoPreviewMode.connecting,
    );

    expect(find.text('Connecting to VBL'), findsOneWidget);
    expect(find.text('Connecting...'), findsOneWidget);
  });

  testWidgets('preview mode can display the failed state', (tester) async {
    await pumpScreen(
      tester,
      previewMode: VblSsoPreviewMode.failed,
    );

    expect(find.text('Corporate sign-in failed'), findsOneWidget);
    expect(find.text('Retry sign-in'), findsOneWidget);
  });
}
