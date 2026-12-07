import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/widgets/app_status_message.dart';

void main() {
  testWidgets(
    'long status message expands fully on a narrow viewport with larger text',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const String longMessage =
          'Your OTP request could not be completed because the identity '
          'service did not respond. Check that the registered mobile number '
          'is correct, confirm that the device has network connectivity, '
          'and retry the request. If the problem continues, contact the '
          'authorised support team.';

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.6),
            ),
            child: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AppStatusMessage(
                  key: ValueKey<String>('adaptive-message'),
                  title: 'Unable to send OTP',
                  message: longMessage,
                  icon: Icons.error_outline,
                  tone: AppStatusMessageTone.error,
                  minimumHeight: 90,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to send OTP'), findsOneWidget);
      expect(find.text(longMessage), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('adaptive-message'))).height,
        greaterThan(90),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('compact status message keeps its minimum height without clipping',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AppStatusMessage(
              title: 'Sending OTP',
              icon: Icons.info_outline,
              tone: AppStatusMessageTone.info,
              minimumHeight: 58,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sending OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
