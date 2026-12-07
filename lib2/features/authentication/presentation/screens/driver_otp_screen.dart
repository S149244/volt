import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/constants/app_assets.dart';
import 'package:volt/core/constants/string_constant.dart';
import 'package:volt/core/mock_data/mock_demo_accounts.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/core/widgets/app_status_message.dart';
import 'package:volt/features/authentication/presentation/bloc/driver_otp_bloc.dart';

/// S-05 — Driver mobile-number and OTP authentication.
///
/// The current build uses a mock identity repository. No authenticated session
/// is created until the OTP verification result is successful.
class DriverOtpScreen extends StatefulWidget {
  const DriverOtpScreen({super.key});

  @override
  State<DriverOtpScreen> createState() => _DriverOtpScreenState();
}

class _DriverOtpScreenState extends State<DriverOtpScreen> {
  late final TextEditingController _mobileController;
  late final TextEditingController _otpController;
  late final FocusNode _mobileFocusNode;

  @override
  void initState() {
    super.initState();
    final DriverOtpState initialState = context.read<DriverOtpBloc>().state;
    _mobileController = TextEditingController(
      text: initialState.mobileNumber,
    );
    _otpController = TextEditingController(text: initialState.otp);
    _mobileFocusNode = FocusNode()..addListener(_onMobileFocusChanged);
  }

