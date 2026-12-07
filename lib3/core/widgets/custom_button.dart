import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.tileText,
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback? onPressed;
  final String tileText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: Semantics(
            button: true,
            enabled: enabled,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.field),
              child: InkWell(
                // key: const ValueKey<String>('s02_continue_button'),
                onTap: onPressed,
                borderRadius: BorderRadius.circular(AppRadii.field),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: enabled ? AppColors.primary : AppColors.mist,
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!enabled) ...[
                        const Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: AppColors.slate,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        tileText,
                        style: AppTypography.body.copyWith(
                          color: enabled
                              ? AppColors.white
                              : AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}