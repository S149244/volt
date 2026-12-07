import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_bloc.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_event.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_state.dart';

class CompleteShipmentScreens extends StatelessWidget {
  const CompleteShipmentScreens({super.key, this.role});

  final DemoRole? role;

  @override
  Widget build(BuildContext context) {
    final activeRole = role ?? DemoUserSession.instance.activeRole;
    final subtitle = activeRole?.displayName ?? 'Transporter';

    return BlocConsumer<CompleteShipmentBloc, CompleteShipmentState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, subtitle),
                Expanded(
                  child: state.showDetails
                      ? _buildShipmentSummary(context)
                      : _buildHistory(context, state, activeRole),
                ),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, String subtitle) {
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
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Search completed shipments',
            onPressed: () => context.read<CompleteShipmentBloc>().add(
              CompleteShipmentActionEvent(CompleteShipmentAction.openFilters),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildHistory(
    BuildContext context,
    CompleteShipmentState state,
    DemoRole? activeRole,
  ) {
    final matchingShipments = _shipments.where((shipment) {
      final query = state.searchQuery.trim().toLowerCase();
      return query.isEmpty ||
          '${shipment.id} ${shipment.vehicle} ${shipment.route}'
              .toLowerCase()
              .contains(query);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Text(
            'Completed shipments',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        if (state.showFilters)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (value) => context.read<CompleteShipmentBloc>().add(
                CompleteShipmentActionEvent(
                  CompleteShipmentAction.selectFilter,
                  filterValue: value,
                ),
              ),
              onSubmitted: (_) => context.read<CompleteShipmentBloc>().add(
                CompleteShipmentActionEvent(
                  CompleteShipmentAction.applyFilters,
                ),
              ),
              decoration: InputDecoration(
                hintText: 'Search shipments',
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              /*_card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Authorised date window', style: _cardTitle),
                    const SizedBox(height: 16),
                    Text(
                      activeRole == DemoRole.distributor
                          ? 'Role-specific three-calendar-day mobile window '
                                'where applicable; do not extend the authorised range.'
                          : 'Latest three dates on which shipment data exists in '
                                'OTM; not necessarily consecutive calendar days.',
                      style: _mutedText,
                    ),
                  ],
                ),
              ),*/
              if (state.isLoading)
                _card(
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 12),
                      Text('Refreshing history', style: _bodyText),
                    ],
                  ),
                )
              else if (matchingShipments.isNotEmpty) ...[
                for (final shipment in matchingShipments) ...[
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shipment.id, style: _cardTitle),
                        const SizedBox(height: 16),
                        Text(
                          '${shipment.vehicle} · ${shipment.route}\n'
                          'Completed ${shipment.completedAt}\n'
                          '${shipment.podStatus}',
                          style: _mutedText,
                        ),
                      ],
                    ),
                  ),
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 52,
                  //   child: OutlinedButton(
                  //     onPressed: () => context.read<CompleteShipmentBloc>().add(
                  //       CompleteShipmentActionEvent(
                  //         CompleteShipmentAction.openShipment,
                  //       ),
                  //     ),
                  //     style: _outlinedButtonStyle(),
                  //     child: const Text('View shipment summary'),
                  //   ),
                  // ),
                  const SizedBox(height: 16),
                ],
              ] else
                _card(
                  child: Text(
                    'No completed shipments match your search.',
                    style: _bodyText,
                  ),
                ),
              // _card(
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text('Approved KPI view', style: _cardTitle),
              //       const SizedBox(height: 16),
              //       Text(
              //         '18 completed · 3 PODs awaiting review',
              //         style: _mutedText,
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentSummary(BuildContext context) {
    final shipment = _shipments.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      children: [
        Text(
          'Shipment summary',
          style: AppTypography.section.copyWith(
            color: AppColors.navy,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shipment.id, style: _cardTitle),
              const SizedBox(height: 12),
              Text(
                '${shipment.vehicle} · ${shipment.route}\n'
                'Completed ${shipment.completedAt}\n'
                '${shipment.podStatus}',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Approved KPI view', style: _cardTitle),
              const SizedBox(height: 12),
              Text('18 completed · 3 PODs awaiting review', style: _mutedText),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, CompleteShipmentState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton(
          onPressed: state.isLoading
              ? null
              : () => context.read<CompleteShipmentBloc>().add(
                  CompleteShipmentActionEvent(
                    state.showDetails
                        ? CompleteShipmentAction.backToOverview
                        : CompleteShipmentAction.refreshHistory,
                  ),
                ),
          style: _outlinedButtonStyle(),
          child: Text(
            state.showDetails
                ? 'Back to completed shipments'
                : 'Refresh history',
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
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

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);

  static const _shipments = [
    _CompletedShipment(
      id: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      route: 'Greater Noida → Jaipur Hub',
      completedAt: '13 Nov,17:00 IST',
      podStatus: 'POD approved · Invoice review pending',
    ),
  ];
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
