import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/onboarding/presentation/widgets/volt_identity_header.dart';

/// Next onboarding destination after the S-09 native permission sequence.
///
/// This project snapshot does not yet implement device binding or compliance
/// checks. The screen therefore reports the actual permission request results
/// and clearly identifies the remaining device-check integration as pending.
class DeviceCheckScreen extends StatelessWidget {
  const DeviceCheckScreen({
    super.key,
    required this.permissionResults,
  });

  final Map<String, String> permissionResults;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double contentWidth =
                constraints.maxWidth > 430 ? 430 : constraints.maxWidth;
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: Column(
                  children: [
                    const VoltIdentityHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Device check',
                              style: AppTypography.heading.copyWith(
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'The onboarding permission requests are complete. These are the responses recorded from your device.',
                              style: AppTypography.body.copyWith(
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _PermissionResultRow(
                              label: 'Camera',
                              result: permissionResults['camera'],
                            ),
                            const SizedBox(height: 12),
                            _PermissionResultRow(
                              label: 'Photos / Files',
                              result: permissionResults['photosFiles'],
                            ),
                            const SizedBox(height: 12),
                            _PermissionResultRow(
                              label: 'Notifications',
                              result: permissionResults['notifications'],
                            ),
                            const SizedBox(height: 24),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.mist,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.card),
                              ),
                              child: Text(
                                'A denied permission does not block this step. Only features that depend on that permission may be unavailable. Device binding and compliance checks are not connected in this demo build.',
                                style: AppTypography.label.copyWith(
                                  color: AppColors.slate,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => context.go('/sign-in'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.navy,
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.field),
                            ),
                          ),
                          child: const Text('Back to sign-in methods'),
                        ),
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
}

class _PermissionResultRow extends StatelessWidget {
  const _PermissionResultRow({required this.label, required this.result});

  final String label;
  final String? result;

  @override
  Widget build(BuildContext context) {
    final String status = switch (result) {
      'granted' => 'Granted',
      'limited' => 'Limited access',
      'provisional' => 'Provisional',
      'restricted' => 'Restricted',
      'permanentlyDenied' => 'Denied permanently',
      'denied' => 'Not granted',
      'error' => 'Could not read status',
      null => 'Not recorded',
      _ => result!,
    };
    final bool positive = result == 'granted' ||
        result == 'limited' ||
        result == 'provisional';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.body.copyWith(color: AppColors.navy),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            status,
            textAlign: TextAlign.end,
            style: AppTypography.label.copyWith(
              color: positive ? AppColors.teal : AppColors.slate,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
