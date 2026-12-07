import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_bloc.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_event.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_state.dart';

class DristributorGateInScreen extends StatelessWidget {
  const DristributorGateInScreen({
    super.key,
    this.shipmentId = 'SHP-100245',
    this.stop = 'Stop 1',
    this.route = 'Greater Noida Plant → Jaipur Distribution Hub',
    this.vehicle = 'HR 55 AB 1234',
    this.driver = 'Rakesh Kumar',
    this.transporter = 'Northline Logistics',
    this.eta = 'ETA 13 Nov, 16:00 IST',
    this.product = 'PEP750 · Pepsi PET 750 ml · 120 cases',
  });

  final String shipmentId;
  final String stop;
  final String route;
  final String vehicle;
  final String driver;
  final String transporter;
  final String eta;
  final String product;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DistributorGateInBloc, DistributorGateInState>(
      listener: (context, state) async {
        final message = state.message;
        if (message == null) return;
        if (message.startsWith('COPY_GATE_IN:') ||
            message.startsWith('COPY_GATE_OUT:')) {
          final pin = message.substring(message.indexOf(':') + 1);
          await Clipboard.setData(ClipboardData(text: pin));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('PIN copied')));
        } else if (message == 'PIN_SHARED') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Applicable PIN shared with driver')),
          );
        } else if (message == 'PIN_SHARE_FAILED') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN could not be shared')),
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

  Widget _buildHeader(BuildContext context, DistributorGateInState state) {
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
                      onChanged: (value) => _dispatch(
                        context,
                        DistributorGateInAction.search,
                        value: value,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search shipment',
                        border: InputBorder.none,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Incoming shipment details', style: _headerTitle),
                        const SizedBox(height: 4),
                        Text('Distributor', style: AppTypography.caption),
                      ],
                    ),
            ),
            IconButton(
              tooltip: 'Search',
              onPressed: () =>
                  _dispatch(context, DistributorGateInAction.toggleSearch),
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

  Widget _buildContent(BuildContext context, DistributorGateInState state) {
    final visible =
        '$shipmentId $stop $route $vehicle $driver $transporter $eta $product'
            .toLowerCase()
            .contains(state.query.toLowerCase());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('Incoming shipment details', style: _sectionTitle),
        const SizedBox(height: 14),
        if (visible) ...[
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$shipmentId · $stop', style: _cardTitle),
                const SizedBox(height: 8),
                Text(
                  '$route\n$vehicle · $driver\n$transporter · $eta\n$product',
                  style: _detailsText,
                ),
              ],
            ),
          ),
          _pinCard(
            context,
            title: 'Gate-In PIN',
            pin: state.gateInPin,
            isVisible: state.gateInPinVisible,
            toggleAction: DistributorGateInAction.toggleGateInPin,
            copyAction: DistributorGateInAction.copyGateInPin,
          ),
          _pinCard(
            context,
            title: 'Gate-Out PIN',
            pin: state.gateOutPin,
            isVisible: state.gateOutPinVisible,
            toggleAction: DistributorGateInAction.toggleGateOutPin,
            copyAction: DistributorGateInAction.copyGateOutPin,
          ),
          const SizedBox(height: 2),
          Text(
            'PINs apply only to $shipmentId, $stop. Share with the assigned '
            'Driver at the relevant gate.',
            style: _detailsText,
          ),
        ] else
          Text('No shipment matches your search.', style: _mutedText),
      ],
    );
  }

  Widget _pinCard(
    BuildContext context, {
    required String title,
    required String pin,
    required bool isVisible,
    required DistributorGateInAction toggleAction,
    required DistributorGateInAction copyAction,
  }) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _cardTitle),
          const SizedBox(height: 16),
          Text(
            isVisible ? pin : '●●●●●●',
            style: isVisible ? _pinText : _maskedPinText,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () => _dispatch(context, toggleAction),
              style: _outlinedButtonStyle(),
              child: Text(isVisible ? 'Hide PIN' : 'Show PIN'),
            ),
          ),
          // const SizedBox(height: 8),
          // SizedBox(
          //   width: double.infinity,
          //   height: 52,
          //   child: OutlinedButton(
          //     onPressed: () => _dispatch(context, copyAction),
          //     style: _outlinedButtonStyle(),
          //     child: const Text('Copy PIN'),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, DistributorGateInState state) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: state.isLoading
              ? null
              : () => _dispatch(
                  context,
                  DistributorGateInAction.shareApplicablePin,
                  value: 'gateIn',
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
              : const Text('Share applicable PIN'),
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
    DistributorGateInAction action, {
    String? value,
  }) {
    context.read<DistributorGateInBloc>().add(
      DistributorGateInActionEvent(action, value: value),
    );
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
  static final _pinText = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 28,
    height: 34 / 28,
  );
  static final _maskedPinText = AppTypography.title.copyWith(
    color: AppColors.navy,
    fontSize: 18,
    letterSpacing: 1,
  );
}
