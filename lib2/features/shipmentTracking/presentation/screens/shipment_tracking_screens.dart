import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_bloc.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_event.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_state.dart';

class ShipmentTrackingScreens extends StatelessWidget {
  const ShipmentTrackingScreens({super.key, this.role});

  final DemoRole? role;

  static const List<_Shipment> _shipments = [
    _Shipment(
      id: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      status: 'In transit · ETA 13 Nov, 16:00 IST',
      milestoneTitle: 'Source Gate-Out acknowledged',
      milestoneDescription: 'The normal trip activated from the OTM event.',
      tender: 'TND-20031',
      indent: 'IND-30042',
      quantity: '120 cases',
      destination: 'Jaipur Hub, Gate 1',
      trackingStatus: 'In transit · Northline Logistics',
      desk: '+91 ***** 4821',
      gateOut: '11:30',
      currentTime: '13:05',
      arrival: '16:00 IST · 13 Nov 2026',
      document: 'DC-2026-0245 · EWB-2411260245',
      isActive: true,
    ),
    _Shipment(
      id: 'SHP-100246',
      vehicle: 'HR 38 CD 7890',
      driver: 'Sunil Singh',
      route: 'Greater Noida → Agra Hub',
      status: 'Loading',
      milestoneTitle: 'Placement required',
      milestoneDescription: 'This assigned trip is not active yet.',
      tender: 'TND-20032',
      indent: 'IND-30043',
      quantity: '96 cases',
      destination: 'Agra Hub, Gate 1',
      trackingStatus: 'Awaiting vehicle placement · Northline Logistics',
      desk: '+91 ***** 4821',
      gateOut: 'Pending',
      currentTime: 'Awaiting placement',
      arrival: 'Not available',
      document: 'DC-2026-0246 · EWB-2411260246',
      isActive: true,
    ),
    _Shipment(
      id: 'STO-100248',
      vehicle: 'RJ 14 KL 2468',
      driver: 'Deepak Yadav',
      route: 'Greater Noida → Bhiwadi',
      status: 'Unloading completed',
      milestoneTitle: 'Delivery completed',
      milestoneDescription: 'Destination arrival recorded.',
      tender: 'TND-20028',
      indent: 'IND-30039',
      quantity: '84 cases',
      destination: 'Bhiwadi Depot, Gate 2',
      trackingStatus: 'Delivered · Northline Logistics',
      desk: '+91 ***** 4821',
      gateOut: '09:15',
      currentTime: '14:42',
      arrival: '14:42 IST · 13 Nov 2026',
      document: 'DC-2026-0248 · EWB-2411260248',
      isActive: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activeRole = role ?? DemoUserSession.instance.activeRole;
    final isTransporter = activeRole == DemoRole.transporter;

    return BlocConsumer<ShipmentTrackingBloc, ShipmentTrackingState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final shipment = _shipments[state.selectedRecord];
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state, isTransporter, activeRole),
                Expanded(
                  child: isTransporter && !state.showDetail
                      ? _buildActiveShipments(context, state)
                      : _buildShipmentDetails(context, state, shipment),
                ),
                _buildFooter(context, state, isTransporter),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ShipmentTrackingState state,
    bool isTransporter,
    DemoRole? activeRole,
  ) {
    return Container(
      height: 68,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (isTransporter && state.showDetail) {
                context.read<ShipmentTrackingBloc>().add(
                  ShipmentTrackingActionEvent(
                    ShipmentTrackingAction.backToList,
                  ),
                );
              } else {
                context.pop();
              }
            },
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
                Text(
                  isTransporter && !state.showDetail
                      ? 'Active Shipments'
                      : 'Shipment details',
                  style: AppTypography.title,
                ),
                const SizedBox(height: 4),
                Text(
                  isTransporter
                      ? 'Transporter'
                      : '${activeRole?.displayName ?? 'Authorised user'} · Read-only',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          /* PopupMenuButton<int>(
            tooltip: 'Choose shipment',
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
            onSelected: (index) => context.read<ShipmentTrackingBloc>().add(
              ShipmentTrackingActionEvent(
                ShipmentTrackingAction.selectRecord,
                recordIndex: index,
              ),
            ),
            itemBuilder: (context) => [
              for (var index = 0; index < _shipments.length; index++)
                PopupMenuItem(value: index, child: Text(_shipments[index].id)),
            ],
          ),*/
        ],
      ),
    );
  }

  Widget _buildActiveShipments(
    BuildContext context,
    ShipmentTrackingState state,
  ) {
    final active = _shipments.asMap().entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Active Shipments',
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
              for (final entry in active)
                _card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.value.id, style: _cardTitle),
                      const SizedBox(height: 8),
                      Text(
                        '${entry.value.vehicle} · ${entry.value.driver}\n'
                        '${entry.value.route}\n${entry.value.status}',
                        style: _smallText,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () {
                            final bloc = context.read<ShipmentTrackingBloc>();
                            bloc
                              ..add(
                                ShipmentTrackingActionEvent(
                                  ShipmentTrackingAction.selectRecord,
                                  recordIndex: entry.key,
                                ),
                              )
                              ..add(
                                ShipmentTrackingActionEvent(
                                  ShipmentTrackingAction.openShipment,
                                ),
                              );
                          },
                          style: _outlinedStyle(),
                          child: const Text('Open shipment'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentDetails(
    BuildContext context,
    ShipmentTrackingState state,
    _Shipment shipment,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Your normal shipment',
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
                    Text(shipment.id, style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(
                      '${shipment.vehicle} · ${shipment.driver}\n'
                      '${shipment.route}',
                      style: _smallText,
                    ),
                  ],
                ),
              ),
              _card(
                outlined: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      shipment.isActive
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      color: AppColors.teal,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(shipment.milestoneTitle, style: _bodyText),
                          const SizedBox(height: 8),
                          Text(
                            shipment.milestoneDescription,
                            style: _smallText,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order / tender / schedule', style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(
                      '${shipment.tender} · ${shipment.indent} · '
                      '13 Nov 2026, 10:00 IST',
                      style: _smallText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SKU / quantity / instructions', style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(
                      'PEP750 · Pepsi PET 750 ml\n'
                      '${shipment.quantity} · Deliver to ${shipment.destination}',
                      style: _smallText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tracking / support', style: _cardTitle),
                    const SizedBox(height: 10),
                    Text(
                      '${shipment.trackingStatus}\n'
                      'Transport desk: ${shipment.desk}',
                      style: _smallText,
                    ),
                    if (state.showTracking) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Shipment milestones\n'
                        'Gate-Out ${shipment.gateOut} · '
                        'In transit ${shipment.currentTime}\n'
                        'Expected arrival ${shipment.arrival}',
                        style: _smallText,
                      ),
                    ],
                  ],
                ),
              ),
              _actionCard(
                title: 'POD Status',
                subtitle: 'Submission, review and transfer',
                onTap: () => context.push('/POD'),
                /*context.read<ShipmentTrackingBloc>().add(
                  ShipmentTrackingActionEvent(
                    ShipmentTrackingAction.togglePodStatus,
                  ),
                ),*/
              ),
              /*if (state.showPodStatus)
                _card(
                  outlined: true,
                  child: Text(
                    'POD status is available through the authorised POD '
                    'review workflow.',
                    style: _smallText,
                  ),
                ),*/
              _actionCard(
                title: 'Related documents',
                subtitle: shipment.document,
                onTap: () => context.read<ShipmentTrackingBloc>().add(
                  ShipmentTrackingActionEvent(
                    ShipmentTrackingAction.toggleRelatedDocuments,
                  ),
                ),
              ),
              if (state.showRelatedDocuments)
                _card(
                  outlined: true,
                  child: Text(
                    'Delivery challan and e-way bill references are shown '
                    'from the source shipment.',
                    style: _smallText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionCard({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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

  Widget _buildFooter(
    BuildContext context,
    ShipmentTrackingState state,
    bool isTransporter,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.showDetail)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => context.read<ShipmentTrackingBloc>().add(
                  ShipmentTrackingActionEvent(
                    ShipmentTrackingAction.openTracking,
                  ),
                ),
                style: _outlinedStyle(),
                child: Text(
                  state.showTracking ? 'Hide milestones' : 'Track shipment',
                ),
              ),
            ),
          if (state.showDetail) const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                if (isTransporter && state.showDetail) {
                  context.read<ShipmentTrackingBloc>().add(
                    ShipmentTrackingActionEvent(
                      ShipmentTrackingAction.backToList,
                    ),
                  );
                } else {
                  context.read<ShipmentTrackingBloc>().add(
                    ShipmentTrackingActionEvent(
                      ShipmentTrackingAction.backToWork,
                    ),
                  );
                }
              },
              style: _outlinedStyle(),
              child: Text(isTransporter && !state.showDetail ? 'Back' : 'Back'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    bool outlined = false,
    EdgeInsetsGeometry margin = const EdgeInsets.only(bottom: 12),
  }) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 15);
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

class _Shipment {
  const _Shipment({
    required this.id,
    required this.vehicle,
    required this.driver,
    required this.route,
    required this.status,
    required this.milestoneTitle,
    required this.milestoneDescription,
    required this.tender,
    required this.indent,
    required this.quantity,
    required this.destination,
    required this.trackingStatus,
    required this.desk,
    required this.gateOut,
    required this.currentTime,
    required this.arrival,
    required this.document,
    required this.isActive,
  });

  final String id;
  final String vehicle;
  final String driver;
  final String route;
  final String status;
  final String milestoneTitle;
  final String milestoneDescription;
  final String tender;
  final String indent;
  final String quantity;
  final String destination;
  final String trackingStatus;
  final String desk;
  final String gateOut;
  final String currentTime;
  final String arrival;
  final String document;
  final bool isActive;
}
