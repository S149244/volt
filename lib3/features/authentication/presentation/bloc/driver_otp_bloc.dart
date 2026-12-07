import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/core/mock_data/mock_authentication_data.dart';

import 'package:volt/features/authentication/domain/repositories/driver_otp_repository.dart';

enum DriverOtpStatus {
  ready,
  invalidMobileNumber,
  sendingOtp,
  sendFailed,
  waitingForOtp,
  otpEntered,
  invalidOtp,
  verificationFailed,
  expiredOtp,
  otpResent,
  otpRequired,
  verifyingOtp,
  verified,
}

enum DriverOtpPreviewMode {
  none,
  ready,
  invalidMobileNumber,
  sendingOtp,
  sendFailed,
  waitingForOtp,
  otpEntered,
  invalidOtp,
  verificationFailed,
  expiredOtp,
  otpResent,
  verified,
}

/// Compile-time screen-state selector.
///
/// Examples:
/// --dart-define=VOLT_S05_PREVIEW=ready
/// --dart-define=VOLT_S05_PREVIEW=invalid-mobile
/// --dart-define=VOLT_S05_PREVIEW=sending
/// --dart-define=VOLT_S05_PREVIEW=send-failed
/// --dart-define=VOLT_S05_PREVIEW=waiting
/// --dart-define=VOLT_S05_PREVIEW=entered
/// --dart-define=VOLT_S05_PREVIEW=invalid-otp
/// --dart-define=VOLT_S05_PREVIEW=verify-failed
/// --dart-define=VOLT_S05_PREVIEW=expired-otp
/// --dart-define=VOLT_S05_PREVIEW=resent
/// --dart-define=VOLT_S05_PREVIEW=verified
class DriverOtpPreview {
  DriverOtpPreview._();

  static DriverOtpPreviewMode fromEnvironment() {
    const String value = String.fromEnvironment('VOLT_S05_PREVIEW');
    switch (value) {
      case 'ready':
        return DriverOtpPreviewMode.ready;
      case 'invalid-mobile':
        return DriverOtpPreviewMode.invalidMobileNumber;
      case 'sending':
        return DriverOtpPreviewMode.sendingOtp;
      case 'send-failed':
        return DriverOtpPreviewMode.sendFailed;
      case 'waiting':
        return DriverOtpPreviewMode.waitingForOtp;
      case 'entered':
        return DriverOtpPreviewMode.otpEntered;
      case 'invalid-otp':
        return DriverOtpPreviewMode.invalidOtp;
      case 'verify-failed':
        return DriverOtpPreviewMode.verificationFailed;
      case 'expired-otp':
        return DriverOtpPreviewMode.expiredOtp;
      case 'resent':
        return DriverOtpPreviewMode.otpResent;
      case 'verified':
        return DriverOtpPreviewMode.verified;
      default:
        return DriverOtpPreviewMode.none;
    }
  }
}

abstract class DriverOtpEvent {
  const DriverOtpEvent();
}

class DriverMobileNumberChanged extends DriverOtpEvent {
  const DriverMobileNumberChanged(this.value);
  final String value;
}

class DriverOtpCodeChanged extends DriverOtpEvent {
  const DriverOtpCodeChanged(this.value);
  final String value;
}

class DriverOtpSendRequested extends DriverOtpEvent {
  const DriverOtpSendRequested();
}

class DriverOtpResendRequested extends DriverOtpEvent {
  const DriverOtpResendRequested();
}

class DriverOtpVerifyRequested extends DriverOtpEvent {
  const DriverOtpVerifyRequested();
}

class DriverOtpState {
  const DriverOtpState({
    required this.mobileNumber,
    required this.otp,
    required this.status,
    this.canResend = false,
  });

  final String mobileNumber;
  final String otp;
  final DriverOtpStatus status;
  final bool canResend;

  bool get isBusy =>
      status == DriverOtpStatus.sendingOtp ||
      status == DriverOtpStatus.verifyingOtp;

