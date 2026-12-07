import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/onboarding/domain/entities/location_consent_record.dart';
import 'package:volt/features/onboarding/domain/repositories/consent_repository.dart';
import 'package:volt/features/onboarding/domain/repositories/location_permission_gateway.dart';
import 'package:volt/features/onboarding/presentation/bloc/location_consent_bloc.dart';
import 'package:volt/features/onboarding/presentation/screens/location_consent_screen.dart';

class _FakeConsentRepository implements ConsentRepository {
  LocationConsentRecord? locationRecord;

  @override
  Future<LocationConsentRecord?> readLocationConsent() async => locationRecord;

  @override
  Future<void> saveLocationConsent({
    required bool accepted,
    required DateTime recordedAt,
    bool permissionRequestStarted = false,
  }) async {
    locationRecord = LocationConsentRecord(
      accepted: accepted,
      recordedAt: recordedAt,
      permissionRequestStarted: accepted && permissionRequestStarted,
    );
  }

  @override
  Future<bool> hasPrivacyAcknowledgement({required String policyVersion}) async =>
      false;

  @override
  Future<bool> submitPrivacyAcknowledgement({
    required DateTime acknowledgedAt,
    required String policyVersion,
  }) async =>
      true;
}

class _FakeLocationPermissionGateway implements LocationPermissionGateway {
  LocationPermissionResult current = LocationPermissionResult.denied;
  LocationPermissionResult requestResult = LocationPermissionResult.granted;
  int requestCount = 0;
  int checkCount = 0;
  int settingsCount = 0;
  Completer<LocationPermissionResult>? requestCompleter;

  @override
  Future<LocationPermissionResult> checkRequiredLocationAccess() async {
    checkCount++;
    return current;
  }

  @override
  Future<LocationPermissionResult> requestRequiredLocationAccess() async {
    requestCount++;
    final completer = requestCompleter;
    if (completer != null) {
      current = await completer.future;
      return current;
    }
    current = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsCount++;
    return true;
  }
}

Widget _locationHarness({
  required _FakeConsentRepository repository,
  required _FakeLocationPermissionGateway permissionGateway,
  MediaQueryData? mediaQueryData,
  LocationConsentPreviewMode previewMode = LocationConsentPreviewMode.none,
}) {
  Widget screen = BlocProvider(
    create: (_) => LocationConsentBloc(
      repository: repository,
      permissionGateway: permissionGateway,
      previewMode: previewMode,
    )..add(const LocationConsentInitialised()),
    child: const LocationConsentScreen(),
  );
  if (mediaQueryData != null) {
    screen = MediaQuery(data: mediaQueryData, child: screen);
  }
  return MaterialApp(home: screen);
}


Future<void> _acceptLocationConsent(WidgetTester tester) async {
  final consent = find.text('I consent to location-data processing');
  await tester.ensureVisible(consent);
  await tester.tap(consent);
  await tester.pumpAndSettle();
}