  void _onMobileFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _mobileFocusNode.removeListener(_onMobileFocusChanged);
    _mobileFocusNode.dispose();
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DriverOtpBloc, DriverOtpState>(
      listener: (context, state) {
        // Keep controller values in sync with BLoC resets (e.g. changing the
        // registered mobile number after an OTP was requested). Without this,
        // an old OTP can remain hidden in the TextField controller.
        if (_mobileController.text != state.mobileNumber) {
          _mobileController.value = TextEditingValue(
            text: state.mobileNumber,
            selection: TextSelection.collapsed(
              offset: state.mobileNumber.length,
            ),
          );
        }
        if (_otpController.text != state.otp) {
          _otpController.value = TextEditingValue(
            text: state.otp,
            selection: TextSelection.collapsed(offset: state.otp.length),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double contentWidth = constraints.maxWidth > 430
                  ? 430
                  : constraints.maxWidth;

              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: contentWidth,
                  height: constraints.maxHeight,
                  child: BlocBuilder<DriverOtpBloc, DriverOtpState>(
                    builder: (context, state) {
                      final bool useTwoActions =
                          state.hasSentOtp &&
                          state.status != DriverOtpStatus.sendingOtp &&
                          state.status != DriverOtpStatus.sendFailed &&
                          state.status != DriverOtpStatus.verified;

                      return Column(
                        children: [
                          const _VoltIdentityHeader(),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Driver sign-in',
                                    style: AppTypography.section.copyWith(
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Use the mobile number registered to your Driver account.',
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.slate,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _MobileNumberField(
                                    controller: _mobileController,
                                    focusNode: _mobileFocusNode,
                                    state: state,
                                  ),
                                  if (state.isOtpVisible) ...[
                                    const SizedBox(height: 16),
                                    _OtpCodeSection(
                                      controller: _otpController,
                                      state: state,
                                    ),
                                  ],
                                  if (_showStatusBanner(state.status)) ...[
                                    const SizedBox(height: 16),
                                    _DriverOtpStatusBanner(status: state.status),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          _DriverOtpActions(
                            state: state,
                            useTwoActions: useTwoActions,
                            onSend: () {
                              _mobileFocusNode.unfocus();
                              context
                                  .read<DriverOtpBloc>()
                                  .add(const DriverOtpSendRequested());
                            },
                            onVerify: () {
                              context
                                  .read<DriverOtpBloc>()
                                  .add(const DriverOtpVerifyRequested());
                            },
                            onResend: () {
                              _otpController.clear();
                              context
                                  .read<DriverOtpBloc>()
                                  .add(const DriverOtpResendRequested());
                            },
                            onContinue: () {
                              DemoUserSession.instance.signIn(
                                MockDemoAccounts.driver.toAuthenticatedUser(),
                              );
                              context.go('/sign-in/location-consent');
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _showStatusBanner(DriverOtpStatus status) {
    return status == DriverOtpStatus.sendingOtp ||
        status == DriverOtpStatus.sendFailed ||
        status == DriverOtpStatus.verified;
  }
}

class _VoltIdentityHeader extends StatelessWidget {
  const _VoltIdentityHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Image.asset(
              AppAssets.voltLogo,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.local_shipping_outlined,
                  size: 22,
                  color: AppColors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VOLT',
                    style: AppTypography.body.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    StringConstant.appDescription,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileNumberField extends StatelessWidget {
  const _MobileNumberField({
    required this.controller,
    required this.focusNode,
    required this.state,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final DriverOtpState state;

  @override
  Widget build(BuildContext context) {
    final bool hasError =
        state.status == DriverOtpStatus.invalidMobileNumber;
    final String? helperText = hasError
        ? 'Enter a valid registered mobile number.'
        : null;
    final bool shouldMaskNumber =
        !focusNode.hasFocus && controller.text.length == 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Registered mobile number',
          style: AppTypography.label.copyWith(color: AppColors.charcoal),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 52,
          child: Stack(
            children: [
              TextField(
                key: const ValueKey<String>('s05_mobile_number'),
                controller: controller,
                focusNode: focusNode,
                enabled: state.isMobileEditable,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                autocorrect: false,
                enableSuggestions: false,
                style: AppTypography.body.copyWith(
                  color: shouldMaskNumber
                      ? Colors.transparent
                      : AppColors.charcoal,
                ),
                onChanged: (value) => context
                    .read<DriverOtpBloc>()
                    .add(DriverMobileNumberChanged(value)),
                decoration: _driverFieldDecoration(
                  hasError: hasError,
                  hintText: hasError && controller.text.isEmpty
                      ? 'Incomplete number'
                      : null,
                  prefix: Padding(
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: Text(
                      '+91',
                      style: AppTypography.body.copyWith(
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                  suffixIcon: hasError
                      ? const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.navy,
                            size: 22,
                          ),
                        )
                      : null,
                ),
              ),
              if (shouldMaskNumber)
                Positioned(
                  left: 54,
                  right: hasError ? 48 : 12,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '•••••• ${controller.text.substring(6)}',
                        style: AppTypography.body.copyWith(
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: AppTypography.caption.copyWith(color: AppColors.navy),
          ),
        ],
      ],
    );
  }
}

class _OtpCodeSection extends StatelessWidget {
  const _OtpCodeSection({
    required this.controller,
    required this.state,
  });

  final TextEditingController controller;
  final DriverOtpState state;

  @override
  Widget build(BuildContext context) {
    final bool hasError = state.status == DriverOtpStatus.invalidOtp ||
        state.status == DriverOtpStatus.expiredOtp ||
        state.status == DriverOtpStatus.verificationFailed ||
        state.status == DriverOtpStatus.otpRequired;

    final String? helperText;
    switch (state.status) {
      case DriverOtpStatus.invalidOtp:
        helperText = 'Invalid OTP. Check the code and try again.';
        break;
      case DriverOtpStatus.verificationFailed:
        helperText = 'Unable to verify OTP. Check your connection and retry.';
        break;
      case DriverOtpStatus.expiredOtp:
        helperText = 'This OTP has expired. Request a new code.';
        break;
      case DriverOtpStatus.otpResent:
        helperText = 'A new OTP was sent. Enter the latest code.';
        break;
      case DriverOtpStatus.otpRequired:
        helperText = 'Enter the six-digit OTP.';
        break;
      case DriverOtpStatus.verified:
        helperText = 'OTP verified.';
        break;
      default:
        helperText = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 16),
          child: Text(
            'Six-digit OTP',
            style: AppTypography.label.copyWith(color: AppColors.charcoal),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: SizedBox(
            height: 52,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const double gap = 4;
                final double cellWidth = constraints.maxWidth >= 308
                    ? 48
                    : (constraints.maxWidth - gap * 5) / 6;

                return Stack(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: List<Widget>.generate(6, (index) {
                        final bool hasDigit = index < state.otp.length;
                        final Color borderColor = hasError
                            ? AppColors.navy
                            : (state.status == DriverOtpStatus.otpEntered ||
                                    state.status == DriverOtpStatus.verified
                                ? AppColors.primary
                                : AppColors.grey);
                        final double borderWidth = hasError ? 2 : 1;

                        return Padding(
                          padding: EdgeInsets.only(
                            right: index == 5 ? 0 : gap,
                          ),
                          child: Container(
                            width: cellWidth,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.field),
                              border: Border.all(
                                color: borderColor,
                                width: borderWidth,
                              ),
                            ),
                            child: Text(
                              hasDigit ? '•' : '—',
                              style: AppTypography.body.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    Positioned.fill(
                      child: Semantics(
                        label: 'Six-digit OTP',
                        textField: true,
                        child: TextField(
                          key: const ValueKey<String>('s05_otp'),
                          controller: controller,
                          enabled: state.isOtpEditable,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          autocorrect: false,
                          enableSuggestions: false,
                          style: const TextStyle(
                            color: Colors.transparent,
                            fontSize: 1,
                            height: 1,
                          ),
                          cursorColor: Colors.transparent,
                          onChanged: (value) => context
                              .read<DriverOtpBloc>()
                              .add(DriverOtpCodeChanged(value)),
                          onSubmitted: (_) => context
                              .read<DriverOtpBloc>()
                              .add(const DriverOtpVerifyRequested()),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              helperText,
              style: AppTypography.label.copyWith(
                color: state.status == DriverOtpStatus.verified
                    ? AppColors.slate
                    : (hasError ? AppColors.navy : AppColors.slate),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}

class _DriverOtpStatusBanner extends StatelessWidget {
  const _DriverOtpStatusBanner({required this.status});

  final DriverOtpStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == DriverOtpStatus.sendingOtp) {
      return const AppStatusMessage(
        title: 'Sending OTP',
        icon: Icons.info_outline,
        tone: AppStatusMessageTone.info,
        minimumHeight: 58,
      );
    }

    if (status == DriverOtpStatus.sendFailed) {
      return const AppStatusMessage(
        title: 'Unable to send OTP',
        message: 'Your OTP request could not be completed. Check the number and retry.',
        icon: Icons.error_outline,
        tone: AppStatusMessageTone.error,
        minimumHeight: 90,
      );
    }

    if (status == DriverOtpStatus.verified) {
      return const AppStatusMessage(
        title: 'Mobile number verified',
        message: 'Continue to mandatory location consent.',
        icon: Icons.check_circle_outline,
        tone: AppStatusMessageTone.success,
        minimumHeight: 90,
      );
    }

    return const SizedBox.shrink();
  }
}

class _DriverOtpActions extends StatelessWidget {
  const _DriverOtpActions({
    required this.state,
    required this.useTwoActions,
    required this.onSend,
    required this.onVerify,
    required this.onResend,
    required this.onContinue,
  });

  final DriverOtpState state;
  final bool useTwoActions;
  final VoidCallback onSend;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    if (useTwoActions) {
      return SizedBox(
        height: 152,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const ValueKey<String>('s05_verify_otp'),
                  onPressed: state.canVerifyOtp ? onVerify : null,
                  style: _primaryButtonStyle(),
                  child: state.status == DriverOtpStatus.verifyingOtp
                      ? const _LoadingButtonContent(label: 'Verifying…')
                      : const Text('Verify OTP'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  key: const ValueKey<String>('s05_resend_otp'),
                  onPressed: state.canResendOtp ? onResend : null,
                  style: _secondaryButtonStyle(),
                  child: const Text('Resend OTP'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bool isVerified = state.status == DriverOtpStatus.verified;
    final bool isSending = state.status == DriverOtpStatus.sendingOtp;
    final String buttonLabel;
    final VoidCallback? onPressed;

    if (isVerified) {
      buttonLabel = 'Continue to location consent';
      onPressed = onContinue;
    } else if (isSending) {
      buttonLabel = 'Sending…';
      onPressed = null;
    } else if (state.status == DriverOtpStatus.sendFailed) {
      buttonLabel = 'Retry send OTP';
      onPressed = onSend;
    } else {
      buttonLabel = 'Send OTP';
      onPressed = state.canSendOtp ? onSend : null;
    }

    return SizedBox(
      height: 84,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const ValueKey<String>('s05_primary_action'),
            onPressed: onPressed,
            style: _primaryButtonStyle(),
            child: isSending
                ? const _LoadingButtonContent(label: 'Sending…')
                : Text(buttonLabel),
          ),
        ),
      ),
    );
  }
}

class _LoadingButtonContent extends StatelessWidget {
  const _LoadingButtonContent({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.white,
          ),
        ),
        const SizedBox(width: 12),
        Text(label),
      ],
    );
  }
}

ButtonStyle _primaryButtonStyle() {
  return ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.white,
    disabledBackgroundColor: AppColors.mist,
    disabledForegroundColor: AppColors.charcoal,
    elevation: 0,
    textStyle: AppTypography.label.copyWith(color: AppColors.white),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
    ),
  );
}

ButtonStyle _secondaryButtonStyle() {
  return OutlinedButton.styleFrom(
    foregroundColor: AppColors.navy,
    disabledForegroundColor: AppColors.slate,
    side: const BorderSide(color: AppColors.navy, width: 1.5),
    textStyle: AppTypography.label.copyWith(color: AppColors.navy),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
    ),
  );
}

InputDecoration _driverFieldDecoration({
  required bool hasError,
  String? hintText,
  Widget? prefix,
  Widget? suffixIcon,
}) {
  final Color borderColor = hasError ? AppColors.navy : AppColors.grey;
  final double borderWidth = hasError ? 2 : 1;

  return InputDecoration(
    prefixIcon: prefix,
    prefixIconConstraints: const BoxConstraints(minWidth: 54),
    suffixIcon: suffixIcon,
    hintText: hintText,
    hintStyle: AppTypography.body.copyWith(color: AppColors.charcoal),
    suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    filled: true,
    fillColor: AppColors.white,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide(color: borderColor, width: borderWidth),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide(color: borderColor, width: borderWidth),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide(
        color: hasError ? AppColors.navy : AppColors.primary,
        width: 2,
      ),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide(color: AppColors.grey, width: 1),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: const BorderSide(color: AppColors.navy, width: 2),
    ),
  );
}
