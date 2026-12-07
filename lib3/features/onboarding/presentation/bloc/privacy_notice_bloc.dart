import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/features/onboarding/domain/repositories/consent_repository.dart';
import 'package:volt/features/onboarding/domain/repositories/location_permission_gateway.dart';
import 'package:volt/features/onboarding/domain/repositories/onboarding_permission_gateway.dart';

enum PrivacyNoticeStatus {
  initial,
  noticeRequired,
  acknowledgementSelected,
  acknowledgementPending,
  acknowledgementReceived,
  acknowledgementFailed,
  permissionRequestsPending,
  permissionRequestsCompleted,
  prerequisitesMissing,
}

enum PrivacyNoticePreviewMode {
  none,
  noticeRequired,
  acknowledgementSelected,
  acknowledgementPending,
  acknowledgementReceived,
  acknowledgementFailed,
}

class PrivacyNoticePreview {
  const PrivacyNoticePreview._();

  static PrivacyNoticePreviewMode fromEnvironment() {
    if (!kDebugMode) return PrivacyNoticePreviewMode.none;
    const String value = String.fromEnvironment('VOLT_S09_PREVIEW');
    return switch (value) {
      'selected' => PrivacyNoticePreviewMode.acknowledgementSelected,
      'pending' => PrivacyNoticePreviewMode.acknowledgementPending,
      'received' => PrivacyNoticePreviewMode.acknowledgementReceived,
      'failed' => PrivacyNoticePreviewMode.acknowledgementFailed,
      'required' => PrivacyNoticePreviewMode.noticeRequired,
      _ => PrivacyNoticePreviewMode.none,
    };
  }
}

class PrivacyNoticeState {
  const PrivacyNoticeState({
    required this.status,
    this.acknowledgementChecked = false,
    this.errorMessage,
    this.permissionRequestInProgress = false,
    this.currentPermissionLabel,
    this.permissionResults = const <String, String>{},
  });

  const PrivacyNoticeState.initial()
      : status = PrivacyNoticeStatus.initial,
        acknowledgementChecked = false,
        errorMessage = null,
        permissionRequestInProgress = false,
        currentPermissionLabel = null,
        permissionResults = const <String, String>{};

  final PrivacyNoticeStatus status;
  final bool acknowledgementChecked;
  final String? errorMessage;
  final bool permissionRequestInProgress;
  final String? currentPermissionLabel;
  final Map<String, String> permissionResults;

  PrivacyNoticeState copyWith({
    PrivacyNoticeStatus? status,
    bool? acknowledgementChecked,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? permissionRequestInProgress,
    String? currentPermissionLabel,
    bool clearCurrentPermissionLabel = false,
    Map<String, String>? permissionResults,
  }) {
    return PrivacyNoticeState(
      status: status ?? this.status,
      acknowledgementChecked:
          acknowledgementChecked ?? this.acknowledgementChecked,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      permissionRequestInProgress:
          permissionRequestInProgress ?? this.permissionRequestInProgress,
      currentPermissionLabel: clearCurrentPermissionLabel
          ? null
          : currentPermissionLabel ?? this.currentPermissionLabel,
      permissionResults: permissionResults ?? this.permissionResults,
    );
  }
}

sealed class PrivacyNoticeEvent {
  const PrivacyNoticeEvent();
}

class PrivacyNoticeInitialised extends PrivacyNoticeEvent {
  const PrivacyNoticeInitialised();
}

class PrivacyNoticePrerequisitesRefreshRequested extends PrivacyNoticeEvent {
  const PrivacyNoticePrerequisitesRefreshRequested();
}

class PrivacyAcknowledgementSelectionChanged extends PrivacyNoticeEvent {
  const PrivacyAcknowledgementSelectionChanged(this.checked);
  final bool checked;
}

class PrivacyAcknowledgementSubmitRequested extends PrivacyNoticeEvent {
  const PrivacyAcknowledgementSubmitRequested();
}

class PrivacyAcknowledgementRetryRequested extends PrivacyNoticeEvent {
  const PrivacyAcknowledgementRetryRequested();
}

class OnboardingPermissionsRequestRequested extends PrivacyNoticeEvent {
  const OnboardingPermissionsRequestRequested();
}

class PrivacyNoticeBloc extends Bloc<PrivacyNoticeEvent, PrivacyNoticeState> {
  PrivacyNoticeBloc({
    required this.repository,
    required this.locationPermissionGateway,
    required this.onboardingPermissionGateway,
    this.previewMode = PrivacyNoticePreviewMode.none,
  }) : super(const PrivacyNoticeState.initial()) {
    on<PrivacyNoticeInitialised>(_onInitialised);
    on<PrivacyNoticePrerequisitesRefreshRequested>(
      _onPrerequisitesRefreshRequested,
    );
    on<PrivacyAcknowledgementSelectionChanged>(_onSelectionChanged);
    on<PrivacyAcknowledgementSubmitRequested>(_onSubmitRequested);
    on<PrivacyAcknowledgementRetryRequested>(_onRetryRequested);
    on<OnboardingPermissionsRequestRequested>(_onPermissionsRequestRequested);
  }

