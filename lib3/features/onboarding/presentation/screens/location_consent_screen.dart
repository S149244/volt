import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/core/widgets/app_status_message.dart';
import 'package:volt/features/onboarding/presentation/bloc/location_consent_bloc.dart';
import 'package:volt/features/onboarding/presentation/widgets/scrollable_consent_panel.dart';
import 'package:volt/features/onboarding/presentation/widgets/volt_identity_header.dart';

/// S-08 — Location consent and mandatory foreground + Always OS permission.
/// The location-purpose copy is transcribed from Figma page 9, node 2102:18909.
class LocationConsentScreen extends StatefulWidget {
  const LocationConsentScreen({super.key});

  @override
  State<LocationConsentScreen> createState() => _LocationConsentScreenState();
}

class _LocationConsentScreenState extends State<LocationConsentScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context
          .read<LocationConsentBloc>()
          .add(const LocationPermissionStatusRefreshRequested());
    }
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
                child: Column(
                  children: [
                    const VoltIdentityHeader(),
                    Expanded(
                      child: BlocBuilder<LocationConsentBloc,
                          LocationConsentState>(
                        builder: (context, state) {
                          return LayoutBuilder(
                            builder: (context, contentConstraints) {
                              // Reserve room for the checkbox on normal and
                              // compact screens. The page and consent panel
                              // scroll independently when larger text needs it.
                              final double panelHeight =
                                  (contentConstraints.maxHeight - 200)
                                      .clamp(120.0, 412.0)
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
                                      'Enable location access',
                                      style: AppTypography.section.copyWith(
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Location supports shipment tracking and is required for app access.',
                                      style: AppTypography.body.copyWith(
                                        color: AppColors.slate,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ScrollableConsentPanel(
                                      title: 'Location Data Consent',
                                      viewportHeight: panelHeight,
                                      content: const _LocationConsentCopy(),
                                    ),
                                    const SizedBox(height: 12),
                                    ConsentCheckboxRow(
                                      key: const ValueKey<String>(
                                        's08_location_consent_checkbox',
                                      ),
                                      value: state.consentChecked,
                                      enabled: state.canChangeConsent,
                                      label: 'I consent to location-data processing',
                                      onChanged: (checked) => context
                                          .read<LocationConsentBloc>()
                                          .add(LocationConsentSelectionChanged(checked)),
                                    ),
                                    if (_shouldShowStatus(state)) ...[
                                      const SizedBox(height: 12),
                                      _LocationPermissionStatusMessage(
                                        state: state,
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
                    BlocBuilder<LocationConsentBloc, LocationConsentState>(
                      builder: (context, state) => _LocationConsentActions(
                        state: state,
                        // Start the native OS permission sequence directly
                        // from S-08. There is no intermediate rationale page.
                        onRequestPermission: () => context
                            .read<LocationConsentBloc>()
                            .add(const LocationPermissionRequestPressed()),
                        onDecline: () => context
                            .read<LocationConsentBloc>()
                            .add(const LocationConsentDeclined()),
                        onOpenSettings: () => context
                            .read<LocationConsentBloc>()
                            .add(const LocationPermissionSettingsPressed()),
                        onRefreshStatus: () => context
                            .read<LocationConsentBloc>()
                            .add(const LocationPermissionStatusRefreshRequested()),
                        onContinue: () => context.go('/sign-in/privacy-notice'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  bool _shouldShowStatus(LocationConsentState state) {
    return state.status == LocationConsentStatus.permissionRequestPending ||
        state.status == LocationConsentStatus.permissionDenied ||
        state.status == LocationConsentStatus.backgroundAccessRequired ||
        state.status == LocationConsentStatus.permissionPermanentlyDenied ||
        state.status == LocationConsentStatus.permissionRestricted ||
        state.status == LocationConsentStatus.locationAccessGranted ||
        state.errorMessage != null;
  }
}

class _LocationConsentCopy extends StatelessWidget {
  const _LocationConsentCopy();

  @override
  Widget build(BuildContext context) {
    final TextStyle copyStyle = AppTypography.label.copyWith(
      color: AppColors.charcoal,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VOLT uses your device location to support authorized business and logistics activities. Depending on your role and the activity being performed, your location may be collected periodically while you are using the application and, where required for an active trip or authorized tracking activity, while the application is running in the background.',
          style: copyStyle,
        ),
        const SizedBox(height: 4),
        Text(
          'Location information may be used to record operational events, verify the location of business activities, support trip and shipment tracking, and maintain records associated with your authorized use of VOLT.',
          style: copyStyle,
        ),
        const SizedBox(height: 4),
        Text(
          'Your location data will be processed only for authorized business purposes and handled in accordance with the applicable privacy policy and data-protection requirements.',
          style: copyStyle,
        ),
      ],
    );
  }
}

class _LocationPermissionStatusMessage extends StatelessWidget {
  const _LocationPermissionStatusMessage({required this.state});

  final LocationConsentState state;

  @override
  Widget build(BuildContext context) {
    if (state.errorMessage != null) {
      return AppStatusMessage(
        title: 'Location setup needs attention',
        message: state.errorMessage!,
        icon: Icons.info_outline,
        tone: AppStatusMessageTone.error,
      );
    }

    switch (state.status) {
      case LocationConsentStatus.permissionRequestPending:
        return const AppStatusMessage(
          title: 'Location permission request',
          message:
              'Complete the native foreground and Always/background location steps presented by your device. VOLT will remain on this screen until both are granted.',
          icon: Icons.info_outline,
          tone: AppStatusMessageTone.info,
        );
      case LocationConsentStatus.permissionDenied:
        return const AppStatusMessage(
          title: 'Location permission not granted',
          message:
              'Enable both foreground and Always/background location access for VOLT in device Settings. The privacy notice remains locked until both are enabled.',
          icon: Icons.location_off_outlined,
          tone: AppStatusMessageTone.warning,
        );
      case LocationConsentStatus.backgroundAccessRequired:
        return const AppStatusMessage(
          title: 'Always location access is required',
          message:
              'Enable Allow all the time for VOLT in device Location Settings. On iOS, complete the Change to Always Allow step if the OS presents it. Return to VOLT after saving; S-09 remains locked until this access is verified.',
          icon: Icons.location_on_outlined,
          tone: AppStatusMessageTone.warning,
        );
      case LocationConsentStatus.permissionPermanentlyDenied:
        return const AppStatusMessage(
          title: 'Location access is blocked',
          message: 'Enable foreground and Always/background location access for VOLT in device Settings. The operating system will not show the permission prompt again until the setting is changed.',
          icon: Icons.lock_outline,
          tone: AppStatusMessageTone.error,
        );
      case LocationConsentStatus.permissionRestricted:
        return const AppStatusMessage(
          title: 'Location access is restricted',
          message: 'This device or its administrator policy currently prevents the required foreground or Always/background location access. Contact your authorised device administrator.',
          icon: Icons.info_outline,
          tone: AppStatusMessageTone.warning,
        );
      case LocationConsentStatus.locationAccessGranted:
        return const AppStatusMessage(
          title: 'Location access granted',
          message: 'Continue to the privacy notice.',
          icon: Icons.check_circle_outline,
          tone: AppStatusMessageTone.success,
        );
      case LocationConsentStatus.initial:
      case LocationConsentStatus.consentRequired:
      case LocationConsentStatus.consentAccepted:
        return const SizedBox.shrink();
    }
  }
}

class _LocationConsentActions extends StatelessWidget {
  const _LocationConsentActions({
    required this.state,
    required this.onRequestPermission,
    required this.onDecline,
    required this.onOpenSettings,
    required this.onRefreshStatus,
    required this.onContinue,
  });

  final LocationConsentState state;
  final VoidCallback onRequestPermission;
  final VoidCallback onDecline;
  final VoidCallback onOpenSettings;
  final VoidCallback onRefreshStatus;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final bool isGranted =
        state.status == LocationConsentStatus.locationAccessGranted;
    final bool isDenied =
        state.status == LocationConsentStatus.permissionDenied ||
        state.status == LocationConsentStatus.backgroundAccessRequired ||
        state.status == LocationConsentStatus.permissionPermanentlyDenied ||
        state.status == LocationConsentStatus.permissionRestricted;
    final bool canRefreshStatus =
        state.status == LocationConsentStatus.permissionDenied ||
        state.status == LocationConsentStatus.backgroundAccessRequired;
    final bool isPending =
        state.status == LocationConsentStatus.permissionRequestPending;
    final bool canContinue = state.canRequestPermission && !isPending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isGranted)
            _ConsentActionButton(
              label: 'Continue to privacy notice',
              onPressed: onContinue,
            )
          else if (isDenied) ...[
            _ConsentActionButton(
              label: 'Open device Settings',
              onPressed: onOpenSettings,
            ),
            if (canRefreshStatus) ...[
              const SizedBox(height: 12),
              _ConsentActionButton(
                label: 'Re-check permission status',
                kind: _ConsentActionKind.secondary,
                onPressed: onRefreshStatus,
              ),
            ],
          ] else if (isPending && state.permissionRequestInProgress)
            const _ConsentActionButton(
              label: 'Requesting location permission...',
              onPressed: null,
            )
          else if (isPending)
            _ConsentActionButton(
              label: 'View permission request',
              onPressed: onRequestPermission,
            )
          else ...[
            _ConsentActionButton(
              label: 'Continue to OS permission',
              onPressed: canContinue ? onRequestPermission : null,
              leadingIcon: canContinue ? null : Icons.lock_outline,
            ),
            const SizedBox(height: 12),
            _ConsentActionButton(
              label: 'Decline',
              kind: _ConsentActionKind.text,
              onPressed: onDecline,
            ),
          ],
        ],
      ),
    );
  }
}

enum _ConsentActionKind { primary, secondary, text }

class _ConsentActionButton extends StatelessWidget {
  const _ConsentActionButton({
    required this.label,
    required this.onPressed,
    this.kind = _ConsentActionKind.primary,
    this.leadingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final _ConsentActionKind kind;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    if (kind == _ConsentActionKind.text) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.navy,
              textStyle: AppTypography.body.copyWith(color: AppColors.navy),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final bool enabled = onPressed != null;
    final bool secondary = kind == _ConsentActionKind.secondary;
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
              alignment: Alignment.center,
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    Icon(
                      leadingIcon,
                      size: 20,
                      color: enabled ? AppColors.navy : AppColors.slate,
                    ),
                    const SizedBox(width: 8),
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
