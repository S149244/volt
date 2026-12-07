import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/authentication/data/repositories/mock_driver_otp_repository.dart';
import 'package:volt/features/authentication/data/repositories/mock_otm_identity_repository.dart';
import 'package:volt/features/authentication/data/repositories/mock_vbl_corporate_identity_repository.dart';
import 'package:volt/features/authentication/presentation/bloc/driver_otp_bloc.dart';
import 'package:volt/features/authentication/presentation/bloc/otm_credentials_bloc.dart';
import 'package:volt/features/authentication/presentation/bloc/vbl_sso_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/driver_otp_screen.dart';
import 'package:volt/features/authentication/presentation/screens/otm_credentials_screen.dart';
import 'package:volt/features/authentication/presentation/screens/vbl_sso_screen.dart';

GoRouter _routerFor(String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/vbl',
        builder: (context, state) => BlocProvider(
          create: (_) => VblSsoBloc(
            repository: const MockVblCorporateIdentityRepository(),
            previewMode: VblSsoPreviewMode.authenticated,
          ),
          child: const VblSsoScreen(),
        ),
      ),
      GoRoute(
        path: '/otm',
        builder: (context, state) => BlocProvider(
          create: (_) => OtmCredentialsBloc(
            repository: const MockOtmIdentityRepository(),
            previewMode: OtmCredentialsPreviewMode.authenticated,
          ),
          child: const OtmCredentialsScreen(),
        ),
      ),
      GoRoute(
        path: '/driver',
        builder: (context, state) => BlocProvider(
          create: (_) => DriverOtpBloc(
            repository: const MockDriverOtpRepository(),
            previewMode: DriverOtpPreviewMode.verified,
          ),
          child: const DriverOtpScreen(),
        ),
      ),
      GoRoute(
        path: '/sign-in/location-consent',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Shared S-08 location consent')),
        ),
      ),
    ],
  );
}

void main() {
  for (final entry in <(String, String)>[
    ('VBL SSO', '/vbl'),
    ('OTM credentials', '/otm'),
    ('Driver OTP', '/driver'),
  ]) {
    testWidgets('${entry.$1} continues to the shared S-08 onboarding route',
        (tester) async {
      final router = _routerFor(entry.$2);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue to location consent'));
      await tester.pumpAndSettle();

      expect(find.text('Shared S-08 location consent'), findsOneWidget);
      expect(DemoUserSession.instance.user, isNotNull);
      if (entry.$2 == '/driver') {
        expect(DemoUserSession.instance.activeRole, DemoRole.driver);
      } else if (entry.$2 == '/otm') {
        expect(DemoUserSession.instance.activeRole, DemoRole.transporter);
      } else {
        expect(DemoUserSession.instance.activeRole, isNull);
        expect(DemoUserSession.instance.user!.roles, contains(DemoRole.shippingStore));
        expect(DemoUserSession.instance.user!.roles, contains(DemoRole.transportationPlanner));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
