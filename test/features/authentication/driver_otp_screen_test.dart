import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/authentication/data/repositories/mock_driver_otp_repository.dart';
import 'package:volt/features/authentication/domain/repositories/driver_otp_repository.dart';
import 'package:volt/features/authentication/presentation/bloc/driver_otp_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/driver_otp_screen.dart';

class _StubDriverOtpRepository implements DriverOtpRepository {
  const _StubDriverOtpRepository({
    this.sendOutcome = DriverOtpSendOutcome.sent,
    this.verifyOutcome = DriverOtpVerifyOutcome.verified,
    this.canResend = true,
  });

  final DriverOtpSendOutcome sendOutcome;
  final DriverOtpVerifyOutcome verifyOutcome;
  final bool canResend;

  @override
  Future<DriverOtpSendResult> sendOtp({required String mobileNumber}) async {
    return DriverOtpSendResult(
      outcome: sendOutcome,
      canResend: canResend,
    );
  }

  @override
  Future<DriverOtpVerifyOutcome> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    return verifyOutcome;
  }
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  DriverOtpRepository? repository,
  DriverOtpPreviewMode previewMode = DriverOtpPreviewMode.none,
}) async {
  await tester.pumpWidget(
    BlocProvider<DriverOtpBloc>(
      // Every call mounts a fresh authentication state. The unique key avoids
      // Provider retaining a prior BLoC when several preview states are tested
      // consecutively in the same widget test.
      key: UniqueKey(),
      create: (_) => DriverOtpBloc(
        repository: repository ??
            const MockDriverOtpRepository(responseDelay: Duration.zero),
        previewMode: previewMode,
      ),
      child: const MaterialApp(home: DriverOtpScreen()),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('S-05 ready state shows registered mobile and Send OTP',
      (tester) async {
    await _pumpScreen(tester);

    expect(find.text('Driver sign-in'), findsOneWidget);
    expect(find.text('Registered mobile number'), findsOneWidget);
    final TextField mobileField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('s05_mobile_number')),
    );
    expect(mobileField.controller?.text, '9876541234');
    expect(mobileField.style?.color, Colors.transparent);
    expect(find.text('•••••• 1234'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid mobile state shows field guidance and blocks sending',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.invalidMobileNumber,
    );

    expect(
      find.text('Enter a valid registered mobile number.'),
      findsOneWidget,
    );
    final TextField mobileField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('s05_mobile_number')),
    );
    expect(mobileField.controller?.text, isEmpty);
    expect(mobileField.decoration?.hintText, 'Incomplete number');
    final ElevatedButton sendButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_primary_action')),
    );
    expect(sendButton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing an incomplete number surfaces validation feedback',
      (tester) async {
    await _pumpScreen(tester);

    await tester.enterText(
      find.byKey(const ValueKey<String>('s05_mobile_number')),
      '987654321',
    );
    await tester.pump();

    expect(
      find.text('Enter a valid registered mobile number.'),
      findsOneWidget,
    );
    final ElevatedButton sendButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_primary_action')),
    );
    expect(sendButton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing mobile after OTP request clears the old OTP controller',
      (tester) async {
    await _pumpScreen(
      tester,
      repository: const _StubDriverOtpRepository(),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('s05_otp')),
      '246810',
    );
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey<String>('s05_mobile_number')),
      '9123456789',
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('s05_otp')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();

    final TextField otpField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('s05_otp')),
    );
    expect(otpField.controller?.text, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sending preview displays progress state without overflow',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.sendingOtp,
    );

    expect(find.text('Sending OTP'), findsOneWidget);
    expect(find.text('Sending…'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('s05_otp')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('expired demo OTP does not identify an unregistered mobile number',
      () async {
    const MockDriverOtpRepository repository = MockDriverOtpRepository(
      responseDelay: Duration.zero,
    );

    final DriverOtpVerifyOutcome result = await repository.verifyOtp(
      mobileNumber: '9123456789',
      otp: MockDriverOtpRepository.expiredDemoOtp,
    );

    expect(result, DriverOtpVerifyOutcome.invalid);
  });

  testWidgets('mock identity rejects a mobile number not in the Driver demo',
      (tester) async {
    await _pumpScreen(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('s05_mobile_number')),
      '9123456789',
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();

    expect(find.text('Unable to send OTP'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('s05_otp')), findsNothing);
    expect(find.text('Continue to location consent'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('send request loading state is bounded before identity response',
      (tester) async {
    await _pumpScreen(
      tester,
      repository: const MockDriverOtpRepository(
        responseDelay: Duration(milliseconds: 500),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pump();

    expect(find.text('Sending OTP'), findsOneWidget);
    expect(find.text('Sending…'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Verify OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('requesting OTP advances to waiting state', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();

    expect(find.text('Verify OTP'), findsOneWidget);
    expect(find.text('Resend OTP'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('s05_otp')), findsOneWidget);
    final ElevatedButton verifyButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_verify_otp')),
    );
    expect(verifyButton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OTP entry enables verification', (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.waitingForOtp,
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('s05_otp')),
      '246810',
    );
    await tester.pump();

    final ElevatedButton verifyButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_verify_otp')),
    );
    expect(verifyButton.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid OTP preview displays the rejection guidance',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.invalidOtp,
    );

    expect(
      find.text('Invalid OTP. Check the code and try again.'),
      findsOneWidget,
    );
    expect(find.text('Verify OTP'), findsOneWidget);
    expect(find.text('Resend OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired OTP blocks verification but permits resend',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.expiredOtp,
    );

    expect(
      find.text('This OTP has expired. Request a new code.'),
      findsOneWidget,
    );
    final ElevatedButton verifyButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_verify_otp')),
    );
    final OutlinedButton resendButton = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey<String>('s05_resend_otp')),
    );
    expect(verifyButton.onPressed, isNull);
    expect(resendButton.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resending clears old OTP and shows the resent guidance',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.expiredOtp,
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_resend_otp')));
    await tester.pumpAndSettle();

    expect(
      find.text('A new OTP was sent. Enter the latest code.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('OTP resent state keeps the Figma primary action available',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpResent,
    );

    final ElevatedButton verifyButton = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey<String>('s05_verify_otp')),
    );
    expect(verifyButton.onPressed, isNotNull);
    expect(
      find.text('A new OTP was sent. Enter the latest code.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('submitting the resent state without six digits prompts entry',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpResent,
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pump();

    expect(find.text('Enter the six-digit OTP.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification loading state stays within the action bounds',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpEntered,
      repository: const MockDriverOtpRepository(
        responseDelay: Duration(milliseconds: 500),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pump();

    expect(find.text('Verifying…'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Mobile number verified'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful OTP verification displays verified state',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpEntered,
      repository: const _StubDriverOtpRepository(),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pumpAndSettle();

    expect(find.text('Mobile number verified'), findsOneWidget);
    expect(find.text('OTP verified.'), findsOneWidget);
    expect(find.text('Continue to location consent'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid OTP response stays on S-05', (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpEntered,
      repository: const _StubDriverOtpRepository(
        verifyOutcome: DriverOtpVerifyOutcome.invalid,
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pumpAndSettle();

    expect(
      find.text('Invalid OTP. Check the code and try again.'),
      findsOneWidget,
    );
    expect(find.text('Continue to location consent'), findsNothing);
    expect(tester.takeException(), isNull);
  });


  testWidgets('send failure offers a retry without advancing the Driver session',
      (tester) async {
    await _pumpScreen(
      tester,
      repository: const _StubDriverOtpRepository(
        sendOutcome: DriverOtpSendOutcome.failed,
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();

    expect(find.text('Unable to send OTP'), findsOneWidget);
    expect(find.text('Retry send OTP'), findsOneWidget);
    expect(find.text('Continue to location consent'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resend button respects identity-service availability',
      (tester) async {
    await _pumpScreen(
      tester,
      repository: const _StubDriverOtpRepository(canResend: false),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();

    final OutlinedButton resendButton = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey<String>('s05_resend_otp')),
    );
    expect(resendButton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification transport failure is not mislabeled as invalid OTP',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpEntered,
      repository: const _ThrowingDriverOtpRepository(),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to verify OTP. Check your connection and retry.'),
      findsOneWidget,
    );
    expect(find.text('Invalid OTP. Check the code and try again.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired response from identity service displays expiry guidance',
      (tester) async {
    await _pumpScreen(
      tester,
      previewMode: DriverOtpPreviewMode.otpEntered,
      repository: const _StubDriverOtpRepository(
        verifyOutcome: DriverOtpVerifyOutcome.expired,
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('s05_verify_otp')));
    await tester.pumpAndSettle();

    expect(
      find.text('This OTP has expired. Request a new code.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('verified Driver continues to S-08 location consent',
      (tester) async {
    final GoRouter router = GoRouter(
      initialLocation: '/driver-otp',
      routes: [
        GoRoute(
          path: '/driver-otp',
          builder: (context, state) => BlocProvider<DriverOtpBloc>(
            key: UniqueKey(),
            create: (_) => DriverOtpBloc(
              repository: const MockDriverOtpRepository(
                responseDelay: Duration.zero,
              ),
              previewMode: DriverOtpPreviewMode.verified,
            ),
            child: const DriverOtpScreen(),
          ),
        ),
        GoRoute(
          path: '/sign-in/location-consent',
          builder: (context, state) => const Material(
            child: Center(child: Text('S-08 location consent placeholder')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    await tester.tap(find.text('Continue to location consent'));
    await tester.pumpAndSettle();

    expect(find.text('S-08 location consent placeholder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('S-05 states fit reference and compact mobile viewports',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const List<DriverOtpPreviewMode> modes = [
      DriverOtpPreviewMode.ready,
      DriverOtpPreviewMode.invalidMobileNumber,
      DriverOtpPreviewMode.sendingOtp,
      DriverOtpPreviewMode.sendFailed,
      DriverOtpPreviewMode.waitingForOtp,
      DriverOtpPreviewMode.otpEntered,
      DriverOtpPreviewMode.invalidOtp,
      DriverOtpPreviewMode.verificationFailed,
      DriverOtpPreviewMode.expiredOtp,
      DriverOtpPreviewMode.otpResent,
      DriverOtpPreviewMode.verified,
    ];

    for (final DriverOtpPreviewMode mode in modes) {
      await _pumpScreen(tester, previewMode: mode);
      expect(tester.takeException(), isNull, reason: 'Layout failed in $mode');
    }

    await _pumpScreen(
      tester,
      repository: const _StubDriverOtpRepository(
        sendOutcome: DriverOtpSendOutcome.failed,
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Send failure layout failed');

    tester.view.physicalSize = const Size(320, 640);
    for (final DriverOtpPreviewMode mode in modes) {
      await _pumpScreen(tester, previewMode: mode);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Compact layout failed in $mode',
      );
    }

    await _pumpScreen(
      tester,
      repository: const _StubDriverOtpRepository(
        sendOutcome: DriverOtpSendOutcome.failed,
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('s05_primary_action')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Compact send failure overflowed');
  });
}


class _ThrowingDriverOtpRepository implements DriverOtpRepository {
  const _ThrowingDriverOtpRepository();

  @override
  Future<DriverOtpSendResult> sendOtp({required String mobileNumber}) async {
    return const DriverOtpSendResult(
      outcome: DriverOtpSendOutcome.sent,
      canResend: true,
    );
  }

  @override
  Future<DriverOtpVerifyOutcome> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    throw Exception('Simulated connection failure');
  }
}
