import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_bloc.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_event.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_state.dart';

class DestinationGateInScreen extends StatelessWidget {
  const DestinationGateInScreen({
    super.key,
    this.showStopDetailsButton = false,
  });

  final bool showStopDetailsButton;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DestinationGateInBloc, DestinationGateInState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
        if (state.message == 'INVALID_PIN') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Enter the six-digit Gate-In PIN')),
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
                if (!state.gateInAcknowledged)
                  _buildFooter(context, state)
                else if (showStopDetailsButton)
                  _buildStopDetailsFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DestinationGateInState state) {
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
                      Text('Destination Gate-In', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text('Driver', style: AppTypography.caption),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () => context.read<DestinationGateInBloc>().add(
                    DestinationGateInActionEvent(
                      DestinationGateInAction.toggleSearch,
                    ),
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
                onChanged: (value) => context.read<DestinationGateInBloc>().add(
                  DestinationGateInActionEvent(
                    DestinationGateInAction.search,
                    value: value,
                  ),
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

  Widget _buildContent(BuildContext context, DestinationGateInState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      children: [
        Text('Arrival and Gate-In', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SHP-100245', style: _cardTitle),
              const SizedBox(height: 16),
              Text('HR 55 AB 1234 · Rakesh Kumar', style: _mutedText),
              const SizedBox(height: 4),
              Text('Greater Noida → Jaipur Hub', style: _mutedText),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Stop / arrival source', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                'Jaipur Distribution Hub · Stop 1\n'
                'Geofence arrival: 13 Nov 2026, 15:40 IST',
                style: _mutedText,
              ),
            ],
          ),
        ),
        if (!state.gateInAcknowledged) ...[
          _pinInput(context, state.pin),
          const SizedBox(height: 16),
          _statusCard(
            icon: Icons.info_outline,
            title: state.arrivalRecorded
                ? 'Arrival acknowledged'
                : 'Geofence confirmed',
            message: state.arrivalRecorded
                ? 'Enter and validate the Distributor-shared PIN for the '
                      'separate Gate-In event.'
                : 'Record arrival separately before the PIN-controlled '
                      'Destination Gate-In.',
          ),
        ] else
          _statusCard(
            icon: Icons.check_circle_outline,
            title: 'Destination Gate-In acknowledged',
            message: 'Arrival and the PIN-controlled Gate-In are separate recorded events.',
            isSuccess: true,
          ),
        if (state.query.isNotEmpty &&
            !'SHP-100245'.toLowerCase().contains(state.query.toLowerCase()))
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
          Text('Gate-In PIN', style: _bodyText),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: Stack(
              children: [
                IgnorePointer(
                  child: Row(
                    children: [
                      for (var index = 0; index < 6; index++) ...[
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
                              borderRadius: BorderRadius.circular(
                                AppRadii.field,
                              ),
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
                        if (index < 5) const SizedBox(width: 4),
                      ],
                    ],
                  ),
                ),
                TextField(
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  obscureText: true,
                  obscuringCharacter: '•',
                  onChanged: (value) => _dispatch(
                    context,
                    DestinationGateInAction.enterPin,
                    value,
                  ),
                  style: const TextStyle(
                    color: Colors.transparent,
                    fontSize: 1,
                  ),
                  cursorColor: Colors.transparent,
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Enter the PIN shared by this stop’s Distributor; never reveal it back to Driver.',
            style: _mutedText,
          ),
        ],
      ),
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

  Widget _buildFooter(BuildContext context, DestinationGateInState state) {
    final isReady = state.arrivalRecorded;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: state.isLoading || (isReady && state.pin.length != 6)
              ? null
              : () => context.read<DestinationGateInBloc>().add(
                  DestinationGateInActionEvent(
                    isReady
                        ? DestinationGateInAction.validateGateIn
                        : DestinationGateInAction.recordArrival,
                  ),
                ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: state.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : Text(isReady ? 'Validate Gate-In' : 'Record arrival'),
        ),
      ),
    );
  }

  Widget _buildStopDetailsFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: () => context.pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('View stop details'),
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

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 20);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);

  void _dispatch(
    BuildContext context,
    DestinationGateInAction action,
    String? value,
  ) {
    context.read<DestinationGateInBloc>().add(
      DestinationGateInActionEvent(action, value: value),
    );
  }
}