  bool get hasSentOtp =>
      status == DriverOtpStatus.sendingOtp ||
      status == DriverOtpStatus.waitingForOtp ||
      status == DriverOtpStatus.otpEntered ||
      status == DriverOtpStatus.invalidOtp ||
      status == DriverOtpStatus.verificationFailed ||
      status == DriverOtpStatus.expiredOtp ||
      status == DriverOtpStatus.otpResent ||
      status == DriverOtpStatus.otpRequired ||
      status == DriverOtpStatus.verifyingOtp ||
      status == DriverOtpStatus.verified;

  bool get isOtpVisible => hasSentOtp;

  bool get isMobileValid => RegExp(r'^\d{10}$').hasMatch(mobileNumber);

  bool get canSendOtp =>
      isMobileValid && !isBusy && status != DriverOtpStatus.verified;

  bool get canVerifyOtp =>
      !isBusy &&
      status != DriverOtpStatus.expiredOtp &&
      status != DriverOtpStatus.verified &&
      hasSentOtp &&
      (otp.length == 6 || status == DriverOtpStatus.otpResent);

  bool get canResendOtp =>
      canResend &&
      !isBusy &&
      status != DriverOtpStatus.verified &&
      hasSentOtp;

  bool get isMobileEditable =>
      !isBusy && status != DriverOtpStatus.verified;

  bool get isOtpEditable =>
      hasSentOtp &&
      !isBusy &&
      status != DriverOtpStatus.expiredOtp &&
      status != DriverOtpStatus.verified;

  DriverOtpState copyWith({
    String? mobileNumber,
    String? otp,
    DriverOtpStatus? status,
    bool? canResend,
  }) {
    return DriverOtpState(
      mobileNumber: mobileNumber ?? this.mobileNumber,
      otp: otp ?? this.otp,
      status: status ?? this.status,
      canResend: canResend ?? this.canResend,
    );
  }
}

class DriverOtpBloc extends Bloc<DriverOtpEvent, DriverOtpState> {
  DriverOtpBloc({
    required this.repository,
    DriverOtpPreviewMode previewMode = DriverOtpPreviewMode.none,
  }) : super(_initialState(previewMode)) {
    on<DriverMobileNumberChanged>(_onMobileNumberChanged);
    on<DriverOtpCodeChanged>(_onOtpCodeChanged);
    on<DriverOtpSendRequested>(_onSendRequested);
    on<DriverOtpResendRequested>(_onResendRequested);
    on<DriverOtpVerifyRequested>(_onVerifyRequested);
  }

  final DriverOtpRepository repository;

