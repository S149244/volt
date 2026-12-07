import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_bloc.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_event.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_state.dart';
import 'package:volt/features/dristributorIncomingShipments/repository/incoming_shipments_repo.dart';

class IncomingShipmentsScreen extends StatelessWidget {
  const IncomingShipmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IncomingShipmentsBloc, IncomingShipmentsState>(
      listener: (context, state) {
        switch (state.message) {
          case 'SHIPMENT':
          case 'DELIVERY_HISTORY':
            final shipment = state.selectedShipment;
            if (shipment == null) break;
            print('va -->'+shipment.actionLabel,);
            if (shipment.actionLabel.contains('PINs')||(shipment.actionLabel.contains('View shipment'))) {
              context.push(
                '/DistributorDestinationGateIn',
                extra: <String, String>{
                  'shipmentId': shipment.shipmentId,
                  'plant': shipment.plant,
                  'vehicle': shipment.vehicle,
                  'driver': shipment.driver,
                  'transporter': shipment.transporter,
                  'eta': shipment.eta,
                  'product': 'PEP750 · Pepsi PET 750 ml · ${shipment.cases}',
                },
              );
            } else if (shipment.isDelivered) {
              context.push('/CompleteShipment', extra: DemoRole.distributor);
            } else {
              // _showShipmentDetails(context, shipment);
            }
          case 'SHIPMENT_NOT_FOUND':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Shipment details are unavailable.'),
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
                _buildFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, IncomingShipmentsState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox(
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
              child: state.showSearch
                  ? TextField(
                      autofocus: true,
                      onChanged: (value) =>
                          _dispatch(context, SearchIncomingShipments(value)),
                      decoration: const InputDecoration(
                        hintText: 'Search incoming shipments',
                        border: InputBorder.none,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Incoming Shipments', style: _headerTitle),
                        const SizedBox(height: 4),
                        Text('Distributor', style: AppTypography.caption),
                      ],
                    ),
            ),
            IconButton(
              tooltip: 'Search',
              onPressed: () {
                final bloc = context.read<IncomingShipmentsBloc>();
                bloc.add(SearchIncomingShipments(''));
                bloc.add(ToggleIncomingShipmentSearch(!state.showSearch));
              },
              icon: Icon(
                state.showSearch ? Icons.close : Icons.search,
                color: AppColors.navy,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, IncomingShipmentsState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('Incoming Shipments', style: _sectionTitle),
        const SizedBox(height: 14),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.filteredShipments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No incoming shipments match your search.',
              style: _mutedText,
            ),
          )
        else
          ...state.filteredShipments.map(
            (shipment) => _shipmentCard(context, shipment),
          ),
      ],
    );
  }

  Widget _shipmentCard(BuildContext context, IncomingShipment shipment) {
    final details = <String>[
      '${shipment.plant} · ${shipment.vehicle}',
      if (shipment.driver.isNotEmpty || shipment.transporter.isNotEmpty)
        [
          shipment.driver,
          shipment.transporter,
        ].where((part) => part.isNotEmpty).join(' · '),
      if (shipment.cases.isNotEmpty && shipment.eta.isNotEmpty)
        '${shipment.cases} · ${shipment.eta}'
      else if (shipment.cases.isNotEmpty)
        shipment.cases,
      shipment.status,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shipment.shipmentId, style: _cardTitle),
          const SizedBox(height: 8),
          Text(details.join('\n'), style: _detailsText),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () =>
                  _dispatch(context, OpenIncomingShipment(shipment.shipmentId)),
              style: _outlinedButtonStyle(),
              child: Text(shipment.actionLabel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: () => context.pop(),
          style: _outlinedButtonStyle(),
          child: const Text('Back'),
        ),
      ),
    );
  }

  Future<void> _showShipmentDetails(
    BuildContext context,
    IncomingShipment shipment,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        title: Text(
          shipment.isDelivered ? 'Delivery history' : 'Shipment details',
          style: _cardTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogInfo('Shipment ID', shipment.shipmentId),
            _dialogInfo('Plant', shipment.plant),
            _dialogInfo('Vehicle', shipment.vehicle),
            if (shipment.driver.isNotEmpty)
              _dialogInfo('Driver', shipment.driver),
            if (shipment.transporter.isNotEmpty)
              _dialogInfo('Transporter', shipment.transporter),
            if (shipment.cases.isNotEmpty)
              _dialogInfo('Quantity', shipment.cases),
            if (shipment.eta.isNotEmpty) _dialogInfo('Arrival', shipment.eta),
            _dialogInfo('Status', shipment.status),
            if (shipment.actionLabel.contains('PINs')) ...[
              const SizedBox(height: 8),
              Text(
                'PIN details are available to authorised users for this shipment.',
                style: _mutedText,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    _dispatch(context, const CloseIncomingShipment());
  }

  Widget _dialogInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text('$label: $value', style: _detailsText),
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

  void _dispatch(BuildContext context, IncomingShipmentsEvent event) {
    context.read<IncomingShipmentsBloc>().add(event);
  }

  static final _headerTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _sectionTitle = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 28,
    height: 34 / 28,
  );
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _detailsText = AppTypography.body.copyWith(fontSize: 14);
  static final _mutedText = AppTypography.caption.copyWith(
    fontSize: 14,
    height: 20 / 14,
  );
}
