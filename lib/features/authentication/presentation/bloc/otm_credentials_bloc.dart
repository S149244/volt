import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/core/mock_data/mock_authentication_data.dart';

import 'package:volt/features/authentication/domain/repositories/otm_identity_repository.dart';

enum OtmCredentialsStatus {
  ready,
  requiredFieldsMissing,
  submitting,
  invalidCredentials,
  accountLocked,
  accountInactive,
  networkFailed,
  authenticated,
}

enum OtmCredentialsPreviewMode {
  none,
  ready,
  requiredFieldsMissing,
  invalidCredentials,
  accountLocked,
  accountInactive,
  networkFailed,
  authenticated,
}

/// Compile-time preview selector for the S-04 state variants.
///
/// Use --dart-define=VOLT_S04_PREVIEW=ready|required|invalid|locked|inactive|
/// network-failed|authenticated.
class OtmCredentialsPreview {
  OtmCredentialsPreview._();

  static OtmCredentialsPreviewMode fromEnvironment() {
    const String value = String.fromEnvironment('VOLT_S04_PREVIEW');
    switch (value) {
      case 'ready':
        return OtmCredentialsPreviewMode.ready;
      case 'required':
        return OtmCredentialsPreviewMode.requiredFieldsMissing;
      case 'invalid':
        return OtmCredentialsPreviewMode.invalidCredentials;
      case 'locked':
        return OtmCredentialsPreviewMode.accountLocked;
      case 'inactive':
        return OtmCredentialsPreviewMode.accountInactive;
      case 'network-failed':
        return OtmCredentialsPreviewMode.networkFailed;
      case 'authenticated':
        return OtmCredentialsPreviewMode.authenticated;
      default:
        return OtmCredentialsPreviewMode.none;
    }
  }
}

abstract class OtmCredentialsEvent {
  const OtmCredentialsEvent();
}

class OtmUsernameChanged extends OtmCredentialsEvent {
  const OtmUsernameChanged(this.value);
  final String value;
}

class OtmPasswordChanged extends OtmCredentialsEvent {
  const OtmPasswordChanged(this.value);
  final String value;
}

class OtmPasswordVisibilityToggled extends OtmCredentialsEvent {
  const OtmPasswordVisibilityToggled();
}

class OtmSignInRequested extends OtmCredentialsEvent {
  const OtmSignInRequested();
}

class OtmCredentialsState {
  const OtmCredentialsState({
    required this.username,
    required this.password,
    required this.status,
    this.isPasswordVisible = false,
  });

  final String username;
  final String password;
  final OtmCredentialsStatus status;
  final bool isPasswordVisible;

  bool get hasMissingFields =>
      username.trim().isEmpty || password.isEmpty;

  bool get isBusy => status == OtmCredentialsStatus.submitting ||
      status == OtmCredentialsStatus.authenticated;

  bool get isAccountBlocked =>
      status == OtmCredentialsStatus.accountLocked ||
      status == OtmCredentialsStatus.accountInactive;

  bool get canEdit => !isBusy && !isAccountBlocked;

  bool get canSubmit =>
      !hasMissingFields &&
      !isBusy &&
      !isAccountBlocked &&
      status != OtmCredentialsStatus.requiredFieldsMissing;

  OtmCredentialsState copyWith({
    String? username,
    String? password,
    OtmCredentialsStatus? status,
    bool? isPasswordVisible,
  }) {
    return OtmCredentialsState(
      username: username ?? this.username,
      password: password ?? this.password,
      status: status ?? this.status,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
    );
  }
}

