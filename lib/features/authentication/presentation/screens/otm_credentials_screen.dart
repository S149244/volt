import 'package:flutter/foundation.dart' show kDebugMode;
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
import 'package:volt/features/authentication/presentation/bloc/otm_credentials_bloc.dart';

/// S-04 — OTM username and password authentication.
///
/// The credentials are sent only to the mock repository in this demo build.
/// Production integration must replace that repository with the approved
/// middleware-backed OTM identity endpoint.
class OtmCredentialsScreen extends StatefulWidget {
  const OtmCredentialsScreen({super.key});

  @override
  State<OtmCredentialsScreen> createState() => _OtmCredentialsScreenState();
}

class _OtmCredentialsScreenState extends State<OtmCredentialsScreen> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    final OtmCredentialsState initialState =
        context.read<OtmCredentialsBloc>().state;
    _usernameController = TextEditingController(text: initialState.username);
    _passwordController = TextEditingController(text: initialState.password);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                child: BlocBuilder<OtmCredentialsBloc, OtmCredentialsState>(
                  builder: (context, state) {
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
                                  'Sign in to VOLT',
                                  style: AppTypography.section.copyWith(
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Use the account created by your OTM administrator.',
                                  style: AppTypography.body.copyWith(
                                    color: AppColors.slate,
                                  ),
                                ),
                                if (kDebugMode) ...[
                                  const SizedBox(height: 16),
                                  _DemoOtmAccountPicker(
                                    selectedUsername: state.username,
                                    enabled: state.canEdit,
                                    onSelected: _selectDemoAccount,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                _UsernameField(
                                  controller: _usernameController,
                                  state: state,
                                ),
                                const SizedBox(height: 16),
                                _PasswordField(
                                  controller: _passwordController,
                                  state: state,
                                ),
                                if (_showStatusBanner(state.status)) ...[
                                  const SizedBox(height: 16),
                                  _OtmStatusBanner(status: state.status),
                                ],
                              ],
                            ),
                          ),
                        ),
                        _OtmActions(
                          status: state.status,
                          onContinue: () {
                            final MockDemoAccount? account =
                                MockDemoAccounts.findOtm(state.username);
                            if (account == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No mock role is mapped to this account.'),
                                ),
                              );
                              return;
                            }
                            DemoUserSession.instance.signIn(
                              account.toAuthenticatedUser(),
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
    );
  }

  void _selectDemoAccount(MockDemoAccount account) {
    _usernameController.text = account.username;
    _passwordController.text = account.password;
    final OtmCredentialsBloc bloc = context.read<OtmCredentialsBloc>();
    bloc.add(OtmUsernameChanged(account.username));
    bloc.add(OtmPasswordChanged(account.password));
    setState(() {});
  }

  bool _showStatusBanner(OtmCredentialsStatus status) {
    return status == OtmCredentialsStatus.invalidCredentials ||
        status == OtmCredentialsStatus.accountLocked ||
        status == OtmCredentialsStatus.accountInactive ||
        status == OtmCredentialsStatus.networkFailed ||
        status == OtmCredentialsStatus.authenticated;
  }
}

class _DemoOtmAccountPicker extends StatelessWidget {
  const _DemoOtmAccountPicker({
    required this.selectedUsername,
    required this.enabled,
    required this.onSelected,
  });

  final String selectedUsername;
  final bool enabled;
  final ValueChanged<MockDemoAccount> onSelected;

  @override
  Widget build(BuildContext context) {
    final String? selectedValue = MockDemoAccounts.findOtm(selectedUsername)?.username;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Demo OTM account (testing only)',
          style: AppTypography.label.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const ValueKey<String>('s04_demo_account_picker'),
          initialValue: selectedValue,
          isExpanded: true,
          decoration: _fieldDecoration(
            hintText: 'Choose a role to test',
            hasError: false,
          ),
          items: MockDemoAccounts.otmAccounts
              .map(
                (account) => DropdownMenuItem<String>(
                  value: account.username,
                  child: Text(
                    '${account.displayName} — ${account.roles.first.displayName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: enabled ? (username) {
            if (username == null) return;
            final MockDemoAccount? account = MockDemoAccounts.findOtm(username);
            if (account != null) onSelected(account);
          } : null,
        ),
      ],
    );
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

class _UsernameField extends StatelessWidget {
  const _UsernameField({
    required this.controller,
    required this.state,
  });

