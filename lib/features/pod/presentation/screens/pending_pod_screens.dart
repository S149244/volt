import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_state.dart';

class PendingPodScreens extends StatelessWidget {
  const PendingPodScreens({super.key, this.role});

  final DemoRole? role;

  static const List<_PendingShipment> _pendingShipments = [
    _PendingShipment(
      id: 'SHP-100245',
      details: 'Jaipur Hub · 120 shipped / 116 received · 4 cases short',
      due: 'Due 16 Nov, 17:00 IST',
      orders: [
        _PendingOrder(
          id: 'SO-100245-01',
          product: 'PEP750 · Pepsi PET 750 ml',
          shippedQuantity: '40',
          receivedQuantity: '38',
          affectedQuantity: '2',
          discrepancy: '2 cases missing at delivery · Draft saved',
        ),
        _PendingOrder(
          id: 'SO-100245-02',
          product: 'FAN750 · Fanta Orange 750 ml',
          shippedQuantity: '40',
          receivedQuantity: '40',
          affectedQuantity: '0',
          discrepancy: 'Received in full',
        ),
        _PendingOrder(
          id: 'SO-100245-03',
          product: 'AQF1000 · Aquafina 1 L',
          shippedQuantity: '40',
          receivedQuantity: '38',
          affectedQuantity: '2',
          discrepancy: '2 cases missing at delivery',
        ),
      ],
    ),
    _PendingShipment(
      id: 'SHP-100246',
      details: 'Agra Hub · 96 cases · POD not started',
      due: 'Due 16 Nov, 18:00 IST',
      orders: [
        _PendingOrder(
          id: 'SO-100246-01',
          product: 'PEP2000 · Pepsi PET 2 L',
          shippedQuantity: '96',
          receivedQuantity: '96',
          affectedQuantity: '0',
          discrepancy: 'POD not started',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activeRole = role ?? DemoUserSession.instance.activeRole;
    final isDistributor = activeRole == DemoRole.distributor;
    final subtitle = switch (activeRole) {
      DemoRole.driver => 'Driver',
      DemoRole.distributor => 'Distributor',
      DemoRole.transporter => 'Transporter',
      _ => activeRole?.displayName ?? 'Transporter',
    };

    return BlocConsumer<PendingPodBloc, PendingPodState>(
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
                  child: state.hasPod
                      ? _buildPendingList(context, state)
                      : _buildEmptyState(),
                ),
                _buildFooter(context, state, showRelatedStatus: !isDistributor),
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
                Text('Submit POD', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /* PopupMenuButton<bool>(
            tooltip: 'POD worklist',
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
            onSelected: (hasPod) => context.read<PendingPodBloc>().add(
              PendingPodActionEvent(
                PendingPodAction.selectRecord,
                hasPod: hasPod,
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: true, child: Text('Pending PODs')),
              PopupMenuItem(value: false, child: Text('No pending PODs')),
            ],
          ),*/
        ],
      ),
    );
  }

  Widget _buildPendingList(BuildContext context, PendingPodState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            children: [
              for (final shipment in _pendingShipments) ...[
                _shipmentCard(context, shipment),
                const SizedBox(height: 12),
              ],
              if (state.showRelatedStatus) ...[
                const SizedBox(height: 12),
                _relatedStatusCard(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _shipmentCard(BuildContext context, _PendingShipment shipment) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(shipment.id, style: _cardTitle),
          const SizedBox(height: 8),
          Text(shipment.details, style: _bodyText),
          const SizedBox(height: 4),
          Text(shipment.due, style: _smallText),
          const SizedBox(height: 12),
          for (var index = 0; index < shipment.orders.length; index++) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.grey),
            _orderRow(context, shipment, shipment.orders[index]),
          ],
        ],
      ),
    );
  }

  Widget _orderRow(
    BuildContext context,
    _PendingShipment shipment,
    _PendingOrder order,
  ) {
    final captureUri = Uri(
      path: '/CapturePOD',
      queryParameters: {
        'shipmentId': shipment.id,
        'orderId': order.id,
        'product': order.product,
        'shippedQuantity': order.shippedQuantity,
        'receivedQuantity': order.receivedQuantity,
        'affectedQuantity': order.affectedQuantity,
        'discrepancy': order.discrepancy,
      },
    );

    return Padding(
      key: ValueKey('pod-order-${order.id}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.id, style: _smallText),
                const SizedBox(height: 4),
                Text(order.product, style: _cardTitle),
                const SizedBox(height: 6),
                Text(
                  '${order.shippedQuantity} shipped · '
                  '${order.receivedQuantity} received · '
                  '${order.affectedQuantity} affected',
                  style: _smallText,
                ),
                const SizedBox(height: 4),
                Text(order.discrepancy, style: _smallText),
              ],
            ),
          ),
          SizedBox(
            width: 120,
            height: 40,
            child: FilledButton(
              onPressed: () => context.push(
                captureUri.toString(),
                extra: role ?? DemoUserSession.instance.activeRole,
              ),
              style: _submitPodButtonStyle(),
              child: const Text('Submit POD'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _relatedStatusCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Related status', style: _cardTitle),
          const SizedBox(height: 8),
          Text(
            'POD review and transfer acknowledgement are tracked separately.',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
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
                      Text('No pending PODs', style: _cardTitle),
                      const SizedBox(height: 8),
                      Text(
                        'There are no POD submissions currently assigned. '
                        'Refresh to check for updated work.',
                        style: _bodyText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    PendingPodState state, {
    required bool showRelatedStatus,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.hasPod && showRelatedStatus)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => context.read<PendingPodBloc>().add(
                  PendingPodActionEvent(PendingPodAction.viewRelatedStatus),
                ),
                style: _outlinedButtonStyle(),
                child: Text(
                  state.showRelatedStatus
                      ? 'Hide related status'
                      : 'View related status',
                ),
              ),
            ),
          if (state.hasPod && showRelatedStatus) const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => context.read<PendingPodBloc>().add(
                PendingPodActionEvent(PendingPodAction.backToWork),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Back'),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 13);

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

  ButtonStyle _submitPodButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _PendingShipment {
  const _PendingShipment({
    required this.id,
    required this.details,
    required this.due,
    required this.orders,
  });

  final String id;
  final String details;
  final String due;
  final List<_PendingOrder> orders;
}

class _PendingOrder {
  const _PendingOrder({
    required this.id,
    required this.product,
    required this.shippedQuantity,
    required this.receivedQuantity,
    required this.affectedQuantity,
    required this.discrepancy,
  });

  final String id;
  final String product;
  final String shippedQuantity;
  final String receivedQuantity;
  final String affectedQuantity;
  final String discrepancy;
}
