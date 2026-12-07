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

  static const List<_PendingPod> _pendingPods = [
    _PendingPod(
      id: 'SHP-100245',
      shipment: 'SHP-100245 · SO',
      details:
          'Jaipur Hub · 120 shipped / 116 received\n'
          'Shortage 4 cases · Draft saved\n'
          'Due 16 Nov, 17:00 IST',
      action: 'Continue POD',
    ),
    _PendingPod(
      id: 'SHP-100246',
      shipment: 'SHP-100246 · SO',
      details:
          'Agra Hub · 96 cases · POD not started\n'
          'Due 16 Nov, 18:00 IST',
      action: 'Submit POD',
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
                      ? _buildPendingList(
                          context,
                          state,
                          showTransporterPod: !isDistributor,
                        )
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

  Widget _buildPendingList(
    BuildContext context,
    PendingPodState state, {
    required bool showTransporterPod,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: Text(
            'Submit POD',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'POD may be submitted before or after Destination Gate-Out. '
                  'The three-calendar-day submission deadline is calculated '
                  'from the original Destination Gate-Out event timestamp.',
                  style: _smallText,
                ),
              ),
              for (final pod in _pendingPods) ...[
                _podCard(
                  context,
                  pod,
                  onTap: () => context.push(
                    '/CapturePOD?shipmentId=${Uri.encodeQueryComponent(pod.id)}',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (showTransporterPod) _additionalPodAction(context),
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

  Widget _podCard(
    BuildContext context,
    _PendingPod pod, {
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(pod.shipment, style: _cardTitle),
              const SizedBox(height: 8),
              Text(pod.details, style: _bodyText),
              const SizedBox(height: 12),
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: onTap,
                  style: _outlinedButtonStyle(),
                  child: Text(pod.action),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _additionalPodAction(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: () => context.push('/POD'),
        style: _outlinedButtonStyle(),
        child: const Text('144 cases · Submit Transporter POD'),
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
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: Text(
            'Submit POD',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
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
}

class _PendingPod {
  const _PendingPod({
    required this.id,
    required this.shipment,
    required this.details,
    required this.action,
  });

  final String id;
  final String shipment;
  final String details;
  final String action;
}
