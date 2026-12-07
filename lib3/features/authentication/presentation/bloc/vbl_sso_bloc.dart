import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/features/authentication/domain/repositories/vbl_corporate_identity_repository.dart';

enum VblSsoStatus {
  readyForHandOff,
  connecting,
  identityVerified,
  failed,
}

enum VblSsoPreviewMode {
  none,
  ready,
  connecting,
  authenticated,
  failed,
}

/// Compile-time screen-state preview selector for S-03.
///
/// Run with --dart-define=VOLT_S03_PREVIEW=ready|connecting|authenticated|failed.
class VblSsoPreview {
  VblSsoPreview._();

  static VblSsoPreviewMode fromEnvironment() {
    const String value = String.fromEnvironment('VOLT_S03_PREVIEW');
    switch (value) {
      case 'ready':
        return VblSsoPreviewMode.ready;
      case 'connecting':
        return VblSsoPreviewMode.connecting;
      case 'authenticated':
        return VblSsoPreviewMode.authenticated;
      case 'failed':
        return VblSsoPreviewMode.failed;
      default:
        return VblSsoPreviewMode.none;
    }
  }
}

abstract class VblSsoEvent {
  const VblSsoEvent();
}

class VblSsoSignInRequested extends VblSsoEvent {
  const VblSsoSignInRequested();
}

class VblSsoState {
  const VblSsoState({required this.status});

  final VblSsoStatus status;

}

class VblSsoBloc extends Bloc<VblSsoEvent, VblSsoState> {
  VblSsoBloc({
    required this.repository,
    VblSsoPreviewMode previewMode = VblSsoPreviewMode.none,
  }) : super(
          VblSsoState(
            status: _initialStatus(previewMode),
          ),
        ) {
    on<VblSsoSignInRequested>(_onSignInRequested);
  }

  final VblCorporateIdentityRepository repository;

  static VblSsoStatus _initialStatus(VblSsoPreviewMode mode) {
    switch (mode) {
      case VblSsoPreviewMode.connecting:
        return VblSsoStatus.connecting;
      case VblSsoPreviewMode.authenticated:
        return VblSsoStatus.identityVerified;
      case VblSsoPreviewMode.failed:
        return VblSsoStatus.failed;
      case VblSsoPreviewMode.none:
      case VblSsoPreviewMode.ready:
        return VblSsoStatus.readyForHandOff;
    }
  }

  Future<void> _onSignInRequested(
    VblSsoSignInRequested event,
    Emitter<VblSsoState> emit,
  ) async {
    if (state.status != VblSsoStatus.readyForHandOff &&
        state.status != VblSsoStatus.failed) {
      return;
    }

    emit(const VblSsoState(status: VblSsoStatus.connecting));

    // Keep the failed preview deterministic when the user taps Retry.
    // The normal demo path returns a successful identity verification.
    final VblCorporateIdentityOutcome outcome =
        await repository.beginCorporateSignIn();

    emit(
      VblSsoState(
        status: outcome == VblCorporateIdentityOutcome.verified
            ? VblSsoStatus.identityVerified
            : VblSsoStatus.failed,
      ),
    );
  }
}
