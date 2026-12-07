import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/features/onboarding/domain/repositories/consent_repository.dart';
import 'package:volt/features/onboarding/domain/repositories/location_permission_gateway.dart';

enum LocationConsentStatus {
  initial,
  consentRequired,
  consentAccepted,
  permissionRequestPending,
  permissionDenied,
  permissionPermanentlyDenied,
  permissionRestricted,
  backgroundAccessRequired,
  locationAccessGranted,
}

enum LocationConsentPreviewMode {
  none,
  consentRequired,
  consentAccepted,
  consentDeclined,
  permissionRequestPending,
  permissionDenied,
  permissionPermanentlyDenied,
  permissionRestricted,
  backgroundAccessRequired,
  locationAccessGranted,
}

class LocationConsentPreview {
  const LocationConsentPreview._();

  static LocationConsentPreviewMode fromEnvironment() {
    if (!kDebugMode) return LocationConsentPreviewMode.none;
    const String value = String.fromEnvironment('VOLT_S08_PREVIEW');
    return switch (value) {
      'consent-accepted' => LocationConsentPreviewMode.consentAccepted,
      'consent-declined' => LocationConsentPreviewMode.consentDeclined,
      'permission-request-pending' =>
        LocationConsentPreviewMode.permissionRequestPending,
      'permission-denied' => LocationConsentPreviewMode.permissionDenied,
      'permission-permanently-denied' =>
        LocationConsentPreviewMode.permissionPermanentlyDenied,
      'permission-restricted' => LocationConsentPreviewMode.permissionRestricted,
      'background-access-required' =>
        LocationConsentPreviewMode.backgroundAccessRequired,
      'location-access-granted' =>
        LocationConsentPreviewMode.locationAccessGranted,
      'consent-required' => LocationConsentPreviewMode.consentRequired,
      _ => LocationConsentPreviewMode.none,
    };
  }
}

class LocationConsentState {
  const LocationConsentState({
    required this.status,
    this.consentChecked = false,
    this.consentRecordedAt,
    this.errorMessage,
    this.permissionRequestInProgress = false,
  });

  const LocationConsentState.initial()
      : status = LocationConsentStatus.initial,
        consentChecked = false,
        consentRecordedAt = null,
        errorMessage = null,
        permissionRequestInProgress = false;

  final LocationConsentStatus status;
  final bool consentChecked;
  final DateTime? consentRecordedAt;
  final String? errorMessage;
  final bool permissionRequestInProgress;

  bool get canRequestPermission =>
      consentChecked && status == LocationConsentStatus.consentAccepted;

  bool get canContinueToPrivacy =>
      status == LocationConsentStatus.locationAccessGranted;

  bool get canChangeConsent =>
      status == LocationConsentStatus.consentRequired ||
      status == LocationConsentStatus.consentAccepted;

  LocationConsentState copyWith({
    LocationConsentStatus? status,
    bool? consentChecked,
    DateTime? consentRecordedAt,
    bool clearConsentRecordedAt = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? permissionRequestInProgress,
  }) {
    return LocationConsentState(
      status: status ?? this.status,
      consentChecked: consentChecked ?? this.consentChecked,
      consentRecordedAt: clearConsentRecordedAt
          ? null
          : consentRecordedAt ?? this.consentRecordedAt,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      permissionRequestInProgress:
          permissionRequestInProgress ?? this.permissionRequestInProgress,
    );
  }
}

sealed class LocationConsentEvent {
  const LocationConsentEvent();
}

class LocationConsentInitialised extends LocationConsentEvent {
  const LocationConsentInitialised();
}

class LocationConsentSelectionChanged extends LocationConsentEvent {
  const LocationConsentSelectionChanged(this.checked);
  final bool checked;
}

class LocationConsentDeclined extends LocationConsentEvent {
  const LocationConsentDeclined();
}

class LocationPermissionRequestPressed extends LocationConsentEvent {
  const LocationPermissionRequestPressed();
}

class LocationPermissionSettingsPressed extends LocationConsentEvent {
  const LocationPermissionSettingsPressed();
}

class LocationPermissionStatusRefreshRequested extends LocationConsentEvent {
  const LocationPermissionStatusRefreshRequested();
}

