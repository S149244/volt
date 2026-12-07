import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_bloc.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_event.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_state.dart';

class CapturePhotosFileScreen extends StatelessWidget {
  const CapturePhotosFileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CapturePodBloc, CapturePodState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    children: [
                      Text(
                        'Choose existing\nevidence',
                        style: AppTypography.heading.copyWith(
                          fontSize: 28,
                          height: 1.15,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select an existing POD image or a supporting '
                        'document. The system photo picker shares only the '
                        'items you choose; the document picker can select an '
                        'image or PDF.',
                        style: AppTypography.body.copyWith(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Android photo and document pickers do not require '
                        'broad storage access. The optional library example '
                        'below illustrates Android 14 selected-photo access '
                        'for a custom gallery.',
                        style: AppTypography.label.copyWith(
                          color: AppColors.slate,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _primaryButton(
                        context,
                        label: 'Choose from system photo picker',
                        isLoading: state.isLoading,
                      ),
                      const SizedBox(height: 14),
                      _outlinedButton(
                        context,
                        label: 'Choose a file',
                        isLoading: state.isLoading,
                      ),
                      const SizedBox(height: 14),
                      _outlinedButton(
                        context,
                        label: 'Use device photo library',
                        isLoading: state.isLoading,
                      ),
                      const SizedBox(height: 16),
                      _cancelButton(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 84,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.navy,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Photos and files', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  'Android 14 · VOLT',
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton(
    BuildContext context, {
    required String label,
    required bool isLoading,
  }) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: isLoading ? null : () => _selectEvidence(context),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 15,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _outlinedButton(
    BuildContext context, {
    required String label,
    required bool isLoading,
  }) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading ? null : () => _selectEvidence(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 15,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }

  Widget _cancelButton(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: () => context.pop(),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.navy,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          'Cancel upload',
          style: AppTypography.label.copyWith(
            fontSize: 15,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }

  void _selectEvidence(BuildContext context) {
    context.read<CapturePodBloc>().add(
      CapturePodActionEvent(CapturePodAction.capturePhoto),
    );
    context.pop();
  }
}
