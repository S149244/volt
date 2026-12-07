import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_bloc.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_event.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_state.dart';

class DriverVlsiStartTripScreen extends StatelessWidget {
  const DriverVlsiStartTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverVlsiStartTripBloc, DriverVlsiStartTripState>(
      listener: (context, state) {
        switch (state.message) {
          case 'CONFIRM':
            _showConfirmation(context);
          case 'PREVIEW_PHOTO':
            _showPhotoPreview(context);
          case 'PHOTO_READY':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Odometer photo is ready')),
            );
          case 'REQUIRED_EVIDENCE':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Enter a valid start odometer and attach the odometer photo.',
                ),
              ),
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildContent(context, state)),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DriverVlsiStartTripState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          SizedBox(
            height: 68,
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
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VISI Trip Start', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text('Driver', style: AppTypography.caption),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () => _dispatch(
                    context,
                    DriverVlsiStartTripAction.toggleSearch,
                  ),
                  icon: const Icon(
                    Icons.search,
                    color: AppColors.navy,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          if (state.showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: TextField(
                onChanged: (value) => _dispatch(
                  context,
                  DriverVlsiStartTripAction.search,
                  value: value,
                ),
                decoration: InputDecoration(
                  hintText: 'Search VISI trip',
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DriverVlsiStartTripState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('Start the assigned VISI trip', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'VISI-100247 · Greater Noida → Jaipur → Ajmer',
                style: _cardTitle,
              ),
              const SizedBox(height: 16),
              Text(
                'HR 55 AB 1234 · Rakesh Kumar\n'
                'Greater Noida → Jaipur → Ajmer',
                style: _mutedText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text('Start odometer (km)', style: _bodyText),
        const SizedBox(height: 8),
        TextFormField(
          key: const ValueKey('visi-start-odometer'),
          initialValue: state.odometer,
          keyboardType: TextInputType.number,
          onChanged: (value) => _dispatch(
            context,
            DriverVlsiStartTripAction.updateOdometer,
            value: value,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
          ),
          style: _bodyText,
        ),
        const SizedBox(height: 8),
        Text(
          'Reading and readable odometer photo are mandatory.',
          style: _helperText,
        ),
        const SizedBox(height: 16),
        _evidenceCard(context, state),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Capture context', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                '13 Nov 2026,09:00 IST · Greater Noida\n'
                'Rakesh Kumar · Assigned Driver',
                style: _mutedText,
              ),
            ],
          ),
        ),
        if (state.startAcknowledged)
          _statusCard(
            title: 'VISI start acknowledged',
            message: 'VISI tracking follows the approved manual start/stop boundary.',
          ),
        if (state.query.isNotEmpty && !state.hasMatches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No VISI trip matches your search.', style: _mutedText),
          ),
      ],
    );
  }

  Widget _evidenceCard(BuildContext context, DriverVlsiStartTripState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.description_outlined,
                color: AppColors.navy,
                size: 22,
              ),
              const SizedBox(width: 12),
              Text('Start odometer photo', style: _bodyText),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            state.photoAttached
                ? 'Use a clear photograph with the full odometer reading visible and readable.'
                : 'Attach a clear photograph with the full odometer reading visible and readable.',
            style: _mutedText,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: state.photoAttached
                  ? () => _dispatch(
                      context,
                      DriverVlsiStartTripAction.previewPhoto,
                    )
                  : () => _dispatch(
                      context,
                      DriverVlsiStartTripAction.retakePhoto,
                    ),
              style: _outlinedButtonStyle(),
              child: Text(
                state.photoAttached ? 'Preview photo' : 'Attach photo',
              ),
            ),
          ),
          if (state.photoAttached) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => _dispatch(
                        context,
                        DriverVlsiStartTripAction.retakePhoto,
                      ),
                      style: _outlinedButtonStyle(),
                      child: const Text('Retake'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => _dispatch(
                        context,
                        DriverVlsiStartTripAction.removePhoto,
                      ),
                      style: _outlinedButtonStyle(),
                      child: const Text('Remove'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusCard({required String title, required String message}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.teal,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 12),
                Text(message, style: _mutedText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, DriverVlsiStartTripState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: state.isLoading
              ? null
              : state.startAcknowledged
              ? () => context.push('/DriverVlsiStopTrip')
              : () =>
                    _dispatch(context, DriverVlsiStartTripAction.confirmStart),
          style: _primaryButtonStyle(),
          child: state.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  state.startAcknowledged
                      ? 'View VISI trip'
                      : 'Confirm VISI Trip Start',
                ),
        ),
      ),
    );
  }

  Future<void> _showConfirmation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(dialogContext).width - 24,
          maxWidth: MediaQuery.sizeOf(dialogContext).width - 24,
        ),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.lock_outline, color: AppColors.navy, size: 24),
            const SizedBox(height: 14),
            Text('Confirm VISI Trip Start?', style: _dialogTitle),
            const SizedBox(height: 16),
            Text('Assigned movement and actual actor', style: _bodyText),
            const SizedBox(height: 12),
            Text(
              'Submit the start reading and actual odometer photo. '
              'Manual start is not used for normal trips.',
              style: _mutedText,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: _primaryButtonStyle(),
                child: const Text('Confirm VISI Trip Start'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: _outlinedButtonStyle(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    _dispatch(
      context,
      confirmed == true
          ? DriverVlsiStartTripAction.acknowledgeStart
          : DriverVlsiStartTripAction.cancelConfirmation,
    );
  }

  Future<void> _showPhotoPreview(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed_outlined, color: AppColors.navy, size: 72),
            const SizedBox(height: 12),
            Text('Start odometer photo', style: _cardTitle),
            const SizedBox(height: 8),
            Text(
              'Sample readable odometer evidence · 84,215 km',
              style: _mutedText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: _outlinedButtonStyle(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  ButtonStyle _primaryButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

  ButtonStyle _outlinedButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      side: const BorderSide(color: AppColors.navy, width: 1.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

  void _dispatch(
    BuildContext context,
    DriverVlsiStartTripAction action, {
    String? value,
  }) {
    context.read<DriverVlsiStartTripBloc>().add(
      DriverVlsiStartTripActionEvent(action, value: value),
    );
  }

  static final _sectionTitle = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 20,
  );
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _bodyText = AppTypography.body.copyWith(fontSize: 14);
  static final _mutedText = AppTypography.caption.copyWith(
    fontSize: 14,
    height: 20 / 14,
  );
  static final _helperText = AppTypography.caption.copyWith(
    fontSize: 12,
    color: AppColors.charcoal,
  );
  static const _dialogTitle = TextStyle(
    color: AppColors.navy,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
}
