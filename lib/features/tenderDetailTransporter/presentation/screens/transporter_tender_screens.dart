import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_bloc.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_event.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_state.dart';

class TransporterTenderScreens extends StatelessWidget {
  const TransporterTenderScreens({super.key});

  @override
  Widget build(BuildContext context) {
    final canRespond =
        DemoUserSession.instance.activeRole == DemoRole.transporter;

    return BlocConsumer<TransporterTenderBloc, TransporterTenderState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, canRespond),
                Expanded(child: _buildTenderDetails(state)),
                _buildActions(context, state, canRespond),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool canRespond) {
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
                Text('Tender details', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  canRespond
                      ? 'Transporter · authorised carrier'
                      : 'Transportation Planner · Read-only',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Search',
            onPressed: () {},
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildTenderDetails(TransporterTenderState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Review the tender',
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
                    Text('Shipment ID', style: _cardTitle),
                    const SizedBox(height: 12),
                    Text('SHP-100245', style: _bodyText),
                    const SizedBox(height: 14),
                    _detailField('Pickup / drop', 'Greater Noida / Jaipur Hub'),
                    _detailField('Vehicle Details', 'IND-30042'),
                    _detailField(
                      'Response deadline',
                      '1-December-2026 , 04:30 PM', //OTM/server date-time + time zone
                    ),
                  ],
                ),
              ),
              if (state.isLoading)
                _statusCard(
                  icon: Icons.info_outline,
                  title: 'Submitting response',
                  message: 'Your tender response is being submitted.',
                ),
              if (state.responseReceived)
                _statusCard(
                  icon: Icons.info_outline,
                  title: '${state.decision ?? 'Tender response'} received',
                  message: 'Refresh to check for the latest response status.',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailField(String label, String value, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _smallText),
          const SizedBox(height: 4),
          Text(value, style: _bodyText),
        ],
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    TransporterTenderState state,
    bool canRespond,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!canRespond) ...[
            _readOnlyAction(Icons.lock_outline, 'Accept tender'),
            const SizedBox(height: 8),
            _readOnlyAction(Icons.lock_outline, 'Reject tender'),
          ] else if (state.responseReceived) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => context.read<TransporterTenderBloc>().add(
                  TransporterTenderActionEvent(
                    TransporterTenderAction.refreshStatus,
                  ),
                ),
                style: _outlinedStyle(),
                child: const Text('Refresh status'),
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () => _confirmDecision(context, accept: true),
                style: _primaryStyle(),
                child: state.isLoading
                    ? const CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2,
                      )
                    : const Text('Accept tender'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () => _confirmDecision(context, accept: false),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Reject tender'),
                style: _outlinedStyle(),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: () => context.read<TransporterTenderBloc>().add(
                TransporterTenderActionEvent(
                  TransporterTenderAction.backToTenders,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.navy,
                backgroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                textStyle: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Back to tenders'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readOnlyAction(IconData icon, String label) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: null,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.slate,
          disabledForegroundColor: AppColors.slate,
          side: const BorderSide(color: AppColors.grey),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDecision(
    BuildContext context, {
    required bool accept,
  }) async {
    final tenderBloc = context.read<TransporterTenderBloc>();
    var rejectionReason = '';
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.navy.withValues(alpha: 0.24),
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  accept ? Icons.lock_outline : Icons.warning_amber_outlined,
                  color: AppColors.navy,
                ),
                const SizedBox(height: 12),
                Text(
                  accept ? 'Accept this tender?' : 'Reject this tender?',
                  style: AppTypography.title,
                ),
                const SizedBox(height: 12),
                Text('Shipment ID: SHP-100245', style: _bodyText),
                const SizedBox(height: 10),
                if (accept)
                  Text(
                    'Submit acceptance? The tender updates after confirmation.',
                    style: _smallText,
                  )
                else ...[
                  Text(
                    'Please provide a reason for rejection.',
                    style: _smallText,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    autofocus: true,
                    minLines: 2,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (value) => setDialogState(() {
                      rejectionReason = value;
                    }),
                    decoration: InputDecoration(
                      hintText: 'Enter rejection reason',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.field),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: accept
                      ? ElevatedButton(
                          onPressed: () {
                            tenderBloc.add(
                              TransporterTenderActionEvent(
                                TransporterTenderAction.acceptTender,
                              ),
                            );
                            Navigator.of(dialogContext).pop();
                          },
                          style: _primaryStyle(),
                          child: const Text('Accept tender'),
                        )
                      : OutlinedButton.icon(
                          onPressed: rejectionReason.trim().isEmpty
                              ? null
                              : () {
                                  tenderBloc.add(
                                    TransporterTenderActionEvent(
                                      TransporterTenderAction.rejectTender,
                                      reason: rejectionReason.trim(),
                                    ),
                                  );
                                  Navigator.of(dialogContext).pop();
                                },
                          icon: const Icon(Icons.cancel_outlined, size: 17),
                          label: const Text('Reject tender'),
                          style: _outlinedStyle(),
                        ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: _outlinedStyle(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.navy, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 6),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 15);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 13);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);

  ButtonStyle _primaryStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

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
