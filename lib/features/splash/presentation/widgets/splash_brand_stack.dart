import 'package:material_ui/material_ui.dart';

import 'package:volt/core/constants/app_assets.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_typography.dart';

import '../bloc/splash_bloc.dart';
import 'splash_progress_indicator.dart';

class SplashBrandStack extends StatelessWidget {
  final SplashStatus status;

  const SplashBrandStack({
    super.key,
    required this.status,
  });

  bool get _showProgress =>
      status == SplashStatus.startup ||
      status == SplashStatus.retrying;

  String get _loadingMessage =>
      status == SplashStatus.retrying
          ? 'Retrying configuration…'
          : 'Loading configuration…';

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 105,
          top: 24,
          width: 180,
          height: 148,
          child: Image.asset(
            AppAssets.rjCorpLogo,
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          left: 90,
          top: 187.59,
          width: 210,
          height: 172.19,
          child: Image.asset(
            AppAssets.vblLogo,
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          left: 145,
          top: 375.78,
          width: 100,
          height: 100,
          child: Image.asset(
            AppAssets.voltLogo,
            fit: BoxFit.contain,
          ),
        ),
        if (_showProgress) ...[
          Positioned(
            left: 16,
            right: 16,
            top: 491.78,
            height: 20,
            child: Text(
              _loadingMessage,
              textAlign: TextAlign.center,
              style: AppTypography.label.copyWith(
                color: AppColors.slate,
              ),
            ),
          ),
          const Positioned(
            left: 115,
            top: 527.78,
            width: 160,
            height: 4,
            child: SplashProgressIndicator(),
          ),
        ],
      ],
    );
  }
}