  final ConsentRepository repository;
  final LocationPermissionGateway locationPermissionGateway;
  final OnboardingPermissionGateway onboardingPermissionGateway;
  final PrivacyNoticePreviewMode previewMode;
  bool _submissionInProgress = false;
  bool _permissionsInProgress = false;

  /// Temporary demo policy identifier, based on the page-9 Figma version.
  /// Replace when VBL Legal/Privacy supplies the approved policy version.
  static const String demoPolicyVersion = 'figma-page-9-v1.2-demo';

  Future<bool> _hasS08Prerequisites() async {
    final locationConsent = await repository.readLocationConsent();
    final locationPermission =
        await locationPermissionGateway.checkRequiredLocationAccess();
    return locationConsent?.accepted == true &&
        locationPermission == LocationPermissionResult.granted;
  }

  Future<void> _onInitialised(
    PrivacyNoticeInitialised event,
    Emitter<PrivacyNoticeState> emit,
  ) async {
    if (previewMode != PrivacyNoticePreviewMode.none) {
      _emitPreviewState(emit);
      return;
    }

    try {
      if (!await _hasS08Prerequisites()) {
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.prerequisitesMissing,
        ));
        return;
      }

      final bool acknowledged = await repository.hasPrivacyAcknowledgement(
        policyVersion: demoPolicyVersion,
      );
      emit(PrivacyNoticeState(
        status: acknowledged
            ? PrivacyNoticeStatus.acknowledgementReceived
            : PrivacyNoticeStatus.noticeRequired,
        acknowledgementChecked: acknowledged,
      ));
    } catch (_) {
      emit(const PrivacyNoticeState(
        status: PrivacyNoticeStatus.prerequisitesMissing,
        errorMessage:
            'VOLT could not verify the location setup. Return to location setup and try again.',
      ));
    }
  }

  Future<void> _onPrerequisitesRefreshRequested(
    PrivacyNoticePrerequisitesRefreshRequested event,
    Emitter<PrivacyNoticeState> emit,
  ) async {
    if (previewMode != PrivacyNoticePreviewMode.none ||
        state.status == PrivacyNoticeStatus.acknowledgementPending ||
        state.status == PrivacyNoticeStatus.permissionRequestsPending ||
        _permissionsInProgress) {
      return;
    }

    try {
      if (!await _hasS08Prerequisites()) {
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.prerequisitesMissing,
        ));
        return;
      }

      final bool acknowledged = await repository.hasPrivacyAcknowledgement(
        policyVersion: demoPolicyVersion,
      );
      emit(PrivacyNoticeState(
        status: acknowledged
            ? (state.status == PrivacyNoticeStatus.permissionRequestsCompleted
                ? PrivacyNoticeStatus.permissionRequestsCompleted
                : PrivacyNoticeStatus.acknowledgementReceived)
            : (state.acknowledgementChecked
                ? PrivacyNoticeStatus.acknowledgementSelected
                : PrivacyNoticeStatus.noticeRequired),
        acknowledgementChecked: state.acknowledgementChecked || acknowledged,
        permissionResults: state.permissionResults,
      ));
    } catch (_) {
      emit(const PrivacyNoticeState(
        status: PrivacyNoticeStatus.prerequisitesMissing,
        errorMessage:
            'VOLT could not verify the current location access. Return to S-08 and check device Settings.',
      ));
    }
  }

  void _emitPreviewState(Emitter<PrivacyNoticeState> emit) {
    switch (previewMode) {
      case PrivacyNoticePreviewMode.none:
        emit(const PrivacyNoticeState.initial());
        break;
      case PrivacyNoticePreviewMode.noticeRequired:
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.noticeRequired,
        ));
        break;
      case PrivacyNoticePreviewMode.acknowledgementSelected:
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.acknowledgementSelected,
          acknowledgementChecked: true,
        ));
        break;
      case PrivacyNoticePreviewMode.acknowledgementPending:
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.acknowledgementPending,
          acknowledgementChecked: true,
        ));
        break;
      case PrivacyNoticePreviewMode.acknowledgementReceived:
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.acknowledgementReceived,
          acknowledgementChecked: true,
        ));
        break;
      case PrivacyNoticePreviewMode.acknowledgementFailed:
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.acknowledgementFailed,
          acknowledgementChecked: true,
          errorMessage: 'The privacy acknowledgement could not be recorded. Try again.',
        ));
        break;
    }
  }

  void _onSelectionChanged(
    PrivacyAcknowledgementSelectionChanged event,
    Emitter<PrivacyNoticeState> emit,
  ) {
    if (state.status == PrivacyNoticeStatus.acknowledgementPending ||
        state.status == PrivacyNoticeStatus.acknowledgementReceived ||
        state.status == PrivacyNoticeStatus.permissionRequestsPending ||
        state.status == PrivacyNoticeStatus.permissionRequestsCompleted) {
      return;
    }
    emit(state.copyWith(
      status: event.checked
          ? PrivacyNoticeStatus.acknowledgementSelected
          : PrivacyNoticeStatus.noticeRequired,
      acknowledgementChecked: event.checked,
      clearErrorMessage: true,
    ));
  }

  Future<void> _onSubmitRequested(
    PrivacyAcknowledgementSubmitRequested event,
    Emitter<PrivacyNoticeState> emit,
  ) async {
    await _submit(emit);
  }

  Future<void> _onRetryRequested(
    PrivacyAcknowledgementRetryRequested event,
    Emitter<PrivacyNoticeState> emit,
  ) async {
    await _submit(emit);
  }

  Future<void> _submit(Emitter<PrivacyNoticeState> emit) async {
    if (!state.acknowledgementChecked || _submissionInProgress) return;
    _submissionInProgress = true;

    try {
      if (!await _hasS08Prerequisites()) {
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.prerequisitesMissing,
        ));
        return;
      }

      emit(state.copyWith(
        status: PrivacyNoticeStatus.acknowledgementPending,
        clearErrorMessage: true,
      ));
      final bool acknowledged = await repository.submitPrivacyAcknowledgement(
        acknowledgedAt: DateTime.now(),
        policyVersion: demoPolicyVersion,
      );
      emit(state.copyWith(
        status: acknowledged
            ? PrivacyNoticeStatus.acknowledgementReceived
            : PrivacyNoticeStatus.acknowledgementFailed,
        acknowledgementChecked: true,
        errorMessage: acknowledged
            ? null
            : 'The privacy acknowledgement could not be recorded. Try again.',
        clearErrorMessage: acknowledged,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: PrivacyNoticeStatus.acknowledgementFailed,
        acknowledgementChecked: true,
        errorMessage:
            'The privacy acknowledgement could not be recorded. Try again.',
      ));
    } finally {
      _submissionInProgress = false;
    }
  }

  Future<void> _onPermissionsRequestRequested(
    OnboardingPermissionsRequestRequested event,
    Emitter<PrivacyNoticeState> emit,
  ) async {
    if (state.status != PrivacyNoticeStatus.acknowledgementReceived ||
        !state.acknowledgementChecked ||
        _permissionsInProgress) {
      return;
    }

    _permissionsInProgress = true;
    try {
      bool prerequisitesAvailable;
      try {
        prerequisitesAvailable = await _hasS08Prerequisites();
      } catch (_) {
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.prerequisitesMissing,
          errorMessage:
              'VOLT could not verify location setup. Return to S-08 and check device Settings.',
        ));
        return;
      }
      if (!prerequisitesAvailable) {
        emit(const PrivacyNoticeState(
          status: PrivacyNoticeStatus.prerequisitesMissing,
        ));
        return;
      }

      final Map<String, String> results = <String, String>{};
      final List<({String key, String label, Future<String> Function() request})>
          steps = <({String key, String label, Future<String> Function() request})>[
        (key: 'camera', label: 'Camera', request: onboardingPermissionGateway.requestCamera),
        (key: 'photosFiles', label: 'Photos / Files', request: onboardingPermissionGateway.requestPhotosFiles),
        (key: 'notifications', label: 'Notifications', request: onboardingPermissionGateway.requestNotifications),
      ];

      for (final step in steps) {
        if (emit.isDone) return;
        emit(state.copyWith(
          status: PrivacyNoticeStatus.permissionRequestsPending,
          permissionRequestInProgress: true,
          currentPermissionLabel: step.label,
          permissionResults: Map<String, String>.unmodifiable(results),
          clearErrorMessage: true,
        ));

        try {
          // Await each permission separately. Denied, restricted and limited
          // results are recorded and do not prevent the next OS request.
          results[step.key] = await step.request();
        } catch (_) {
          results[step.key] = 'error';
        }
      }

      if (emit.isDone) return;
      emit(state.copyWith(
        status: PrivacyNoticeStatus.permissionRequestsCompleted,
        permissionRequestInProgress: false,
        clearCurrentPermissionLabel: true,
        permissionResults: Map<String, String>.unmodifiable(results),
        clearErrorMessage: true,
      ));
    } catch (_) {
      // An unexpected orchestration error should not strand the user on S-09.
      // Preserve whatever results were collected and allow navigation onward.
      emit(state.copyWith(
        status: PrivacyNoticeStatus.permissionRequestsCompleted,
        permissionRequestInProgress: false,
        clearCurrentPermissionLabel: true,
        permissionResults: Map<String, String>.unmodifiable(<String, String>{
          ...state.permissionResults,
          'sequence': 'error',
        }),
        errorMessage:
            'One or more permission responses could not be read. You can manage them later in device Settings.',
      ));
    } finally {
      _permissionsInProgress = false;
    }
  }
}