  static DriverOtpState _initialState(DriverOtpPreviewMode mode) {
    const String mobile = MockAuthenticationData.driverMobileNumber;
    switch (mode) {
      case DriverOtpPreviewMode.invalidMobileNumber:
        return const DriverOtpState(
          mobileNumber: '',
          otp: '',
          status: DriverOtpStatus.invalidMobileNumber,
        );
      case DriverOtpPreviewMode.sendingOtp:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '',
          status: DriverOtpStatus.sendingOtp,
        );
      case DriverOtpPreviewMode.sendFailed:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '',
          status: DriverOtpStatus.sendFailed,
        );
      case DriverOtpPreviewMode.waitingForOtp:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '',
          status: DriverOtpStatus.waitingForOtp,
          canResend: true,
        );
      case DriverOtpPreviewMode.otpEntered:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: MockAuthenticationData.driverSuccessfulOtp,
          status: DriverOtpStatus.otpEntered,
          canResend: true,
        );
      case DriverOtpPreviewMode.invalidOtp:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '111111',
          status: DriverOtpStatus.invalidOtp,
          canResend: true,
        );
      case DriverOtpPreviewMode.verificationFailed:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: MockAuthenticationData.driverSuccessfulOtp,
          status: DriverOtpStatus.verificationFailed,
          canResend: true,
        );
      case DriverOtpPreviewMode.expiredOtp:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: MockAuthenticationData.driverExpiredOtp,
          status: DriverOtpStatus.expiredOtp,
          canResend: true,
        );
      case DriverOtpPreviewMode.otpResent:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '',
          status: DriverOtpStatus.otpResent,
          canResend: true,
        );
      case DriverOtpPreviewMode.verified:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: MockAuthenticationData.driverSuccessfulOtp,
          status: DriverOtpStatus.verified,
        );
      case DriverOtpPreviewMode.none:
      case DriverOtpPreviewMode.ready:
        return const DriverOtpState(
          mobileNumber: mobile,
          otp: '',
          status: DriverOtpStatus.ready,
        );
    }
  }

  void _onMobileNumberChanged(
    DriverMobileNumberChanged event,
    Emitter<DriverOtpState> emit,
  ) {
    if (!state.isMobileEditable) return;

    final String value = event.value.replaceAll(RegExp(r'\D'), '');
    final bool valid = RegExp(r'^\d{10}$').hasMatch(value);
    emit(
      DriverOtpState(
        mobileNumber: value,
        otp: '',
        status: valid
            ? DriverOtpStatus.ready
            : DriverOtpStatus.invalidMobileNumber,
      ),
    );
  }

  void _onOtpCodeChanged(
    DriverOtpCodeChanged event,
    Emitter<DriverOtpState> emit,
  ) {
    if (!state.isOtpEditable) return;

    final String value = event.value.replaceAll(RegExp(r'\D'), '');
    final String otp = value.length > 6 ? value.substring(0, 6) : value;
    final DriverOtpStatus nextStatus = otp.isEmpty
        ? (state.status == DriverOtpStatus.otpResent
            ? DriverOtpStatus.otpResent
            : DriverOtpStatus.waitingForOtp)
        : DriverOtpStatus.otpEntered;

    emit(state.copyWith(otp: otp, status: nextStatus));
  }

  Future<void> _onSendRequested(
    DriverOtpSendRequested event,
    Emitter<DriverOtpState> emit,
  ) async {
    if (!state.canSendOtp) {
      if (!state.isMobileValid) {
        emit(state.copyWith(status: DriverOtpStatus.invalidMobileNumber));
      }
      return;
    }

    await _sendOtp(emit, isResend: false);
  }

  Future<void> _onResendRequested(
    DriverOtpResendRequested event,
    Emitter<DriverOtpState> emit,
  ) async {
    if (!state.canResendOtp) return;
    await _sendOtp(emit, isResend: true);
  }

  Future<void> _sendOtp(
    Emitter<DriverOtpState> emit, {
    required bool isResend,
  }) async {
    final String mobileNumber = state.mobileNumber;
    emit(
      state.copyWith(
        otp: '',
        status: DriverOtpStatus.sendingOtp,
        canResend: false,
      ),
    );

    try {
      final DriverOtpSendResult result =
          await repository.sendOtp(mobileNumber: mobileNumber);
      if (result.outcome == DriverOtpSendOutcome.sent) {
        emit(
          state.copyWith(
            otp: '',
            status: isResend
                ? DriverOtpStatus.otpResent
                : DriverOtpStatus.waitingForOtp,
            canResend: result.canResend,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: DriverOtpStatus.sendFailed,
            canResend: false,
          ),
        );
      }
    } catch (_) {
      emit(
        state.copyWith(
          status: DriverOtpStatus.sendFailed,
          canResend: false,
        ),
      );
    }
  }

  Future<void> _onVerifyRequested(
    DriverOtpVerifyRequested event,
    Emitter<DriverOtpState> emit,
  ) async {
    if (!state.canVerifyOtp) return;
    if (state.otp.length != 6) {
      emit(state.copyWith(status: DriverOtpStatus.otpRequired));
      return;
    }

    final String mobileNumber = state.mobileNumber;
    final String otp = state.otp;
    emit(state.copyWith(status: DriverOtpStatus.verifyingOtp));

    try {
      final DriverOtpVerifyOutcome outcome = await repository.verifyOtp(
        mobileNumber: mobileNumber,
        otp: otp,
      );
      switch (outcome) {
        case DriverOtpVerifyOutcome.verified:
          emit(
            state.copyWith(
              status: DriverOtpStatus.verified,
              canResend: false,
            ),
          );
          break;
        case DriverOtpVerifyOutcome.invalid:
          emit(state.copyWith(status: DriverOtpStatus.invalidOtp));
          break;
        case DriverOtpVerifyOutcome.expired:
          emit(state.copyWith(status: DriverOtpStatus.expiredOtp));
          break;
      }
    } catch (_) {
      emit(state.copyWith(status: DriverOtpStatus.verificationFailed));
    }
  }
}
