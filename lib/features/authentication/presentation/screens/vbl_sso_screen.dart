import 'dart:math' as math;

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
import 'package:volt/features/authentication/presentation/bloc/vbl_sso_bloc.dart';

/// S-03 — VBL corporate identity hand-off.
///
/// Corporate credentials stay with the VBL identity provider. This screen
/// starts a mocked hand-off until the approved identity endpoint is supplied.
class VblSsoScreen extends StatefulWidget {
  const VblSsoScreen({super.key});

  @override
  State<VblSsoScreen> createState() => _VblSsoScreenState();
}

class _VblSsoScreenState extends State<VblSsoScreen> {
  String _selectedVblUsername = 'multi.role@vbl.demo';

  void _continueToLocationConsent(BuildContext context) {
    final MockDemoAccount? account =
        MockDemoAccounts.findVbl(_selectedVblUsername);
    if (account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mock VBL role is mapped to this identity.')),
      );
      return;
    }
    DemoUserSession.instance.signIn(account.toAuthenticatedUser());
    context.go('/sign-in/location-consent');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The approved Figma frame is 390 px wide. Keep that as the
            // maximum content width on tablets and wide desktop previews.
            final double contentWidth = constraints.maxWidth > 390
                ? 390
                : constraints.maxWidth;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: BlocBuilder<VblSsoBloc, VblSsoState>(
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
                                  'Sign in with VBL Account',
                                  style: AppTypography.section.copyWith(
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const _SecureIdentityCard(),
                                if (kDebugMode) ...[
                                  const SizedBox(height: 16),
                                  _DemoVblIdentityPicker(
                                    selectedUsername: _selectedVblUsername,
                                    enabled: state.status == VblSsoStatus.readyForHandOff ||
                                        state.status == VblSsoStatus.failed,
                                    onChanged: (value) => setState(() {
                                      _selectedVblUsername = value;
                                    }),
                                  ),
                                ],
                                if (state.status !=
                                    VblSsoStatus.readyForHandOff) ...[
                                  const SizedBox(height: 16),
                                  _VblSsoStatusBanner(status: state.status),
                                ],
                              ],
                            ),
                          ),
                        ),
                        _SsoActions(
                          status: state.status,
                          onContinue: () => _continueToLocationConsent(context),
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

class _SecureIdentityCard extends StatelessWidget {
  const _SecureIdentityCard();

  static const String _credentialsMessage =
      'Your corporate credentials stay with the identity provider.';
  static const String _recoveryMessage =
      'Password recovery is managed by the corporate identity service.';

  @override
  Widget build(BuildContext context) {
    final TextDirection textDirection = Directionality.of(context);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final TextStyle credentialsStyle = AppTypography.body.copyWith(
      color: AppColors.charcoal,
    );
    final TextStyle recoveryStyle = AppTypography.label.copyWith(
      color: AppColors.charcoal,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double textWidth = math.max(1.0, constraints.maxWidth - 48).toDouble();
        final TextPainter credentialsPainter = TextPainter(
          text: TextSpan(text: _credentialsMessage, style: credentialsStyle),
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: textWidth);
        final TextPainter recoveryPainter = TextPainter(
          text: TextSpan(text: _recoveryMessage, style: recoveryStyle),
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: textWidth);

        const double logoTop = 24;
        const double logoHeight = 147.6;
        const double credentialsTop = 187.6;
        const double textGap = 16;
        const double recoveryBottomPadding = 24;

        final double recoveryTop =
            credentialsTop + credentialsPainter.height + textGap;
        final double cardHeight = math.max(
          316.0,
          recoveryTop + recoveryPainter.height + recoveryBottomPadding,
        ).toDouble();

        return Container(
          width: double.infinity,
          height: cardHeight,
          decoration: BoxDecoration(
            color: AppColors.mist,
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: 24,
                top: logoTop,
                width: 180,
                height: logoHeight,
                child: Image.asset(
                  AppAssets.vblLogo,
                  width: 180,
                  height: logoHeight,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(width: 180, height: logoHeight),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: credentialsTop,
                height: credentialsPainter.height,
                child: Text(
                  _credentialsMessage,
                  style: credentialsStyle,
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: recoveryTop,
                height: recoveryPainter.height,
                child: Text(
                  _recoveryMessage,
                  style: recoveryStyle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VblSsoStatusBanner extends StatelessWidget {
  const _VblSsoStatusBanner({required this.status});

  final VblSsoStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case VblSsoStatus.connecting:
        return const AppStatusMessage(
          title: 'Connecting to VBL',
          message: 'Waiting for the identity service.',
          icon: Icons.info_outline,
          tone: AppStatusMessageTone.info,
          minimumHeight: 90,
        );
      case VblSsoStatus.identityVerified:
        return const AppStatusMessage(
          title: 'Identity verified',
          message: 'Continue to location consent. Operational access remains '
              'subject to OTM-authorised roles and operating scope.',
          icon: Icons.check_circle_outline,
          tone: AppStatusMessageTone.success,
          minimumHeight: 110,
        );
      case VblSsoStatus.failed:
        return const AppStatusMessage(
          title: 'Corporate sign-in failed',
          message: 'Try again or follow the identity provider\'s help route.',
          icon: Icons.error_outline,
          tone: AppStatusMessageTone.error,
          minimumHeight: 110,
        );
      case VblSsoStatus.readyForHandOff:
        return const SizedBox.shrink();
    }
  }
}

class _DemoVblIdentityPicker extends StatelessWidget {
  const _DemoVblIdentityPicker({
    required this.selectedUsername,
    required this.enabled,
    required this.onChanged,
  });

  final String selectedUsername;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Demo VBL identity (testing only)',
          style: AppTypography.label.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const ValueKey<String>('s03_demo_identity_picker'),
          initialValue: selectedUsername,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
          ),
          items: MockDemoAccounts.vblAccounts
              .map(
                (account) => DropdownMenuItem<String>(
                  value: account.username,
                  child: Text(
                    '${account.displayName} · ${account.username}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: enabled ? (value) {
            if (value != null) onChanged(value);
          } : null,
        ),
        const SizedBox(height: 4),
        Text(
          'The identity provider remains responsible for corporate credentials. This selector is available only in debug builds.',
          style: AppTypography.caption.copyWith(color: AppColors.slate),
        ),
      ],
    );
  }
}

class _SsoActions extends StatelessWidget {
  const _SsoActions({required this.status, required this.onContinue});

  final VblSsoStatus status;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final bool isBusy = status == VblSsoStatus.connecting;
    final String actionLabel;
    final bool canStart;

    switch (status) {
      case VblSsoStatus.readyForHandOff:
        actionLabel = 'Sign in with VBL';
        canStart = true;
        break;
      case VblSsoStatus.connecting:
        actionLabel = 'Connecting...';
        canStart = false;
        break;
      case VblSsoStatus.identityVerified:
        actionLabel = 'Continue to location consent';
        canStart = true;
        break;
      case VblSsoStatus.failed:
        actionLabel = 'Retry sign-in';
        canStart = true;
        break;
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
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadii.field),
                child: InkWell(
                  key: const ValueKey<String>('s03_primary_action'),
                  onTap: canStart
                      ? () {
                          if (status == VblSsoStatus.identityVerified) {
                            onContinue();
                          } else {
                            context
                                .read<VblSsoBloc>()
                                .add(const VblSsoSignInRequested());
                          }
                        }
                      : null,
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  child: Center(
                    child: isBusy
                        ? Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                    actionLabel,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Text(
                            actionLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
              child: Material(
                color: AppColors.white,
                child: InkWell(
                  key: const ValueKey<String>('s03_back_to_methods'),
                  onTap: () => context.pop(),
                  child: Center(
                    child: Text(
                      'Back to sign-in methods',
                      style: AppTypography.body.copyWith(
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
