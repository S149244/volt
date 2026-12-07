import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';

class SplashProgressIndicator extends StatelessWidget {
  const SplashProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 4,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(color: AppColors.mist),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 64,
              height: 4,
              child: ColoredBox(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
