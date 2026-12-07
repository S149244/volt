import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/core/widgets/app_status_message.dart';
import 'package:volt/features/onboarding/presentation/bloc/privacy_notice_bloc.dart';
import 'package:volt/features/onboarding/presentation/widgets/scrollable_consent_panel.dart';
import 'package:volt/features/onboarding/presentation/widgets/volt_identity_header.dart';

/// S-09 — Privacy and data-processing notice.
/// All notice copy and the acknowledgement label are transcribed from Figma
/// page 9, node 2102:19222. VBL Legal/Privacy approval remains a separate
/// dependency recorded in SDD v3.15.
class PrivacyNoticeScreen extends StatefulWidget {
  const PrivacyNoticeScreen({super.key});

  @override
  State<PrivacyNoticeScreen> createState() => _PrivacyNoticeScreenState();
}

class _PrivacyNoticeScreenState extends State<PrivacyNoticeScreen>
    with WidgetsBindingObserver {
  late final TapGestureRecognizer _privacyPolicyRecognizer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _privacyPolicyRecognizer = TapGestureRecognizer()
      ..onTap = _openPrivacyPolicy;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _privacyPolicyRecognizer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context
          .read<PrivacyNoticeBloc>()
          .add(const PrivacyNoticePrerequisitesRefreshRequested());
    }
  }

  Future<void> _openPrivacyPolicy() async {
    final Uri uri = Uri.parse('https://www.varunbeverages.com/privacy/');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PrivacyNoticeBloc, PrivacyNoticeState>(
      listenWhen: (previous, current) =>
          previous.status != PrivacyNoticeStatus.permissionRequestsCompleted &&
          current.status == PrivacyNoticeStatus.permissionRequestsCompleted,
      listener: (context, state) {
        DemoUserSession.instance.updatePermissionResults(state.permissionResults);
        context.go('/home');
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
                child: Column(
                  children: [
                    const VoltIdentityHeader(),
                    Expanded(
                      child: BlocBuilder<PrivacyNoticeBloc, PrivacyNoticeState>(
                        builder: (context, state) {
                          // Do not render the privacy notice while the saved
                          // S-08 consent and current foreground + Always OS
                          // permission state are still being verified.
                          if (state.status == PrivacyNoticeStatus.initial) {
                            return const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 12),
                                  Text('Verifying required location access...'),
                                ],
                              ),
                            );
                          }

                          if (state.status ==
                              PrivacyNoticeStatus.prerequisitesMissing) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: AppStatusMessage(
                                  title: 'Location setup is required',
                                  message:
                                      'Accept the location-data consent and grant foreground and Always/background location access before reviewing the privacy notice.',
                                  icon: Icons.location_off_outlined,
                                  tone: AppStatusMessageTone.warning,
                                ),
                              ),
                            );
                          }

                          return LayoutBuilder(
                            builder: (context, contentConstraints) {
                              final double textScale =
                                  MediaQuery.textScalerOf(context).scale(1.0);
                              // Reserve enough vertical room for the heading,
                              // acknowledgement control and page padding. On
                              // compact screens the notice viewport shrinks;
                              // its own content remains independently scrollable.
                              final double panelHeight =
                                  (contentConstraints.maxHeight -
                                          (140 + (textScale - 1) * 90))
                                      .clamp(120.0, 490.0)
                                      .toDouble();
                              return SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Privacy and Data Consent',
                                      style: AppTypography.section.copyWith(
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ScrollableConsentPanel(
                                      title: 'Privacy and Data Consent',
                                      viewportHeight: panelHeight,
                                      content: _PrivacyNoticeCopy(
                                        privacyPolicyRecognizer:
                                            _privacyPolicyRecognizer,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ConsentCheckboxRow(
                                      key: const ValueKey<String>(
                                        's09_acknowledgement_checkbox',
                                      ),
                                      value: state.acknowledgementChecked,
                                      enabled: state.status !=
                                              PrivacyNoticeStatus.acknowledgementPending &&
                                          state.status !=
                                              PrivacyNoticeStatus.acknowledgementReceived &&
                                          state.status != PrivacyNoticeStatus.permissionRequestsPending &&
                                          state.status != PrivacyNoticeStatus.permissionRequestsCompleted,
                                      label:
                                          'I have read and understood the Privacy and Data Consent Agreement. I consent to the collection, use and processing of my personal data for the purposes described in the agreement. I understand that the App may separately request device permissions, including Location, Camera, Photos/Files or Storage, and Notifications, where required to provide App features and functionality.',
                                      onChanged: (checked) => context
                                          .read<PrivacyNoticeBloc>()
                                          .add(
                                            PrivacyAcknowledgementSelectionChanged(
                                              checked,
                                            ),
                                          ),
                                    ),
                                    if (state.status ==
                                        PrivacyNoticeStatus.permissionRequestsPending) ...[
                                      const SizedBox(height: 8),
                                      AppStatusMessage(
                                        title: 'Permission setup in progress',
                                        message: 'Complete the ${state.currentPermissionLabel ?? 'permission'} request shown by your device. VOLT will stay on this screen until Camera, Photos/Files and Notifications have each been handled.',
                                        icon: Icons.info_outline,
                                        tone: AppStatusMessageTone.info,
                                      ),
                                    ],
                                    if (state.errorMessage != null) ...[
                                      const SizedBox(height: 8),
                                      AppStatusMessage(
                                        title: 'Acknowledgement not recorded',
                                        message: state.errorMessage!,
                                        icon: Icons.info_outline,
                                        tone: AppStatusMessageTone.error,
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    BlocBuilder<PrivacyNoticeBloc, PrivacyNoticeState>(
                      builder: (context, state) => _PrivacyNoticeActions(
                        state: state,
                        onAgree: () => context
                            .read<PrivacyNoticeBloc>()
                            .add(const PrivacyAcknowledgementSubmitRequested()),
                        onRetry: () => context
                            .read<PrivacyNoticeBloc>()
                            .add(const PrivacyAcknowledgementRetryRequested()),
                        onExit: () => context.go('/sign-in'),
                        onRequestPermissions: () => context
                            .read<PrivacyNoticeBloc>()
                            .add(const OnboardingPermissionsRequestRequested()),
                        onReturnToLocationSetup: () =>
                            context.go('/sign-in/location-consent'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          ),
        ),
      ),
    );
  }
}

class _PrivacyNoticeCopy extends StatelessWidget {
  const _PrivacyNoticeCopy({required this.privacyPolicyRecognizer});

  final GestureRecognizer privacyPolicyRecognizer;

  @override
  Widget build(BuildContext context) {
    final TextStyle copyStyle = AppTypography.label.copyWith(
      color: AppColors.charcoal,
    );
    return RichText(
      text: TextSpan(
        style: copyStyle,
        children: [
          const TextSpan(
            text:
                'By selecting “I Agree,” you acknowledge that you have read and understood VBL’s Privacy and Data Consent notice and consent to the collection, processing, storage, and use of your personal and operational data as necessary to provide the authorized features and functionalities of the VBL Mobile Application. The App may request device permissions including Location, Camera, Photos/Files/Storage and Notifications where required for specific App features. These permissions will be used only for relevant and authorized App functionality, such as location-based activities, capturing or uploading photographs and documents, and receiving notifications. For authorised calls, VOLT can open the device phone dialler with a number pre-filled; the user remains in control of placing the call and no phone-state or direct-call permission is required for that hand-off. You may allow, deny, or manage applicable permissions through your device settings. If a permission is denied or revoked, only the functionality dependent on that permission may be restricted, while unrelated App features will remain available wherever technically possible. Your information will be handled in accordance with VBL’s applicable privacy practices, security requirements, and applicable laws. Please refer to the',
          ),
          TextSpan(
            text: ' Privacy Policy',
            style: const TextStyle(decoration: TextDecoration.underline),
            recognizer: privacyPolicyRecognizer,
          ),
          const TextSpan(
            text:
                ' for complete details regarding the collection, use, storage, protection, retention, and processing of your personal data.',
          ),
        ],
      ),
    );
  }
}

class _PrivacyNoticeActions extends StatelessWidget {
  const _PrivacyNoticeActions({
    required this.state,
    required this.onAgree,
    required this.onRetry,
    required this.onExit,
    required this.onRequestPermissions,
    required this.onReturnToLocationSetup,
  });

  final PrivacyNoticeState state;
  final VoidCallback onAgree;
  final VoidCallback onRetry;
  final VoidCallback onExit;
  final VoidCallback onRequestPermissions;
  final VoidCallback onReturnToLocationSetup;

  @override
  Widget build(BuildContext context) {
    final bool pending =
        state.status == PrivacyNoticeStatus.acknowledgementPending;
    final bool failed =
        state.status == PrivacyNoticeStatus.acknowledgementFailed;
    final bool prerequisitesMissing =
        state.status == PrivacyNoticeStatus.prerequisitesMissing;
    final bool requestingPermissions =
        state.status == PrivacyNoticeStatus.permissionRequestsPending;
    final bool acknowledged =
        state.status == PrivacyNoticeStatus.acknowledgementReceived;
    final bool canAgree = state.acknowledgementChecked && !pending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (prerequisitesMissing)
            _NoticeActionButton(
              label: 'Return to location setup',
              onPressed: onReturnToLocationSetup,
            )
          else if (requestingPermissions)
            _NoticeActionButton(
              label: 'Requesting ${state.currentPermissionLabel ?? 'permissions'}...',
              onPressed: null,
              loading: true,
            )
          else if (acknowledged)
            _NoticeActionButton(
              label: 'Next',
              onPressed: onRequestPermissions,
            )
          else
            _NoticeActionButton(
              label: pending
                  ? 'Recording acknowledgement...'
                  : failed
                      ? 'Retry acknowledgement'
                      : 'I agree',
              onPressed: pending
                  ? null
                  : failed
                      ? onRetry
                      : canAgree
                          ? onAgree
                          : null,
              loading: pending,
            ),
          if (!prerequisitesMissing) ...[
            const SizedBox(height: 12),
            _NoticeActionButton(
              label: 'Exit',
              kind: _NoticeActionKind.secondary,
              onPressed: requestingPermissions ? null : onExit,
            ),
          ],
        ],
      ),
    );
  }
}

enum _NoticeActionKind { primary, secondary }

class _NoticeActionButton extends StatelessWidget {
  const _NoticeActionButton({
    required this.label,
    required this.onPressed,
    this.kind = _NoticeActionKind.primary,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final _NoticeActionKind kind;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final bool secondary = kind == _NoticeActionKind.secondary;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: SizedBox(
        width: double.infinity,
        child: Material(
          color: !enabled
              ? AppColors.mist
              : secondary
                  ? AppColors.white
                  : AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadii.field),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.field),
                border: secondary
                    ? Border.all(color: AppColors.navy, width: 1.5)
                    : null,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading) ...[
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: AppTypography.body.copyWith(
                        color: !enabled
                            ? AppColors.charcoal
                            : secondary
                                ? AppColors.navy
                                : AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