class OtmCredentialsBloc
    extends Bloc<OtmCredentialsEvent, OtmCredentialsState> {
  factory OtmCredentialsBloc({
    required OtmIdentityRepository repository,
    OtmCredentialsPreviewMode previewMode = OtmCredentialsPreviewMode.none,
  }) {
    return OtmCredentialsBloc._(repository, previewMode);
  }

  OtmCredentialsBloc._(
    this._repository,
    OtmCredentialsPreviewMode previewMode,
  ) : super(_initialState(previewMode)) {
    on<OtmUsernameChanged>(_onUsernameChanged);
    on<OtmPasswordChanged>(_onPasswordChanged);
    on<OtmPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<OtmSignInRequested>(_onSignInRequested);
  }

  final OtmIdentityRepository _repository;

  static OtmCredentialsState _initialState(OtmCredentialsPreviewMode mode) {
    const String username = MockAuthenticationData.otmUsername;
    const String password = MockAuthenticationData.otmPassword;

    switch (mode) {
      case OtmCredentialsPreviewMode.requiredFieldsMissing:
        return const OtmCredentialsState(
          username: '',
          password: '',
          status: OtmCredentialsStatus.requiredFieldsMissing,
        );
      case OtmCredentialsPreviewMode.invalidCredentials:
        return const OtmCredentialsState(
          username: '',
          password: 'wrong-password',
          status: OtmCredentialsStatus.invalidCredentials,
        );
      case OtmCredentialsPreviewMode.accountLocked:
        return const OtmCredentialsState(
          username: '',
          password: password,
          status: OtmCredentialsStatus.accountLocked,
        );
      case OtmCredentialsPreviewMode.accountInactive:
        return const OtmCredentialsState(
          username: '',
          password: password,
          status: OtmCredentialsStatus.accountInactive,
        );
      case OtmCredentialsPreviewMode.networkFailed:
        return const OtmCredentialsState(
          username: '',
          password: password,
          status: OtmCredentialsStatus.networkFailed,
        );
      case OtmCredentialsPreviewMode.authenticated:
        return const OtmCredentialsState(
          username: username,
          password: password,
          status: OtmCredentialsStatus.authenticated,
        );
      case OtmCredentialsPreviewMode.none:
      case OtmCredentialsPreviewMode.ready:
        return const OtmCredentialsState(
          username: username,
          password: password,
          status: OtmCredentialsStatus.ready,
        );
    }
  }

  void _onUsernameChanged(
    OtmUsernameChanged event,
    Emitter<OtmCredentialsState> emit,
  ) {
    if (!state.canEdit) return;
    emit(
      state.copyWith(
        username: event.value,
        status: _editingStatus(
          state.status,
          username: event.value,
          password: state.password,
        ),
      ),
    );
  }

  void _onPasswordChanged(
    OtmPasswordChanged event,
    Emitter<OtmCredentialsState> emit,
  ) {
    if (!state.canEdit) return;
    emit(
      state.copyWith(
        password: event.value,
        status: _editingStatus(
          state.status,
          username: state.username,
          password: event.value,
        ),
      ),
    );
  }

  OtmCredentialsStatus _editingStatus(
    OtmCredentialsStatus current, {
    required String username,
    required String password,
  }) {
    if (username.trim().isEmpty || password.isEmpty) {
      return OtmCredentialsStatus.requiredFieldsMissing;
    }
    if (current == OtmCredentialsStatus.requiredFieldsMissing ||
        current == OtmCredentialsStatus.invalidCredentials) {
      return OtmCredentialsStatus.ready;
    }
    return current;
  }

  void _onPasswordVisibilityToggled(
    OtmPasswordVisibilityToggled event,
    Emitter<OtmCredentialsState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> _onSignInRequested(
    OtmSignInRequested event,
    Emitter<OtmCredentialsState> emit,
  ) async {
    if (state.isBusy || state.isAccountBlocked) return;

    if (state.hasMissingFields) {
      emit(state.copyWith(status: OtmCredentialsStatus.requiredFieldsMissing));
      return;
    }

    emit(state.copyWith(status: OtmCredentialsStatus.submitting));

    final OtmIdentityOutcome outcome = await _repository.authenticate(
      username: state.username,
      password: state.password,
    );

    final OtmCredentialsStatus nextStatus;
    switch (outcome) {
      case OtmIdentityOutcome.authenticated:
        nextStatus = OtmCredentialsStatus.authenticated;
        break;
      case OtmIdentityOutcome.invalidCredentials:
        nextStatus = OtmCredentialsStatus.invalidCredentials;
        break;
      case OtmIdentityOutcome.accountLocked:
        nextStatus = OtmCredentialsStatus.accountLocked;
        break;
      case OtmIdentityOutcome.accountInactive:
        nextStatus = OtmCredentialsStatus.accountInactive;
        break;
      case OtmIdentityOutcome.networkFailed:
        nextStatus = OtmCredentialsStatus.networkFailed;
        break;
    }

    emit(state.copyWith(status: nextStatus));
  }
}