Future<void> _requestLocationPermission(
  WidgetTester tester, {
  String entryLabel = 'Continue to OS permission',
}) async {
  await tester.tap(find.text(entryLabel));
  await tester.pumpAndSettle();
  expect(find.text('Location for this journey'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('S-08 location consent and Always permission', () {
    testWidgets('requires in-app consent before invoking the native request',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Enable location access'), findsOneWidget);
      expect(find.text('Location Data Consent'), findsOneWidget);
      expect(find.byType(Scrollbar), findsOneWidget);
      expect(gateway.requestCount, 0);
      expect(find.text('Continue to OS permission'), findsOneWidget);

      await tester.tap(find.text('Continue to OS permission'));
      await tester.pumpAndSettle();
      expect(gateway.requestCount, 0);
      expect(find.text('Location for this journey'), findsNothing);

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(gateway.requestCount, 1);
      expect(repository.locationRecord?.accepted, isTrue);
    });

    testWidgets('foreground granted but Always denied blocks S-09',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(find.text('Always location access is required'), findsOneWidget);
      expect(find.text('Open device Settings'), findsOneWidget);
      expect(find.text('Re-check permission status'), findsOneWidget);
      expect(find.text('Continue to privacy notice'), findsNothing);
    });

    testWidgets('foreground denial keeps the user in S-08', (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.denied;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(find.text('Location permission not granted'), findsOneWidget);
      expect(find.text('Continue to privacy notice'), findsNothing);
    });

    testWidgets('permanently denied access offers Settings recovery only',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.permanentlyDenied;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(find.text('Location access is blocked'), findsOneWidget);
      expect(find.text('Open device Settings'), findsOneWidget);
      expect(find.text('Re-check permission status'), findsNothing);
      expect(find.text('Continue to privacy notice'), findsNothing);
    });

    testWidgets('Settings action opens app settings', (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);
      await tester.tap(find.text('Open device Settings'));
      await tester.pumpAndSettle();

      expect(gateway.settingsCount, 1);
    });

    testWidgets('only both permission levels enable S-09', (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.granted;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(find.text('Location access granted'), findsOneWidget);
      expect(find.text('Continue to privacy notice'), findsOneWidget);
      expect(repository.locationRecord?.accepted, isTrue);
    });

    testWidgets('rapid double tap starts only one native permission sequence',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestCompleter = Completer<LocationPermissionResult>();
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await tester.tap(find.text('Continue to OS permission'));
      await tester.tap(find.text('Continue to OS permission'));
      await tester.pump();
      await tester.pump();

      expect(gateway.requestCount, 1);
      expect(find.text('Requesting location permission...'), findsOneWidget);

      gateway.requestCompleter!.complete(
        LocationPermissionResult.backgroundAccessRequired,
      );
      await tester.pumpAndSettle();
      expect(repository.locationRecord?.permissionRequestStarted, isTrue);
    });

    testWidgets('saved consent is rechecked against Always permission on entry',
        (tester) async {
      final repository = _FakeConsentRepository()
        ..locationRecord = LocationConsentRecord(
          accepted: true,
          recordedAt: DateTime.utc(2026, 11, 19),
          permissionRequestStarted: true,
        );
      final gateway = _FakeLocationPermissionGateway()
        ..current = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(gateway.checkCount, 1);
      expect(find.text('Always location access is required'), findsOneWidget);
      expect(find.text('Continue to privacy notice'), findsNothing);
    });

    testWidgets('location consent copy is scrollable at compact size and large text',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(
        _locationHarness(
          repository: repository,
          permissionGateway: gateway,
          mediaQueryData: MediaQueryData(
            size: const Size(320, 640),
            textScaler: TextScaler.linear(1.6),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollbar), findsOneWidget);
      expect(
        find.textContaining(
          'Your location data will be processed only for authorized business purposes',
        ),
        findsOneWidget,
      );
    });

    testWidgets('pending state View permission request starts the first OS request',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
        previewMode: LocationConsentPreviewMode.permissionRequestPending,
      ));
      await tester.pumpAndSettle();

      expect(find.text('View permission request'), findsOneWidget);
      await _requestLocationPermission(
        tester,
        entryLabel: 'View permission request',
      );

      expect(gateway.requestCount, 1);
      expect(repository.locationRecord?.permissionRequestStarted, isTrue);
    });

    testWidgets('View permission request only re-checks after sequence started',
        (tester) async {
      final repository = _FakeConsentRepository()
        ..locationRecord = LocationConsentRecord(
          accepted: true,
          recordedAt: DateTime.utc(2026, 11, 19),
          permissionRequestStarted: true,
        );
      final gateway = _FakeLocationPermissionGateway()
        ..current = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
        previewMode: LocationConsentPreviewMode.permissionRequestPending,
      ));
      await tester.pumpAndSettle();

      expect(find.text('View permission request'), findsOneWidget);
      await _requestLocationPermission(
        tester,
        entryLabel: 'View permission request',
      );

      expect(gateway.requestCount, 0);
      expect(gateway.checkCount, greaterThan(0));
      expect(find.text('Always location access is required'), findsOneWidget);
    });

    testWidgets('permission status re-check never launches another OS prompt',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway()
        ..requestResult = LocationPermissionResult.backgroundAccessRequired
        ..current = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await _acceptLocationConsent(tester);
      await _requestLocationPermission(tester);

      expect(gateway.requestCount, 1);
      expect(repository.locationRecord?.permissionRequestStarted, isTrue);
      expect(find.text('Re-check permission status'), findsOneWidget);

      await tester.tap(find.text('Re-check permission status'));
      await tester.pumpAndSettle();

      expect(gateway.requestCount, 1);
      expect(gateway.checkCount, greaterThan(0));
      expect(find.text('Continue to privacy notice'), findsNothing);
    });

    testWidgets('saved accepted consent with no request started can begin once',
        (tester) async {
      final repository = _FakeConsentRepository()
        ..locationRecord = LocationConsentRecord(
          accepted: true,
          recordedAt: DateTime.utc(2026, 11, 19),
          permissionRequestStarted: false,
        );
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Continue to OS permission'), findsOneWidget);
      await _requestLocationPermission(tester);

      expect(gateway.requestCount, 1);
      expect(repository.locationRecord?.permissionRequestStarted, isTrue);
    });

    testWidgets('saved consent after a denied request does not request again',
        (tester) async {
      final repository = _FakeConsentRepository()
        ..locationRecord = LocationConsentRecord(
          accepted: true,
          recordedAt: DateTime.utc(2026, 11, 19),
          permissionRequestStarted: true,
        );
      final gateway = _FakeLocationPermissionGateway()
        ..current = LocationPermissionResult.backgroundAccessRequired;
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Open device Settings'), findsOneWidget);
      expect(find.text('Continue to OS permission'), findsNothing);
      expect(gateway.requestCount, 0);
    });

    testWidgets('decline records a negative response and does not advance',
        (tester) async {
      final repository = _FakeConsentRepository();
      final gateway = _FakeLocationPermissionGateway();
      await tester.pumpWidget(_locationHarness(
        repository: repository,
        permissionGateway: gateway,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(repository.locationRecord?.accepted, isFalse);
      expect(find.text('Continue to privacy notice'), findsNothing);
      expect(gateway.requestCount, 0);
    });
  });
}
