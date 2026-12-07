import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_typography.dart';

/// Temporary navigation destination for the S-02 method hand-off.
///
/// Each destination is replaced when its corresponding S-03, S-04 or S-05
/// screen is implemented. No credentials are collected and no session is
/// created on this placeholder screen.
class AuthenticationRoutePlaceholderScreen extends StatelessWidget {
  const AuthenticationRoutePlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    required this.description,
  });

  final String screenId;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        title: const Text('VOLT'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: AppColors.navy,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    screenId,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.slate,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.section.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(
                      color: AppColors.slate,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'This is a navigation placeholder. No credentials are collected and no sign-in session is created here yet.',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back to sign-in methods'),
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
