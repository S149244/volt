import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_bloc.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_event.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_state.dart';

class DriverActiveTripScreen extends StatelessWidget {
  const DriverActiveTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverActiveTripBloc, DriverActiveTripState>(
      listener: (context, state) {
        switch (state.message) {
          case 'DONE':
            context.pop();
          case 'GATE_IN':
            context.push('/DriverDestinationGateIn');
          case 'GATE_OUT':
            context.push('/DriverDestinationGateOut');
          case 'TRACK':
            context.push('/LiveShipmentTracking');
          case 'POD':
            context.push('/PendingPOD', extra: DemoRole.driver);
          case 'ISSUE':
            context.push(
              '/ReportAnIssue',
              extra: const {
                'shipmentId': 'SHP-100245',
                'tripId': 'TRP-240518-01',
                'route': 'Greater Noida → Jaipur Hub',
                'reporter': 'Rakesh Kumar',
              },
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
                Expanded(child: _buildTripDetails(context, state)),
                _buildFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DriverActiveTripState state) {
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
                      Text('Active trip', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text('Driver', style: AppTypography.caption),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search trip',
                  onPressed: () => context.read<DriverActiveTripBloc>().add(
                    DriverActiveTripActionEvent(
                      DriverActiveTripAction.toggleSearch,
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
                onChanged: (value) => context.read<DriverActiveTripBloc>().add(
                  DriverActiveTripActionEvent(
                    DriverActiveTripAction.search,
                    query: value,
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

  Widget _buildTripDetails(BuildContext context, DriverActiveTripState state) {
    final matches = 'SHP-100245 HR 55 AB 1234 Rakesh Kumar Greater Noida Jaipur'
        .toLowerCase()
        .contains(state.query.toLowerCase());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        Text('One way trip', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SHP-100245', style: _cardTitle),
              const SizedBox(height: 14),
              Text('HR 55 AB 1234 · Rakesh Kumar', style: _mutedText),
              const SizedBox(height: 4),
              Text('Greater Noida → Jaipur Hub', style: _mutedText),
            ],
          ),
        ),
        _statusCard(
          icon: Icons.check_circle_outline,
          title: 'Source Gate-Out acknowledged',
          description: 'The normal trip activated from the OTM event.',
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tracking / support', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                'In transit · Northline Logistics\n'
                'Transport desk: +91 •••••• 4821',
                style: _mutedText,
              ),
              const SizedBox(height: 14),
              Text('Shipment milestones', style: _mutedText),
              const SizedBox(height: 6),
              Text(
                'Gate-Out 11:30 · In transit 13:05\n'
                'Expected arrival 16:00 IST · 13 Nov 2026',
                style: _bodyText,
              ),
            ],
          ),
        ),
        // _card(
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Text('Order / tender / schedule', style: _cardTitle),
        //       const SizedBox(height: 14),
        //       Text(
        //         'TND-20031 · IND-30042 · 13 Nov 2026, 10:00 IST',
        //         style: _mutedText,
        //       ),
        //     ],
        //   ),
        // ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SKU / quantity / instructions', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                'PEP750 · Pepsi PET 750 ml\n'
                '120 cases · Deliver to Jaipur Hub, Gate 1',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _actionCard(
          title: 'Destination & Stops',
          subtitle: 'Jaipur Hub · Arrival and Gate-In',
          onTap: () =>
              _dispatch(context, DriverActiveTripAction.openDestinationGateIn),
        ),
        if (state.showStops)
          _card(
            child: Text(
              'Destination: Jaipur Hub, Gate 1\nExpected arrival: 16:00 IST',
              style: _mutedText,
            ),
          ),
        _actionCard(
          title: 'Submit POD',
          subtitle: 'Electronic or signed physical POD',
          onTap: () => _dispatch(context, DriverActiveTripAction.submitPod),
        ),
        // _actionCard(
        //   title: 'POD Status',
        //   subtitle: 'Submission, review and transfer',
        //   onTap: () =>
        //       _dispatch(context, DriverActiveTripAction.togglePodStatus),
        // ),
        if (state.showPodStatus)
          _card(
            child: Text(
              'POD submission, review and transfer are tracked separately.',
              style: _mutedText,
            ),
          ),
        /* _actionCard(
          title: 'Related documents',
          subtitle: 'DC-2026-0245 · EWB-2411260245',
          onTap: () =>
              _dispatch(context, DriverActiveTripAction.toggleDocuments),
        ),
        if (state.showDocuments)
          _card(
            child: Text(
              'Delivery challan: DC-2026-0245\nE-way bill: EWB-2411260245',
              style: _mutedText,
            ),
          ),*/
        _actionCard(
          title: 'Destination Gate-Out',
          subtitle: 'Verify stop PIN to complete gate-out',
          onTap: () =>
              _dispatch(context, DriverActiveTripAction.openDestinationGateOut),
        ),
        if (!matches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'No active shipment matches your search.',
              style: _mutedText,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () =>
                  _dispatch(context, DriverActiveTripAction.trackShipment),
              style: _primaryButtonStyle(),
              child: const Text('Track shipment'),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () =>
                  _dispatch(context, DriverActiveTripAction.reportIssue),
              style: _outlinedButtonStyle(),
              child: const Text('Report an issue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.teal, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 12),
                Text(description, style: _mutedText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCard({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey),
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _bodyText),
                      const SizedBox(height: 12),
                      Text(subtitle, style: _mutedText),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.navy,
                  size: 24,
                ),
              ],
            ),
          ),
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

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 20);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);

  void _dispatch(BuildContext context, DriverActiveTripAction action) {
    context.read<DriverActiveTripBloc>().add(
      DriverActiveTripActionEvent(action),
    );
  }
}
