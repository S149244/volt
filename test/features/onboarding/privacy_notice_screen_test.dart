import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/onboarding/domain/entities/location_consent_record.dart';
import 'package:volt/features/onboarding/domain/repositories/consent_repository.dart';
import 'package:volt/features/onboarding/domain/repositories/location_permission_gateway.dart';
import 'package:volt/features/onboarding/domain/repositories/onboarding_permission_gateway.dart';
import 'package:volt/features/onboarding/presentation/bloc/privacy_notice_bloc.dart';
import 'package:volt/features/onboarding/presentation/screens/privacy_notice_screen.dart';

class _FakeConsentRepository implements ConsentRepository {
  bool privacyAcknowledged = false;
  bool submitResult = true;
  DateTime? locationRecordedAt = DateTime.utc(2026, 11, 19);

  @override
  Future<LocationConsentRecord?> readLocationConsent() async =>
      locationRecordedAt == null
          ? null
          : LocationConsentRecord(
              accepted: true,
              recordedAt: locationRecordedAt!,
            );

  @override
  Future<void> saveLocationConsent({
    required bool accepted,
    required DateTime recordedAt,
    bool permissionRequestStarted = false,
  }) async {
    locationRecordedAt = accepted ? recordedAt : null;
  }

  @override
  Future<bool> hasPrivacyAcknowledgement({required String policyVersion}) async =>
      privacyAcknowledged;

  @override
  Future<bool> submitPrivacyAcknowledgement({
    required DateTime acknowledgedAt,
    required String policyVersion,
  }) async {
    privacyAcknowledged = submitResult;
    return submitResult;
  }
}

class _FakeLocationPermissionGateway implements LocationPermissionGateway {
  LocationPermissionResult result = LocationPermissionResult.granted;
  int checkCount = 0;
  int requestCount = 0;

  @override
  Future<LocationPermissionResult> checkRequiredLocationAccess() async {
    checkCount++;
    return result;
  }

  @override
  Future<LocationPermissionResult> requestRequiredLocationAccess() async {
    requestCount++;
    return result;
  }

  @override
  Future<bool> openAppSettings() async => true;
}


class _FakeOnboardingPermissionGateway implements OnboardingPermissionGateway {
  final List<String> requestOrder = <String>[];
  String cameraResult = 'granted';
  String photosFilesResult = 'granted';
  String notificationsResult = 'granted';
  Completer<String>? cameraCompleter;
  Completer<String>? photosFilesCompleter;
  Completer<String>? notificationsCompleter;

  @override
  Future<String> requestCamera() async {
    requestOrder.add('camera');
    final completer = cameraCompleter;
    return completer == null ? cameraResult : await completer.future;
  }

  @override
  Future<String> requestPhotosFiles() async {
    requestOrder.add('photosFiles');
    final completer = photosFilesCompleter;
    return completer == null ? photosFilesResult : await completer.future;
  }

  @override
  Future<String> requestNotifications() async {
    requestOrder.add('notifications');
    final completer = notificationsCompleter;
    return completer == null ? notificationsResult : await completer.future;
  }
}

