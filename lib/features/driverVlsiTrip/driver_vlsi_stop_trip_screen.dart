import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_bloc.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_event.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_state.dart';

class DriverVlsiStopTripScreen extends StatelessWidget {
  const DriverVlsiStopTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverVlsiStopTripBloc, DriverVlsiStopTripState>(
      listener: (context, state) {
        if (state.message == 'FIRST_DROP_GATE_IN') {
          _openFirstDropGateIn(context);
        }
        if (state.message == 'CONFIRM_FINAL_STOP') {
          _showFinalStopConfirmation(context);
        }
        if (state.message == 'FINAL_ODOMETER_EVIDENCE') {
          _showFinalOdometerEvidence(context, state.finalOdometer);
        }
        if (state.message == 'FINAL_STOP_REQUIREMENTS') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Enter a valid odometer and attach the required readable photo.',
              ),
            ),
          );
        }
        if (state.message == 'FINAL_STOP_SOURCE_VALIDATION_FAILED') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Final-stop Gate-Out PIN validation failed'),
            ),
          );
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

  Widget _buildHeader(BuildContext context, DriverVlsiStopTripState state) {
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
                      Text('VISI Trip Stop', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text('Driver', style: AppTypography.caption),
                    ],
                  ),
                ),
                /*IconButton(
                  tooltip: 'Search',
                  onPressed: () =>
                      _dispatch(context, DriverVlsiStopTripAction.toggleSearch),
                  icon: const Icon(
                    Icons.search,
                    color: AppColors.navy,
                    size: 24,
                  ),
                ),*/
              ],
            ),
          ),
          /*if (state.showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: TextField(
                onChanged: (value) => _dispatch(
                  context,
                  DriverVlsiStopTripAction.search,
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
            ),*/
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DriverVlsiStopTripState state) {
    if (state.finalStopStarted) {
      return _buildFinalStopContent(context, state);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('VISI stop context', style: _sectionTitle),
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
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Stop sequence', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                state.finalStopComplete
                    ? 'Final stop • Gate-Out acknowledged'
                    : state.firstDropGateInComplete
                    ? 'Intermediate stop • no PIN challenge'
                    : 'First drop • Gate-In PIN applies here only',
                style: _mutedText,
              ),
            ],
          ),
        ),
        if (state.firstDropGateInComplete)
          _statusCard(
            title: state.finalStopComplete
                ? 'VISI trip completed'
                : 'Continue the assigned VISI journey',
            message: state.finalStopComplete
                ? 'Final-stop odometer and Gate-Out PIN are acknowledged.'
                : 'Do not add an intermediate Gate-In or Gate-Out PIN.',
          ),
        if (state.query.isNotEmpty && !state.hasMatches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No VISI trip matches your search.', style: _mutedText),
          ),
      ],
    );
  }

  Widget _buildFinalStopContent(
    BuildContext context,
    DriverVlsiStopTripState state,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('VISI stop context', style: _sectionTitle),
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
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Stop sequence', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                state.finalStopComplete
                    ? 'Final stop • Gate-Out acknowledged'
                    : 'Final stop • final Gate-Out PIN only',
                style: _mutedText,
              ),
            ],
          ),
        ),
        if (state.finalStopComplete)
          _statusCard(
            title: 'VISI trip completed',
            message: 'Final-stop odometer and Gate-Out PIN are acknowledged.',
          )
        else ...[
          Text('Final stop odometer (km)', style: _bodyText),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('visi-final-stop-odometer'),
            initialValue: state.finalOdometer,
            keyboardType: TextInputType.number,
            onChanged: (value) => _dispatch(
              context,
              DriverVlsiStopTripAction.updateFinalOdometer,
              value: value,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.white,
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
            'Tap for sample 84,548 km. Readable photo required.',
            style: _helperText,
          ),
          const SizedBox(height: 16),
          _finalOdometerPhotoCard(context, state),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Final PIN / evidence prerequisite', style: _cardTitle),
                const SizedBox(height: 12),
                Text(
                  'Applicable final Gate-Out PIN validated by the source; '
                  'required evidence selected',
                  style: _mutedText,
                ),
              ],
            ),
          ),
        ],
        if (state.query.isNotEmpty && !state.hasMatches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No VISI trip matches your search.', style: _mutedText),
          ),
      ],
    );
  }

  Widget _finalOdometerPhotoCard(
    BuildContext context,
    DriverVlsiStopTripState state,
  ) {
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
                Icons.camera_alt_outlined,
                color: AppColors.navy,
                size: 22,
              ),
              const SizedBox(width: 12),
              Text('Final odometer photo', style: _bodyText),
            ],
          ),
          const SizedBox(height: 12),
          Text('Attach a clear photo of the affected area.', style: _mutedText),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: state.finalOdometerPhotoCaptured
                ? OutlinedButton(
                    onPressed: () => _dispatch(
                      context,
                      DriverVlsiStopTripAction.viewFinalOdometerEvidence,
                    ),
                    style: _outlinedButtonStyle(),
                    child: const Text('View evidence'),
                  )
                : FilledButton(
                    onPressed: () => _dispatch(
                      context,
                      DriverVlsiStopTripAction.captureFinalOdometerPhoto,
                    ),
                    style: _primaryButtonStyle(),
                    child: const Text('Capture photo'),
                  ),
          ),
          if (!state.finalOdometerPhotoCaptured) ...[
            const SizedBox(height: 10),
            Text(
              'Allow camera access when you capture a photo.',
              style: _mutedText,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, DriverVlsiStopTripState state) {
    final odometer = int.tryParse(
      state.finalOdometer.replaceAll(',', '').trim(),
    );
    final canConfirmFinalStop =
        odometer != null && odometer >= 0 && state.finalOdometerPhotoCaptured;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: state.finalStopStarted
            ? state.finalStopComplete
                  ? FilledButton(
                      onPressed: () => context.go('/home'),
                      style: _primaryButtonStyle(),
                      child: const Text('Back to authorised Home'),
                    )
                  : FilledButton(
                      onPressed: state.isLoading || !canConfirmFinalStop
                          ? null
                          : () => _dispatch(
                              context,
                              DriverVlsiStopTripAction.validateFinalStop,
                            ),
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
                          : canConfirmFinalStop
                          ? const Text('Confirm VISI Trip Stop')
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock_outline, size: 20),
                                SizedBox(width: 10),
                                Text('Confirm VISI Trip Stop'),
                              ],
                            ),
                    )
            : state.firstDropGateInComplete
            ? OutlinedButton(
                onPressed: () =>
                    _dispatch(context, DriverVlsiStopTripAction.startFinalStop),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  side: const BorderSide(color: AppColors.navy, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  textStyle: AppTypography.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Continue to final stop'),
              )
            : FilledButton(
                onPressed: () => _dispatch(
                  context,
                  DriverVlsiStopTripAction.openFirstDropGateIn,
                ),
                style: _primaryButtonStyle(),
                child: const Text('Open first-drop Gate-In'),
              ),
      ),
    );
  }

  Future<void> _openFirstDropGateIn(BuildContext context) async {
    final completed = await context.push<bool>(
      '/DriverDestinationGateIn',
      extra: true,
    );
    if (!context.mounted || completed != true) return;
    _dispatch(context, DriverVlsiStopTripAction.markFirstDropGateInComplete);
  }

  Future<void> _showFinalStopConfirmation(BuildContext context) async {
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
            Text('Confirm VISI Trip Stop?', style: _dialogTitle),
            const SizedBox(height: 16),
            Text('Assigned movement and actual actor', style: _bodyText),
            const SizedBox(height: 12),
            Text(
              'The applicable final PIN and mandatory odometer evidence are '
              'satisfied. Submit the final stop; await acknowledgement.',
              style: _mutedText,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: _primaryButtonStyle(),
              child: const Text('Confirm VISI Trip Stop'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: _outlinedButtonStyle(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    _dispatch(
      context,
      confirmed == true
          ? DriverVlsiStopTripAction.confirmFinalStop
          : DriverVlsiStopTripAction.cancelFinalStopConfirmation,
    );
  }

  Future<void> _showFinalOdometerEvidence(
    BuildContext context,
    String odometer,
  ) async {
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
            Text('Final odometer photo', style: _cardTitle),
            const SizedBox(height: 8),
            Text(
              'Sample readable odometer evidence · $odometer km',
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
          const Icon(Icons.info_outline, color: AppColors.navy, size: 22),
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

  void _dispatch(
    BuildContext context,
    DriverVlsiStopTripAction action, {
    String? value,
  }) {
    context.read<DriverVlsiStopTripBloc>().add(
      DriverVlsiStopTripActionEvent(action, value: value),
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
