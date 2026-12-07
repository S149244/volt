import 'package:material_ui/material_ui.dart';

import 'package:volt/core/widgets/app_status_message.dart';

import '../bloc/splash_bloc.dart';

/// S-01 startup failure/update message, using the shared adaptive component.
class SplashStateBanner extends StatelessWidget {
  const SplashStateBanner({
    super.key,
    required this.status,
  });

  final SplashStatus status;

  @override
  Widget build(BuildContext context) {
    final bool isFailed = status == SplashStatus.configurationFailed;
    final bool isUpdate = status == SplashStatus.mandatoryUpdate;

    if (!isFailed && !isUpdate) {
      return const SizedBox.shrink();
    }

    return AppStatusMessage(
      title: isFailed ? 'Configuration failed' : 'Update required',
      message: isFailed
          ? 'Startup configuration could not be loaded.'
          : 'Install the required version before signing in.',
      icon: isFailed ? Icons.error_outline : Icons.warning_amber_rounded,
      tone: isFailed
          ? AppStatusMessageTone.error
          : AppStatusMessageTone.warning,
      minimumHeight: 90,
    );
  }
}
