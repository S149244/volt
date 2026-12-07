import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_bloc.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_event.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_state.dart';

class ShipmentCompleteScreens extends StatelessWidget {
  const ShipmentCompleteScreens({super.key});

  static const _completedShipments = [
    _CompletedShipment(
      id: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      route: 'Greater Noida → Jaipur Hub',
      completedAt: '13 Nov, 17:00 IST',
      podStatus: 'POD approved · Invoice review pending',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final role = DemoUserSession.instance.activeRole;
    final isTransporter = role == DemoRole.transportationPlanner;

    return BlocConsumer<ShipmentCompleteBloc, ShipmentCompleteState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final hasCompletedShipments =
            isTransporter && _completedShipments.isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, isTransporter),
                Expanded(
                  child: state.showDetail && hasCompletedShipments
                      ? _buildShipmentSummary(context, state)
                      : _buildHistory(
                          context,
                          state,
                          hasCompletedShipments: hasCompletedShipments,
                          isTransporter: isTransporter,
                        ),
                ),
                _buildFooter(context, state, hasCompletedShipments),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isTransporter) {
    return Container(
      height: 68,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                Text('Completed shipments', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  isTransporter ? 'Transporter' : 'Authorised history user',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
         /* IconButton(
            tooltip: 'Search',
            onPressed: () {},
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildHistory(
    BuildContext context,
    ShipmentCompleteState state, {
    required bool hasCompletedShipments,
    required bool isTransporter,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Completed shipments',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Authorised date window', style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(
                      isTransporter
                          ? 'Latest three dates on which shipment data exists '
                                'in OTM; not necessarily consecutive calendar days.'
                          : 'Role-specific three-calendar-day mobile window '
                                'where applicable; do not extend the authorised range.',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              if (state.isLoading)
                _statusCard(
                  icon: Icons.sync,
                  title: 'Refreshing history',
                  message: 'Loading completed shipment records.',
                )
              else if (hasCompletedShipments) ...[
                for (
                  var index = 0;
                  index < _completedShipments.length;
                  index++
                ) ...[
                  _shipmentCard(_completedShipments[index]),
                  const SizedBox(height: 10),
                  _outlinedButton(
                    label: 'View shipment summary',
                    onPressed: () => {  context.push('/POD') }  /*context.read<ShipmentCompleteBloc>().add(
                      ShipmentCompleteActionEvent(
                        ShipmentCompleteAction.openShipment,
                        recordIndex: index,
                      ),
                    ),*/
                  ),
                  const SizedBox(height: 12),
                ],
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Approved KPI view', style: _cardTitle),
                      const SizedBox(height: 10),
                      Text(
                        '18 completed · 3 PODs awaiting review',
                        style: _bodyText,
                      ),
                    ],
                  ),
                ),
              ] else
                _statusCard(
                  icon: Icons.info_outline,
                  title: 'No completed shipments',
                  message: 'Select a shipment to view delivery, POD and invoice details.',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentSummary(
    BuildContext context,
    ShipmentCompleteState state,
  ) {
    final shipment = _completedShipments[state.selectedRecord];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Shipment summary',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _shipmentCard(shipment),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery and POD', style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(shipment.podStatus, style: _bodyText),
                    if (state.showPodStatus) ...[
                      const SizedBox(height: 8),
                      Text(
                        'POD review and transfer are tracked separately.',
                        style: _smallText,
                      ),
                    ],
                  ],
                ),
              ),
              _actionCard(
                title: 'POD status',
                subtitle: 'Submission, review and transfer',
                onTap: () => context.read<ShipmentCompleteBloc>().add(
                  ShipmentCompleteActionEvent(
                    ShipmentCompleteAction.togglePodStatus,
                  ),
                ),
              ),
              _actionCard(
                title: 'Related documents',
                subtitle: 'DC-2026-0245 · EWB-2411260245',
                onTap: () => context.read<ShipmentCompleteBloc>().add(
                  ShipmentCompleteActionEvent(
                    ShipmentCompleteAction.toggleRelatedDocuments,
                  ),
                ),
              ),
              if (state.showRelatedDocuments)
                _card(
                  child: Text(
                    'Delivery challan and e-way bill references are shown '
                    'from the source shipment.',
                    style: _bodyText,
                  ),
                ),
              if (state.showTracking)
                _card(
                  child: Text(
                    'Shipment completed ${shipment.completedAt}.',
                    style: _bodyText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    ShipmentCompleteState state,
    bool hasCompletedShipments,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: state.isLoading
                  ? null
                  : () => context.read<ShipmentCompleteBloc>().add(
                      ShipmentCompleteActionEvent(
                        ShipmentCompleteAction.refreshHistory,
                      ),
                    ),
              style: _outlinedStyle(),
              child: state.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Refresh history'),
            ),
          ),
          if (state.showDetail && hasCompletedShipments) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: () => context.read<ShipmentCompleteBloc>().add(
                  ShipmentCompleteActionEvent(
                    ShipmentCompleteAction.backToList,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  backgroundColor: AppColors.white,
                ),
                child: const Text('Back to completed shipments'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _shipmentCard(_CompletedShipment shipment) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shipment.id, style: _cardTitle),
          const SizedBox(height: 10),
          Text(
            '${shipment.vehicle} · ${shipment.route}\n'
            'Completed ${shipment.completedAt}\n${shipment.podStatus}',
            style: _bodyText,
          ),
        ],
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.navy, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 10),
                Text(message, style: _smallText),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: Container(
            padding: const EdgeInsets.all(14),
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
                      const SizedBox(height: 8),
                      Text(subtitle, style: _smallText),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.navy),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  Widget _outlinedButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: _outlinedStyle(),
        child: Text(label),
      ),
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 13);

  ButtonStyle _outlinedStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      side: const BorderSide(color: AppColors.navy, width: 1.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _CompletedShipment {
  const _CompletedShipment({
    required this.id,
    required this.vehicle,
    required this.route,
    required this.completedAt,
    required this.podStatus,
  });

  final String id;
  final String vehicle;
  final String route;
  final String completedAt;
  final String podStatus;
}
