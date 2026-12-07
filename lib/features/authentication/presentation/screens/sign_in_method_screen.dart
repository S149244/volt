import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/constants/app_assets.dart';
import 'package:volt/core/constants/string_constant.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/core/widgets/custom_button.dart';
import 'package:volt/core/widgets/custom_radio_button.dart';
import 'package:volt/features/authentication/domain/entities/sign_in_method.dart';
import 'package:volt/features/authentication/presentation/bloc/sign_in_method_bloc.dart';

/// S-02 — Consolidated sign-in method selection.
///
/// The user selects an authentication method. This screen does not ask the
/// user to select an operational role or establish an authenticated session.
class SignInMethodScreen extends StatelessWidget {
  const SignInMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double contentWidth = constraints.maxWidth > 430
                ? 430
                : constraints.maxWidth;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: BlocBuilder<SignInMethodBloc, SignInMethodState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        const _VoltIdentityHeader(),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome to VOLT',
                                  style: AppTypography.section.copyWith(
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Choose the sign-in method registered for your account.',
                                  style: AppTypography.body.copyWith(
                                    color: AppColors.slate,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                for (final method in SignInMethod.values) ...[
                                  _SignInMethodOption(
                                    method: method,
                                    isSelected:
                                        state.selectedMethod == method,
                                    onTap: () {
                                      context.read<SignInMethodBloc>().add(
                                            SignInMethodSelectionChanged(
                                              method,
                                            ),
                                          );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ],
                            ),
                          ),
                        ),
                        CustomButton(tileText: 'Continue',
                          enabled: state.canContinue,
                          onPressed: state.selectedMethod == null
                              ? null
                              : () =>
                              context.push(
                                state.selectedMethod!.routePath,
                              ),
                        )
                        /*_ContinueAction(
                          enabled: state.canContinue,
                          onPressed: state.selectedMethod == null
                              ? null
                              : () => context.push(
                                    state.selectedMethod!.routePath,
                                  ),
                        )*/,
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VoltIdentityHeader extends StatelessWidget {
  const _VoltIdentityHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Image.asset(
              AppAssets.voltLogo,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    size: 22,
                    color: AppColors.white,
                  ),
                );
              },
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VOLT',
                    style: AppTypography.body.copyWith(
                      color: AppColors.navy,
                    ),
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

class _SignInMethodOption extends StatelessWidget {
  const _SignInMethodOption({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final SignInMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color outlineColor =
        isSelected ? AppColors.primary : AppColors.grey;

    return Semantics(
      key: ValueKey<String>('s02_option_semantics_${method.name}'),
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: '${method.title}, ${method.subtitle}',
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: InkWell(
          key: ValueKey<String>('s02_option_${method.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 90,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.field),
              border: Border.all(
                color: outlineColor,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // _SelectionIndicator(isSelected: isSelected),
                CustomRadioButton(isSelected: isSelected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        method.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.white,
        shape: BoxShape.circle,
        border: isSelected
            ? null
            : Border.all(
                color: AppColors.primary,
                width: 2,
              ),
      ),
    );
  }
}

class _ContinueAction extends StatelessWidget {
  const _ContinueAction({
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback? onPressed;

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
                key: const ValueKey<String>('s02_continue_button'),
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
                        'Continue',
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
}*/
