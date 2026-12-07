import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_bloc.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_event.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_state.dart';

class QualityMismatchScreens extends StatelessWidget {
  const QualityMismatchScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QualityMismatchBloc, QualityMismatchState>(
      listener: (context, state) {
        if (state.message == 'DONE') {
          context.push('/gate-out', extra: GateOutPage.readiness);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        children: [
                          Text(
                            'Review the physical result',
                            style: AppTypography.section.copyWith(
                              color: AppColors.navy,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _shipmentCard(),
                          _resultCard(
                            title: 'Physical quantity submitted',
                            detail:
                                'Physical quantity: ${state.physicalQuantity} cases',
                          ),
                          _resultCard(
                            title: 'Quantity validation',
                            detail: state.isClearanceConfirmed
                                ? 'Clearance confirmed · '
                                      '${state.clearanceConfirmedAt ?? '13 Nov 11:25 IST'}'
                                : 'Quantity Mismatch',
                          ),
                          _resultCard(
                            title: 'Shipping / OTM decision',
                            detail: _decisionLabel(state.otmDecision),
                          ),
                          _noticeCard(state.otmDecision),
                        ],
                      ),
                    ),
                    _footer(context, state),
                  ],
                ),
                if (state.showMismatchAlert) _mismatchAlert(context),
                if (state.showMeasurementEntry)
                  _measurementDialog(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 72,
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
                Text('Quantity mismatch', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  'Security Guard • Greater Noida',
                  style: AppTypography.caption,
                ),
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

  Widget _shipmentCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SHP-100245', style: _cardTitle),
          const SizedBox(height: 10),
          Text('HR 55 AB 1234 • Rakesh Kumar', style: _smallText),
          Text('Greater Noida → Jaipur Hub', style: _smallText),
        ],
      ),
    );
  }

  Widget _resultCard({required String title, required String detail}) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _cardTitle),
          const SizedBox(height: 10),
          Text(detail, style: _smallText),
        ],
      ),
    );
  }

  Widget _noticeCard(OtmQuantityDecision decision) {
    final String message = decision == OtmQuantityDecision.unavailable
        ? 'OTM status is currently unavailable. Refresh to try again.'
        : 'If the quantity mismatch remains, contact the Shipping team. Approval or rejection is handled in OTM.';
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 22, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Decision remains in OTM', style: _bodyText),
                const SizedBox(height: 8),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mismatchAlert(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: Container(
            width: 300,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.navy,
                  size: 22,
                ),
                const SizedBox(height: 12),
                Text('Quantity Mismatch', style: _cardTitle),
                const SizedBox(height: 10),
                Text(
                  'SHP-100245 • HR 55 AB 1234',
                  style: AppTypography.body.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 10),
                Text(
                  'Dismiss and recheck the permitted physical measurements. '
                  'Expected numeric OTM quantity is not shown to the Guard.',
                  style: _smallText,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => context.read<QualityMismatchBloc>().add(
                      const QualityMismatchActionEvent(
                        QualityMismatchAction.dismissMismatchAlert,
                      ),
                    ),
                    style: _primaryButtonStyle(),
                    child: const Text('Dismiss and recheck'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _measurementDialog(BuildContext context, QualityMismatchState state) {
    var quantity = state.physicalQuantity;
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Container(
                width: 320,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Re-enter physical measurements', style: _cardTitle),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: '$quantity',
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Physical quantity (cases)',
                        filled: true,
                        fillColor: AppColors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.field),
                          borderSide: const BorderSide(color: AppColors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.field),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          quantity = int.tryParse(value) ?? 0;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                context.read<QualityMismatchBloc>().add(
                                  const QualityMismatchActionEvent(
                                    QualityMismatchAction.closeMeasurementEntry,
                                  ),
                                ),
                            style: _outlinedButtonStyle(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: quantity > 0
                                ? () => context.read<QualityMismatchBloc>().add(
                                    QualityMismatchActionEvent(
                                      QualityMismatchAction.submitMeasurement,
                                      measuredQuantity: quantity,
                                    ),
                                  )
                                : null,
                            style: _primaryButtonStyle(),
                            child: const Text('Submit'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, QualityMismatchState state) {
    final bloc = context.read<QualityMismatchBloc>();
    final isRefreshing = state.isLoading;
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => bloc.add(
                const QualityMismatchActionEvent(
                  QualityMismatchAction.openMeasurementEntry,
                ),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Re-enter physical measurements'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: state.isClearanceConfirmed
                ? ElevatedButton(
                    onPressed: () => bloc.add(
                      const QualityMismatchActionEvent(
                        QualityMismatchAction.openGateOutReadiness,
                      ),
                    ),
                    style: _primaryButtonStyle(),
                    child: const Text('Open Gate-Out readiness'),
                  )
                : OutlinedButton(
                    onPressed: isRefreshing
                        ? null
                        : () => bloc.add(
                            const QualityMismatchActionEvent(
                              QualityMismatchAction.refreshOtmStatus,
                            ),
                          ),
                    style: _outlinedButtonStyle(),
                    child: isRefreshing
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Refresh OTM status'),
                  ),
          ),
        ],
      ),
    );
  }

  String _decisionLabel(OtmQuantityDecision decision) {
    return switch (decision) {
      OtmQuantityDecision.reviewPending =>
        'Shipping review pending · Recheck measurements',
      OtmQuantityDecision.acknowledgedClearance =>
        'Acknowledged clearance — read-only',
      OtmQuantityDecision.rejected => 'Rejected — read-only',
      OtmQuantityDecision.unavailable => 'Status not available',
    };
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 14);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 13);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 11);

  ButtonStyle _primaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.mist,
      disabledForegroundColor: AppColors.slate,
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
}
