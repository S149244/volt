import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

enum AppStatusMessageTone {
  info,
  success,
  warning,
  error,
}

/// Responsive, content-sized status message used across VOLT screens.
///
/// [minimumHeight] preserves the visual rhythm of the Figma component at its
/// reference size. The card is deliberately not given a fixed height and the
/// text is not line-limited, so longer messages and larger accessibility text
/// scales expand the card instead of clipping or ellipsising their content.
class AppStatusMessage extends StatelessWidget {
  const AppStatusMessage({
    super.key,
    required this.title,
    this.message,
    required this.icon,
    this.tone = AppStatusMessageTone.info,
    this.minimumHeight = 90,
  });

  final String title;
  final String? message;
  final IconData icon;
  final AppStatusMessageTone tone;
  final double minimumHeight;

  Color get _accentColor {
    switch (tone) {
      case AppStatusMessageTone.success:
        return AppColors.teal;
      case AppStatusMessageTone.info:
      case AppStatusMessageTone.warning:
      case AppStatusMessageTone.error:
        return AppColors.navy;
    }
  }

  Color get _borderColor {
    switch (tone) {
      case AppStatusMessageTone.success:
        return AppColors.teal;
      case AppStatusMessageTone.info:
      case AppStatusMessageTone.warning:
        return AppColors.grey;
      case AppStatusMessageTone.error:
        return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMessage = message != null && message!.trim().isNotEmpty;

    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minimumHeight),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadii.field),
            border: Border.all(color: _borderColor, width: 1),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: hasMessage
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: hasMessage ? 1 : 0),
                child: Icon(
                  icon,
                  size: 24,
                  color: _accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      softWrap: true,
                      style: AppTypography.body.copyWith(
                        color: AppColors.navy,
                      ),
                    ),
                    if (hasMessage) ...[
                      const SizedBox(height: 12),
                      Text(
                        message!,
                        softWrap: true,
                        style: AppTypography.label.copyWith(
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