  final TextEditingController controller;
  final OtmCredentialsState state;

  @override
  Widget build(BuildContext context) {
    final bool isRequiredError =
        state.status == OtmCredentialsStatus.requiredFieldsMissing &&
            state.username.trim().isEmpty;
    final bool isInvalid =
        state.status == OtmCredentialsStatus.invalidCredentials;
    final bool hasError = isRequiredError || isInvalid;

    String? helperText;
    if (isRequiredError) {
      helperText = 'Username is required.';
    } else if (isInvalid) {
      helperText = 'OTM-managed identity';
    }

    return _LabeledFieldGroup(
      label: 'Username',
      inputHeight: 52,
      helperText: helperText,
      child: TextField(
        key: const ValueKey<String>('s04_username'),
        controller: controller,
        enabled: state.canEdit,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        enableSuggestions: false,
        style: AppTypography.body.copyWith(color: AppColors.charcoal),
        onChanged: (value) => context
            .read<OtmCredentialsBloc>()
            .add(OtmUsernameChanged(value)),
        onSubmitted: (_) => context
            .read<OtmCredentialsBloc>()
            .add(const OtmSignInRequested()),
        decoration: _fieldDecoration(
          hintText: 'Enter username',
          hasError: hasError,
          suffixIcon: hasError
              ? const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.navy,
                  size: 22,
                )
              : null,
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.state,
  });

  final TextEditingController controller;
  final OtmCredentialsState state;

  @override
  Widget build(BuildContext context) {
    final bool isRequiredError =
        state.status == OtmCredentialsStatus.requiredFieldsMissing &&
            state.password.isEmpty;
    final bool isInvalid =
        state.status == OtmCredentialsStatus.invalidCredentials;
    final bool hasError = isRequiredError || isInvalid;

    String helperText = 'Contact your administrator for password help.';
    if (isRequiredError) {
      helperText = 'Password is required.';
    }

    return _LabeledFieldGroup(
      label: 'Password',
      inputHeight: 74,
      helperText: helperText,
      child: TextField(
        key: const ValueKey<String>('s04_password'),
        controller: controller,
        // Keep the visibility control interactive even when the credentials
        // themselves are read-only (for example, a locked/authenticated state).
        readOnly: !state.canEdit,
        obscureText: !state.isPasswordVisible,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,
        style: AppTypography.body.copyWith(color: AppColors.charcoal),
        onChanged: (value) => context
            .read<OtmCredentialsBloc>()
            .add(OtmPasswordChanged(value)),
        onSubmitted: (_) => context
            .read<OtmCredentialsBloc>()
            .add(const OtmSignInRequested()),
        decoration: _fieldDecoration(
          hintText: 'Enter password',
          hasError: hasError,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const ValueKey<String>('s04_toggle_password'),
                tooltip: state.isPasswordVisible
                    ? 'Hide password'
                    : 'Show password',
                onPressed: () => context
                    .read<OtmCredentialsBloc>()
                    .add(const OtmPasswordVisibilityToggled()),
                icon: Icon(
                  state.isPasswordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.slate,
                  size: 22,
                ),
              ),
              if (hasError)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.navy,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledFieldGroup extends StatelessWidget {
  const _LabeledFieldGroup({
    required this.label,
    required this.inputHeight,
    required this.child,
    this.helperText,
  });

  final String label;
  final double inputHeight;
  final Widget child;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(color: AppColors.charcoal),
        ),
        const SizedBox(height: 8),
        SizedBox(height: inputHeight, child: child),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: AppTypography.caption.copyWith(
              color: label == 'Username' &&
                      helperText == 'OTM-managed identity'
                  ? AppColors.navy
                  : AppColors.charcoal,
            ),
          ),
        ],
      ],
    );
  }
}

