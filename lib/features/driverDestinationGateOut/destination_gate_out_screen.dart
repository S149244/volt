import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_bloc.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_event.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_state.dart';

class DestinationGateOutScreen extends StatelessWidget {
  const DestinationGateOutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DestinationGateOutBloc, DestinationGateOutState>(
      listener: (context, state) {
        if (state.message == 'CONFIRM') _showConfirmation(context);
        if (state.message == 'INVALID_PIN') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('The sample Gate-Out PIN is invalid')),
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

  Widget _buildHeader(BuildContext context, DestinationGateOutState state) {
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
                      Text('Destination Gate-Out', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text('Driver', style: AppTypography.caption),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () =>
                      _dispatch(context, DestinationGateOutAction.toggleSearch),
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
                  DestinationGateOutAction.search,
                  value: value,
                ),
                decoration: InputDecoration(
                  hintText: 'Search shipment',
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

  Widget _buildContent(BuildContext context, DestinationGateOutState state) {
    final matches =
        'SHP-100245 Jaipur Hub HR 55 AB 1234 Rakesh Kumar '
                'TND-20031 Greater Noida'
            .toLowerCase()
            .contains(state.query.toLowerCase());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        Text('Leave the delivery stop', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SHP-100245 · Jaipur Hub', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                'HR 55 AB 1234 · Rakesh Kumar\n'
                'TND-20031 · Greater Noida → Jaipur Hub',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('POD status — independent', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                'POD review may continue after Gate-Out within the original '
                'shared deadline.',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Actual actor / event time', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                'Logged-in actor retained separately from assigned Driver; '
                'original capture time/time zone retained.',
                style: _mutedText,
              ),
            ],
          ),
        ),
        if (!state.gateOutAcknowledged) ...[
          _pinInput(context, state.pin),
        ] else
          _statusCard(
            icon: Icons.check_circle_outline,
            title: 'Destination Gate-Out acknowledged',
            message: 'Trip status and applicable tracking stop can refresh independently of POD review.',
            isSuccess: true,
          ),
        if (!matches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No shipment matches your search.', style: _mutedText),
          ),
      ],
    );
  }

  Widget _pinInput(BuildContext context, String pin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gate-Out PIN', style: _bodyText),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _dispatch(context, DestinationGateOutAction.tapPin),
            child: Row(
              children: [
                for (var index = 0; index < 4; index++) ...[
                  Expanded(
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border.all(
                          color: pin.isNotEmpty
                              ? AppColors.primary
                              : AppColors.grey,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.field),
                      ),
                      child: Text(
                        index < pin.length ? '•' : '—',
                        style: AppTypography.body.copyWith(
                          color: AppColors.navy,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  if (index < 3) const SizedBox(width: 4),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            pin.isEmpty
                ? 'Tap PIN to fill a masked four-digit sample; no real keyboard.'
                : 'Sample four-digit PIN entered. Tap PIN for an invalid example.',
            style: _mutedText,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, DestinationGateOutState state) {
    if (state.gateOutAcknowledged) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => context.push('/DriverTripSummary'),
            style: _primaryButtonStyle(),
            child: const Text('Open trip summary'),
          ),
        ),
      );
    }

    final pinReady = state.pin.length == 4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: state.isLoading || !pinReady
              ? null
              : () => _dispatch(context, DestinationGateOutAction.validatePin),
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
              : pinReady
              ? const Text('Validate sample PIN')
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 20),
                    SizedBox(width: 10),
                    Text('Validate and record Gate-Out'),
                  ],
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
            Text('Confirm Destination Gate-Out?', style: _dialogTitle),
            const SizedBox(height: 16),
            Text('SHP-100245 • applicable Jaipur Hub stop', style: _bodyText),
            const SizedBox(height: 12),
            Text(
              'Record the stop-specific validated event. Trip completion '
              'does not wait for POD approval. Preserve original capture time '
              'for the shared deadline.',
              style: _mutedText,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: _primaryButtonStyle(),
              child: const Text('Confirm Gate-Out'),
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
          ? DestinationGateOutAction.confirmGateOut
          : DestinationGateOutAction.cancelConfirmation,
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
    bool isSuccess = false,
  }) {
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
          Icon(
            icon,
            color: isSuccess ? AppColors.teal : AppColors.navy,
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
      disabledBackgroundColor: AppColors.mist,
      disabledForegroundColor: AppColors.navy,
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
    DestinationGateOutAction action, {
    String? value,
  }) {
    context.read<DestinationGateOutBloc>().add(
      DestinationGateOutActionEvent(action, value: value),
    );
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 20);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);
  static const TextStyle _dialogTitle = TextStyle(
    color: AppColors.navy,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );
}
