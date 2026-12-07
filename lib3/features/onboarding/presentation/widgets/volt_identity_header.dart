import 'package:material_ui/material_ui.dart';

import 'package:volt/core/constants/app_assets.dart';
import 'package:volt/core/constants/string_constant.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

/// Shared VOLT identity header used by the onboarding consent screens.
///
/// Keep the standard visual height on regular layouts, but allow the header to
/// grow when the device uses a larger accessibility text scale. A fixed-height
/// box caused the two-line brand lock-up to overflow on compact devices.
class VoltIdentityHeader extends StatelessWidget {
  const VoltIdentityHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 76),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
                    style: AppTypography.body.copyWith(color: AppColors.navy),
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