InputDecoration _fieldDecoration({
  required String hintText,
  required bool hasError,
  Widget? suffixIcon,
}) {
  final Color borderColor = hasError ? AppColors.navy : AppColors.grey;
  final double borderWidth = hasError ? 2 : 1;

  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTypography.body.copyWith(color: AppColors.slate),
    filled: true,
    fillColor: AppColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    suffixIcon: suffixIcon,
    suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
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
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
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

class _OtmStatusBanner extends StatelessWidget {
  const _OtmStatusBanner({required this.status});

  final OtmCredentialsStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case OtmCredentialsStatus.invalidCredentials:
        return const AppStatusMessage(
          title: 'Credentials not accepted',
          message: 'Check your username and password.',
          icon: Icons.error_outline,
          tone: AppStatusMessageTone.error,
          minimumHeight: 90,
        );
      case OtmCredentialsStatus.accountLocked:
        return const AppStatusMessage(
          title: 'Account locked',
          message: 'Contact the authorised OTM administrator. '
              'VOLT cannot change account status.',
          icon: Icons.lock_outline,
          tone: AppStatusMessageTone.error,
          minimumHeight: 110,
        );
      case OtmCredentialsStatus.accountInactive:
        return const AppStatusMessage(
          title: 'Account inactive',
          message: 'Contact the authorised OTM administrator. '
              'VOLT cannot change account status.',
          icon: Icons.lock_outline,
          tone: AppStatusMessageTone.error,
          minimumHeight: 110,
        );
      case OtmCredentialsStatus.networkFailed:
        return const AppStatusMessage(
          title: 'Unable to connect',
          message: 'Your sign-in has not completed. Retry when connected.',
          icon: Icons.error_outline,
          tone: AppStatusMessageTone.error,
          minimumHeight: 110,
        );
      case OtmCredentialsStatus.authenticated:
        return const AppStatusMessage(
          title: 'Identity verified',
          message: 'Continue to location consent. Operational access remains '
              'subject to your OTM-authorised role and carrier/plant scope.',
          icon: Icons.check_circle_outline,
          tone: AppStatusMessageTone.success,
          minimumHeight: 110,
        );
      case OtmCredentialsStatus.ready:
      case OtmCredentialsStatus.requiredFieldsMissing:
      case OtmCredentialsStatus.submitting:
        return const SizedBox.shrink();
    }
  }
}

class _OtmActions extends StatelessWidget {
  const _OtmActions({required this.status, required this.onContinue});

  final OtmCredentialsStatus status;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final bool isBusy = status == OtmCredentialsStatus.submitting;
    final bool isDisabled =
        status == OtmCredentialsStatus.requiredFieldsMissing ||
            status == OtmCredentialsStatus.accountLocked ||
            status == OtmCredentialsStatus.accountInactive;

    String label = 'Sign in';
    if (status == OtmCredentialsStatus.submitting) {
      label = 'Signing in...';
    } else if (status == OtmCredentialsStatus.networkFailed) {
      label = 'Retry sign-in';
    } else if (status == OtmCredentialsStatus.authenticated) {
      label = 'Continue to location consent';
    }

    return SizedBox(
      height: 152,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          children: [
            SizedBox(
              height: 52,
              width: double.infinity,
              child: Material(
                color: isDisabled ? AppColors.mist : AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadii.field),
                child: InkWell(
                  key: const ValueKey<String>('s04_sign_in'),
                  onTap: isDisabled || isBusy
                      ? null
                      : () {
                          if (status == OtmCredentialsStatus.authenticated) {
                            onContinue();
                          } else {
                            context
                                .read<OtmCredentialsBloc>()
                                .add(const OtmSignInRequested());
                          }
                        },
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  child: Center(
                    child: isBusy
                        ? Row(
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
                              Flexible(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : isDisabled
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_outline,
                                    size: 20,
                                    color: AppColors.slate,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    label,
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.charcoal,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                label,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: TextButton(
                key: const ValueKey<String>('s04_back_to_methods'),
                onPressed: () => context.go('/sign-in'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                ),
                child: Text(
                  'Back to sign-in methods',
                  style: AppTypography.body.copyWith(color: AppColors.navy),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