Widget _privacyHarness(
  _FakeConsentRepository repository, {
  _FakeLocationPermissionGateway? permissionGateway,
  _FakeOnboardingPermissionGateway? onboardingPermissionGateway,
  Widget? child,
  MediaQueryData? mediaQueryData,
}) {
  final router = GoRouter(
    initialLocation: '/sign-in/privacy-notice',
    routes: [
      GoRoute(
        path: '/sign-in/privacy-notice',
        builder: (context, state) => BlocProvider(
          create: (_) => PrivacyNoticeBloc(
            repository: repository,
            locationPermissionGateway:
                permissionGateway ?? _FakeLocationPermissionGateway(),
            onboardingPermissionGateway:
                onboardingPermissionGateway ?? _FakeOnboardingPermissionGateway(),
          )..add(const PrivacyNoticeInitialised()),
          child: child ?? const PrivacyNoticeScreen(),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('S-11 role home')),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  Widget screen = MaterialApp.router(routerConfig: router);
  if (mediaQueryData != null) {
    screen = MediaQuery(data: mediaQueryData, child: screen);
  }
  return screen;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('S-09 privacy notice', () {
    testWidgets('does not render notice while S-08 prerequisites are checking',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => PrivacyNoticeBloc(
              repository: repository,
              locationPermissionGateway: gateway,
              onboardingPermissionGateway: _FakeOnboardingPermissionGateway(),
            ),
            child: const PrivacyNoticeScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Verifying required location access...'), findsOneWidget);
      expect(
        find.textContaining('By selecting “I Agree,”', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('shows the exact page-9 notice and acknowledgement wording',
        (tester) async {
      final repository = _FakeConsentRepository();
      await tester.pumpWidget(_privacyHarness(repository));
      await tester.pumpAndSettle();

      expect(find.text('Privacy and Data Consent'), findsNWidgets(2));
      expect(
        find.textContaining(
          'By selecting “I Agree,” you acknowledge that you have read and understood VBL’s Privacy and Data Consent notice',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'I have read and understood the Privacy and Data Consent Agreement.',
        ),
        findsOneWidget,
      );
      expect(find.byType(Scrollbar), findsOneWidget);
    });

    testWidgets('I agree remains disabled until the acknowledgement is checked',
        (tester) async {
      final repository = _FakeConsentRepository();
      await tester.pumpWidget(_privacyHarness(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      expect(repository.privacyAcknowledged, isFalse);

      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();

      expect(repository.privacyAcknowledged, isTrue);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('long notice remains readable on compact devices',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _FakeConsentRepository();
      await tester.pumpWidget(
        _privacyHarness(
          repository,
          mediaQueryData: MediaQueryData(
            size: const Size(320, 640),
            textScaler: TextScaler.linear(1.6),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollbar), findsOneWidget);
      expect(find.text('I agree'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
    });

    testWidgets('cannot bypass S-08 in-app consent', (tester) async {
      final repository = _FakeConsentRepository()..locationRecordedAt = null;
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_privacyHarness(
        repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Location setup is required'), findsOneWidget);
      expect(find.text('Return to location setup'), findsOneWidget);
      expect(
        find.textContaining('By selecting “I Agree,”', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('cannot bypass S-08 when foreground is granted but Always is not',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..result = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_privacyHarness(
        repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(gateway.checkCount, 1);
      expect(find.text('Location setup is required'), findsOneWidget);
      expect(find.text('Return to location setup'), findsOneWidget);
      expect(
        find.textContaining('By selecting “I Agree,”', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('rechecks Always access immediately before acknowledgement',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_privacyHarness(
        repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      // Simulate the user revoking Always/background access after S-09 loaded.
      gateway.result = LocationPermissionResult.backgroundAccessRequired;
      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();

      expect(repository.privacyAcknowledged, isFalse);
      expect(find.text('Location setup is required'), findsOneWidget);
      expect(find.text('Return to location setup'), findsOneWidget);
    });

    testWidgets('does not request location permission from S-09',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_privacyHarness(
        repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(gateway.requestCount, 0);
      expect(gateway.checkCount, greaterThan(0));
      expect(find.text('S-11 role home'), findsOneWidget);
    });

    testWidgets('rechecks the required permission state when S-09 resumes',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_privacyHarness(
        repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      gateway.result = LocationPermissionResult.backgroundAccessRequired;
      final BuildContext screenContext =
          tester.element(find.byType(PrivacyNoticeScreen));
      screenContext.read<PrivacyNoticeBloc>().add(
            const PrivacyNoticePrerequisitesRefreshRequested(),
          );
      await tester.pumpAndSettle();

      expect(find.text('Location setup is required'), findsOneWidget);
      expect(
        find.textContaining('By selecting “I Agree,”', findRichText: true),
        findsNothing,
      );
      expect(gateway.requestCount, 0);
    });

    testWidgets('Next requests permissions sequentially and keeps S-09 visible until complete',
        (tester) async {
      final repository = _FakeConsentRepository();
      final permissions = _FakeOnboardingPermissionGateway()
        ..cameraCompleter = Completer<String>()
        ..photosFilesCompleter = Completer<String>()
        ..notificationsCompleter = Completer<String>();
      await tester.pumpWidget(_privacyHarness(
        repository,
        onboardingPermissionGateway: permissions,
      ));
      await tester.pumpAndSettle();

      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump();
      expect(permissions.requestOrder, <String>['camera']);
      expect(find.byType(PrivacyNoticeScreen), findsOneWidget);
      expect(find.text('S-11 role home'), findsNothing);

      permissions.cameraCompleter!.complete('denied');
      await tester.pump();
      await tester.pump();
      expect(permissions.requestOrder, <String>['camera', 'photosFiles']);
      expect(find.byType(PrivacyNoticeScreen), findsOneWidget);
      expect(find.text('S-11 role home'), findsNothing);

      permissions.photosFilesCompleter!.complete('limited');
      await tester.pump();
      await tester.pump();
      expect(
        permissions.requestOrder,
        <String>['camera', 'photosFiles', 'notifications'],
      );
      expect(find.byType(PrivacyNoticeScreen), findsOneWidget);
      expect(find.text('S-11 role home'), findsNothing);

      permissions.notificationsCompleter!.complete('denied');
      await tester.pumpAndSettle();
      expect(find.text('S-11 role home'), findsOneWidget);
      expect(find.text('Denied permanently'), findsNothing);
      expect(DemoUserSession.instance.permissionResults, <String, String>{
        'camera': 'denied',
        'photosFiles': 'limited',
        'notifications': 'denied',
      });
    });

    testWidgets('denied permissions do not block navigation after all requests',
        (tester) async {
      final repository = _FakeConsentRepository();
      final permissions = _FakeOnboardingPermissionGateway()
        ..cameraResult = 'denied'
        ..photosFilesResult = 'denied'
        ..notificationsResult = 'denied';
      await tester.pumpWidget(_privacyHarness(
        repository,
        onboardingPermissionGateway: permissions,
      ));
      await tester.pumpAndSettle();

      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(permissions.requestOrder, <String>[
        'camera',
        'photosFiles',
        'notifications',
      ]);
      expect(find.text('S-11 role home'), findsOneWidget);
      expect(DemoUserSession.instance.permissionResults, <String, String>{
        'camera': 'denied',
        'photosFiles': 'denied',
        'notifications': 'denied',
      });
    });

    testWidgets('acknowledgement failure remains on S-09 and can be retried',
        (tester) async {
      final repository = _FakeConsentRepository()..submitResult = false;
      await tester.pumpWidget(_privacyHarness(repository));
      await tester.pumpAndSettle();

      final acknowledgement = find.textContaining(
        'I have read and understood the Privacy and Data Consent Agreement.',
      );
      await tester.ensureVisible(acknowledgement);
      await tester.tap(acknowledgement);
      await tester.pumpAndSettle();
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();

      expect(find.text('Acknowledgement not recorded'), findsOneWidget);
      expect(find.text('Retry acknowledgement'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
    });
  });
}
