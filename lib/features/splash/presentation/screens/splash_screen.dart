import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:volt/core/constants/string_constant.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

import '../bloc/splash_bloc.dart';
import '../widgets/splash_brand_stack.dart';
import '../widgets/splash_state_banner.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state.status == SplashStatus.completed) {
          context.go('/sign-in');
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double scale = math.min(
                  1.0,
                  math.min(
                    constraints.maxWidth / 390,
                    constraints.maxHeight / 774,
                  ),
                );
                final double canvasWidth = 390 * scale;
                final double canvasHeight = 774 * scale;

                return Center(
                  child: SizedBox(
                    width: canvasWidth,
                    height: canvasHeight,
                    child: FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                        width: 390,
                        height: 774,
                        child: _buildCanvas(context, state),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCanvas(BuildContext context, SplashState state) {
    final bool showAction =
        state.status == SplashStatus.retrying ||
        state.status == SplashStatus.configurationFailed ||
        state.status == SplashStatus.mandatoryUpdate;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: SplashBrandStack(status: state.status),
        ),
        Positioned(
          left: 16,
          top: 491.78,
          width: 358,
          child: SplashStateBanner(status: state.status),
        ),
        if (showAction)
          Positioned(
            left: 16,
            right: 16,
            bottom: 52,
            height: 52,
            child: _buildActionButton(context, state.status),
          ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          height: 20,
          child: Center(
            child: Text(
              StringConstant.appDescription,
              textAlign: TextAlign.center,
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    SplashStatus status,
  ) {
    if (status == SplashStatus.retrying) {
      return _actionButton(
        label: 'Retrying...',
        onPressed: null,
        leading: const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }

    if (status == SplashStatus.configurationFailed) {
      return _actionButton(
        label: 'Retry',
        onPressed: () {
          context.read<SplashBloc>().add(
                const SplashRetryRequested(),
              );
        },
      );
    }

    if (status == SplashStatus.mandatoryUpdate) {
      return _actionButton(
        label: 'Update application',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'The application store destination is not configured yet.',
              ),
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }

  Widget _actionButton({
    required String label,
    required VoidCallback? onPressed,
    Widget? leading,
  }) {
    return SizedBox.expand(
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primary,
          disabledForegroundColor: AppColors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          textStyle: AppTypography.body.copyWith(
            color: AppColors.white,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
