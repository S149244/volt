import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_bloc.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_event.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_state.dart';
import 'package:volt/features/unloading/repository/unloading_repo.dart';

class UnloadingScreens extends StatelessWidget {
  const UnloadingScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UnloadingBloc, UnloadingState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final shipment = state.selectedShipmentId == null
            ? null
            : context.read<UnloadingBloc>().repository.shipmentById(
                state.selectedShipmentId!,
              );
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(
                  child: state.page == UnloadingPage.activity
                      ? _buildActivity(context)
                      : shipment == null
                      ? _missingShipment()
                      : _buildReview(context, state, shipment),
                ),
                _footer(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, UnloadingState state) {
    final title = state.page == UnloadingPage.activity
        ? 'Unloading Activity'
        : 'Review unloading';
    return Container(
      height: 88,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (state.page == UnloadingPage.activity) {
                context.pop();
              } else {
                context.read<UnloadingBloc>().add(
                  const UnloadingActionEvent(UnloadingAction.backToActivity),
                );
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
                Text(title, style: AppTypography.title),
                const SizedBox(height: 4),
                Text('Checker', style: AppTypography.caption),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push('/global-search'),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildActivity(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Unloading Activity', style: _sectionTitle),
        const SizedBox(height: 12),
        for (final shipment in UnloadingRepo.shipments)
          _shipmentListCard(context, shipment),
      ],
    );
  }

  Widget _shipmentListCard(BuildContext context, UnloadingShipment shipment) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shipment ${shipment.id} · ${shipment.warehouse}',
            style: _cardTitle,
          ),
          const SizedBox(height: 8),
          Text(
            '${shipment.truckNumber} · ${shipment.driverName}',
            style: _bodyText,
          ),
          Text('Completed ${shipment.completedAt}', style: _bodyText),
          Text(shipment.listSummary, style: _bodyText),
          const SizedBox(height: 8),
          _outlinedButton(
            label: 'Review unloading',
            onPressed: () => context.read<UnloadingBloc>().add(
              UnloadingActionEvent(
                UnloadingAction.openReview,
                shipmentId: shipment.id,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview(
    BuildContext context,
    UnloadingState state,
    UnloadingShipment shipment,
  ) {
    final canDecide =
        state.decisionStatus == UnloadingDecisionStatus.awaitingChecker &&
        !state.isLoading;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Review unloading', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentDetailsCard(shipment),
        _unloadingSummaryCard(shipment),
        _decisionCard(context, state),
        const SizedBox(height: 8),
        Text('Review remarks', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(shipment.id),
          initialValue: state.remarks,
          enabled: canDecide,
          minLines: 4,
          maxLines: 4,
          onChanged: (remarks) => context.read<UnloadingBloc>().add(
            UnloadingActionEvent(
              UnloadingAction.updateRemarks,
              remarks: remarks,
            ),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _shipmentDetailsCard(UnloadingShipment shipment) {
    final route = shipment.origin == null
        ? shipment.warehouse
        : '${shipment.origin} → ${shipment.warehouse}';
    final timing = shipment.startedAt == null
        ? 'Completed ${shipment.completedAt}'
        : 'Started ${shipment.startedAt} · Completed ${shipment.completedAt}';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shipment ${shipment.id} · Completed', style: _cardTitle),
          const SizedBox(height: 8),
          Text(route, style: _bodyText),
          Text(
            '${shipment.truckNumber} · ${shipment.driverName}',
            style: _bodyText,
          ),
          Text(timing, style: _bodyText),
        ],
      ),
    );
  }

  Widget _unloadingSummaryCard(UnloadingShipment shipment) {
    final title = shipment.materialCode == null
        ? 'Unloading summary'
        : '${shipment.materialCode} · ${shipment.materialName}';
    final received = shipment.shippedCases == null
        ? '${shipment.receivedCases} received'
        : '${shipment.shippedCases} shipped · ${shipment.receivedCases} received';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _cardTitle),
          const SizedBox(height: 8),
          Text(received, style: _bodyText),
          if (shipment.discrepancy != null)
            Text(shipment.discrepancy!, style: _bodyText),
          if (shipment.evidence != null)
            Text(shipment.evidence!, style: _bodyText),
        ],
      ),
    );
  }

  Widget _decisionCard(BuildContext context, UnloadingState state) {
    final label = switch (state.decisionStatus) {
      UnloadingDecisionStatus.awaitingChecker => 'Awaiting Checker decision',
      UnloadingDecisionStatus.accepted => 'Unloading accepted',
      UnloadingDecisionStatus.rejected => 'Unloading rejected',
    };
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review decision', style: _cardTitle),
          const SizedBox(height: 8),
          Text(label, style: _bodyText),
          const SizedBox(height: 8),
          _outlinedButton(
            label: 'Refresh decision',
            onPressed:
                state.isLoading ||
                    state.decisionStatus !=
                        UnloadingDecisionStatus.awaitingChecker
                ? null
                : () => context.read<UnloadingBloc>().add(
                    const UnloadingActionEvent(UnloadingAction.refreshDecision),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _missingShipment() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          child: Text(
            'Shipment details are unavailable. Return to the activity list and try again.',
            style: _bodyText,
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, UnloadingState state) {
    if (state.page == UnloadingPage.activity) {
      return _bottomBar(
        child: _outlinedButton(label: 'Back', onPressed: () => context.pop()),
      );
    }

    final canDecide =
        state.decisionStatus == UnloadingDecisionStatus.awaitingChecker &&
        !state.isLoading;
    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: canDecide
                  ? () => context.read<UnloadingBloc>().add(
                      const UnloadingActionEvent(
                        UnloadingAction.acceptUnloading,
                      ),
                    )
                  : null,
              style: _primaryButtonStyle(),
              child: state.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Accept Unloading'),
            ),
          ),
          const SizedBox(height: 8),
          _outlinedButton(
            label: 'Reject Unloading',
            onPressed: canDecide
                ? () => context.read<UnloadingBloc>().add(
                    const UnloadingActionEvent(UnloadingAction.rejectUnloading),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _outlinedButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: _outlinedButtonStyle(),
        child: Text(label),
      ),
    );
  }

  Widget _bottomBar({required Widget child}) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: child,
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 22);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 15);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 13);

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

  ButtonStyle _primaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