class LocationConsentBloc
    extends Bloc<LocationConsentEvent, LocationConsentState> {
  LocationConsentBloc({
    required this.repository,
    required this.permissionGateway,
    this.previewMode = LocationConsentPreviewMode.none,
  }) : super(const LocationConsentState.initial()) {
    on<LocationConsentInitialised>(_onInitialised);
    on<LocationConsentSelectionChanged>(_onSelectionChanged);
    on<LocationConsentDeclined>(_onDeclined);
    on<LocationPermissionRequestPressed>(_onPermissionRequestPressed);
    on<LocationPermissionSettingsPressed>(_onPermissionSettingsPressed);
    on<LocationPermissionStatusRefreshRequested>(_onStatusRefreshRequested);
  }

  final ConsentRepository repository;
  final LocationPermissionGateway permissionGateway;
  final LocationConsentPreviewMode previewMode;
  bool _permissionRequestInProgress = false;

  Future<void> _onInitialised(
    LocationConsentInitialised event,
    Emitter<LocationConsentState> emit,
  ) async {
    if (previewMode != LocationConsentPreviewMode.none) {
      _emitPreviewState(emit);
      return;
    }

    try {
      final record = await repository.readLocationConsent();
      final permission =
          await permissionGateway.checkRequiredLocationAccess();
      final bool accepted = record?.accepted ?? false;

      if (accepted) {
        final bool requestStarted = record?.permissionRequestStarted ?? false;
        // If the user accepted in-app consent but has not started the native
        // request yet, preserve the explicit first-request action. Once the
        // request sequence has started, a denied state routes only to Settings
        // or a status re-check; VOLT never launches another OS prompt.
        final LocationConsentStatus status =
            !requestStarted && permission != LocationPermissionResult.granted
                ? LocationConsentStatus.consentAccepted
                : _statusForPermission(permission);
        emit(LocationConsentState(
          status: status,
          consentChecked: true,
          consentRecordedAt: record?.recordedAt,
        ));
      } else {
        emit(LocationConsentState(
          status: LocationConsentStatus.consentRequired,
          consentChecked: false,
          consentRecordedAt: record?.recordedAt,
        ));
      }
    } catch (_) {
      emit(state.copyWith(
        status: LocationConsentStatus.consentRequired,
        errorMessage: 'Unable to load the saved location-consent response.',
      ));
    }
  }

  void _emitPreviewState(Emitter<LocationConsentState> emit) {
    switch (previewMode) {
      case LocationConsentPreviewMode.none:
        emit(const LocationConsentState.initial());
        break;
      case LocationConsentPreviewMode.consentRequired:
        emit(const LocationConsentState(
          status: LocationConsentStatus.consentRequired,
        ));
        break;
      case LocationConsentPreviewMode.consentAccepted:
        emit(const LocationConsentState(
          status: LocationConsentStatus.consentAccepted,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.consentDeclined:
        emit(const LocationConsentState(
          status: LocationConsentStatus.consentRequired,
          consentChecked: false,
        ));
        break;
      case LocationConsentPreviewMode.permissionRequestPending:
        emit(const LocationConsentState(
          status: LocationConsentStatus.permissionRequestPending,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.permissionDenied:
        emit(const LocationConsentState(
          status: LocationConsentStatus.permissionDenied,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.permissionPermanentlyDenied:
        emit(const LocationConsentState(
          status: LocationConsentStatus.permissionPermanentlyDenied,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.permissionRestricted:
        emit(const LocationConsentState(
          status: LocationConsentStatus.permissionRestricted,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.backgroundAccessRequired:
        emit(const LocationConsentState(
          status: LocationConsentStatus.backgroundAccessRequired,
          consentChecked: true,
        ));
        break;
      case LocationConsentPreviewMode.locationAccessGranted:
        emit(const LocationConsentState(
          status: LocationConsentStatus.locationAccessGranted,
          consentChecked: true,
        ));
        break;
    }
  }

  Future<void> _onSelectionChanged(
    LocationConsentSelectionChanged event,
    Emitter<LocationConsentState> emit,
  ) async {
    if (!state.canChangeConsent) return;

    final DateTime now = DateTime.now();
    try {
      await repository.saveLocationConsent(
        accepted: event.checked,
        recordedAt: now,
      );
      emit(state.copyWith(
        status: event.checked
            ? LocationConsentStatus.consentAccepted
            : LocationConsentStatus.consentRequired,
        consentChecked: event.checked,
        consentRecordedAt: now,
        clearErrorMessage: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        errorMessage: 'Your location-consent response could not be saved. Try again.',
      ));
    }
  }

  Future<void> _onDeclined(
    LocationConsentDeclined event,
    Emitter<LocationConsentState> emit,
  ) async {
    final DateTime now = DateTime.now();
    try {
      await repository.saveLocationConsent(accepted: false, recordedAt: now);
      emit(state.copyWith(
        status: LocationConsentStatus.consentRequired,
        consentChecked: false,
        consentRecordedAt: now,
        clearErrorMessage: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: LocationConsentStatus.consentRequired,
        consentChecked: false,
        errorMessage:
            'Your response could not be saved. Please try again or exit VOLT.',
      ));
    }
  }

  Future<void> _onPermissionRequestPressed(
    LocationPermissionRequestPressed event,
    Emitter<LocationConsentState> emit,
  ) async {
    await _requestRequiredPermission(emit);
  }

  Future<void> _requestRequiredPermission(
    Emitter<LocationConsentState> emit,
  ) async {
    final bool isRequestActionState =
        state.status == LocationConsentStatus.consentAccepted ||
            state.status == LocationConsentStatus.permissionRequestPending;
    if (!state.consentChecked ||
        !isRequestActionState ||
        _permissionRequestInProgress) {
      return;
    }

    // Set the in-flight guard before the first await. This prevents a rapid
    // double tap from racing two reads of the persisted marker and launching
    // two native permission calls.
    _permissionRequestInProgress = true;
    final DateTime now = DateTime.now();

    try {
      // The page-9 pending state exposes "View permission request". It may
      // launch the native sequence only when the persisted one-time marker is
      // still false. If the sequence already started (including after restart),
      // this action becomes a status-only refresh and can never show a second
      // OS prompt.
      final existingRecord = await repository.readLocationConsent();
      if (existingRecord?.permissionRequestStarted == true) {
        final result = await permissionGateway.checkRequiredLocationAccess();
        emit(state.copyWith(
          status: _statusForPermission(result),
          clearErrorMessage: true,
        ));
        return;
      }

      emit(state.copyWith(
        status: LocationConsentStatus.permissionRequestPending,
        permissionRequestInProgress: true,
        clearErrorMessage: true,
      ));

      // Persist the one-time request marker before invoking the OS. If the app
      // is interrupted while a native dialog/settings hand-off is active, a
      // later launch will check permission state rather than prompt again.
      await repository.saveLocationConsent(
        accepted: true,
        recordedAt: now,
        permissionRequestStarted: true,
      );

      // The in-app consent and native permission status are separate gates.
      // The native gateway requests foreground and Always/background access
      // now, within this S-08 flow. No later screen asks for location again.
      final result = await permissionGateway.requestRequiredLocationAccess();
      emit(state.copyWith(
        status: _statusForPermission(result),
        consentChecked: true,
        consentRecordedAt: now,
        permissionRequestInProgress: false,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: LocationConsentStatus.permissionDenied,
        consentChecked: true,
        consentRecordedAt: now,
        permissionRequestInProgress: false,
        errorMessage:
            'The required location permission could not be completed. Open device Settings and enable foreground and background access.',
      ));
    } finally {
      _permissionRequestInProgress = false;
    }
  }

  Future<void> _onPermissionSettingsPressed(
    LocationPermissionSettingsPressed event,
    Emitter<LocationConsentState> emit,
  ) async {
    try {
      final bool opened = await permissionGateway.openAppSettings();
      if (!opened) {
        emit(state.copyWith(
          errorMessage:
              'Device Settings could not be opened. Open VOLT Location permissions manually and enable Always/background access.',
        ));
      }
    } catch (_) {
      emit(state.copyWith(
        errorMessage:
            'Device Settings could not be opened. Open VOLT Location permissions manually and enable Always/background access.',
      ));
    }
  }

  Future<void> _onStatusRefreshRequested(
    LocationPermissionStatusRefreshRequested event,
    Emitter<LocationConsentState> emit,
  ) async {
    await _refreshRequiredPermissionStatus(emit);
  }

  Future<void> _refreshRequiredPermissionStatus(
    Emitter<LocationConsentState> emit,
  ) async {
    // Avoid racing a native permission sequence that is still in progress.
    if (_permissionRequestInProgress) return;
    try {
      final result = await permissionGateway.checkRequiredLocationAccess();
      if (!state.consentChecked) return;
      emit(state.copyWith(
        status: _statusForPermission(result),
        clearErrorMessage: true,
      ));
    } catch (_) {
      // Keep the last known state if the OS does not return permission status.
    }
  }

  LocationConsentStatus _statusForPermission(LocationPermissionResult result) {
    return switch (result) {
      LocationPermissionResult.granted =>
        LocationConsentStatus.locationAccessGranted,
      LocationPermissionResult.denied => LocationConsentStatus.permissionDenied,
      LocationPermissionResult.backgroundAccessRequired =>
        LocationConsentStatus.backgroundAccessRequired,
      LocationPermissionResult.permanentlyDenied =>
        LocationConsentStatus.permissionPermanentlyDenied,
      LocationPermissionResult.restricted =>
        LocationConsentStatus.permissionRestricted,
    };
  }
}
