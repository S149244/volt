import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_typography.dart';

class SignInMethodPlaceholderScreen extends StatelessWidget {
  const SignInMethodPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        title: const Text('VOLT'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 48,
                color: AppColors.teal,
              ),
              const SizedBox(height: 20),
              Text(
                'Startup configuration completed',
                textAlign: TextAlign.center,
                style: AppTypography.title,
              ),
              const SizedBox(height: 12),
              Text(
                'S-02 – Sign-in method will be implemented next.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColors.slate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
