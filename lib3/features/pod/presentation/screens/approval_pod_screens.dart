import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_state.dart';

class ApprovalPodScreens extends StatelessWidget {
  const ApprovalPodScreens({super.key, this.role, this.shipmentId});

  final DemoRole? role;
  final String? shipmentId;

  static const List<_ApprovalPod> _approvalPods = [
    _ApprovalPod(
      id: 'SHP-100245',
      details:
          'Neeraj Sharma · Distributor\n'
          '13 Nov,16:25 IST · Electronic POD v2\n'
          'Jaipur Hub · Shortage 4 cases',
      hub: 'Jaipur Hub',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      origin: 'Greater Noida',
      receiver: 'Neeraj Sharma',
      receiverPhone: '+91 •••••• 4821',
      submission: 'Distributor-submitted SO POD',
      version: '2',
      shipped: '120',
      received: '116',
      affected: '4',
      discrepancy: 'Shortage · 4 cases missing at delivery',
    ),
    _ApprovalPod(
      id: 'SHP-100252',
      details:
          'Priya Saini · Distributor\n'
          '13 Nov,15:50 IST · Signed physical POD\n'
          'Agra Hub · No discrepancy',
      hub: 'Agra Hub',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      origin: 'Greater Noida',
      receiver: 'Priya Saini',
      receiverPhone: '+91 •••••• 4821',
      submission: 'Distributor-submitted SO POD',
      version: '1',
      shipped: '96',
      received: '96',
      affected: '0',
      discrepancy: 'No discrepancy',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activeRole =
        role ?? DemoUserSession.instance.activeRole ?? DemoRole.transporter;
    final subtitle = activeRole == DemoRole.distributor
        ? 'Distributor'
        : 'Transporter';

    return BlocConsumer<ApprovalPodBloc, ApprovalPodState>(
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
                      ? _buildApprovalList(context)
                      : _buildEmptyState(),
                ),
                _buildFooter(context),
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
                Text('POD Approval', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /*PopupMenuButton<bool>(
            tooltip: 'Filter POD reviews',
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
            onSelected: (hasPod) => context.read<ApprovalPodBloc>().add(
              ApprovalPodActionEvent(
                ApprovalPodAction.selectRecord,
                hasPod: hasPod,
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: true, child: Text('Pending reviews')),
              PopupMenuItem(value: false, child: Text('No pending reviews')),
            ],
          ),*/
        ],
      ),
    );
  }

  Widget _buildApprovalList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Text(
            'POD Approval',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 28,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              for (final pod in _approvalPods) ...[
                _approvalCard(context, pod),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _approvalCard(BuildContext context, _ApprovalPod pod) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${pod.id} · Pending review', style: _cardTitle),
          const SizedBox(height: 8),
          Text(pod.details, style: _bodyText),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: () => context.push(
                Uri(
                  path: '/SoPOD',
                  queryParameters: {
                    'shipmentId': pod.id,
                    'hub': pod.hub,
                    'vehicle': pod.vehicle,
                    'driver': pod.driver,
                    'origin': pod.origin,
                    'receiver': pod.receiver,
                    'receiverPhone': pod.receiverPhone,
                    'submission': pod.submission,
                    'version': pod.version,
                    'shipped': pod.shipped,
                    'received': pod.received,
                    'affected': pod.affected,
                    'discrepancy': pod.discrepancy,
                  },
                ).toString(),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Review POD'),
            ),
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Text(
            'POD Approval',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 28,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Text('No POD reviews pending.', style: _bodyText),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: () => context.read<ApprovalPodBloc>().add(
            ApprovalPodActionEvent(ApprovalPodAction.backToWork),
          ),
          style: _outlinedButtonStyle(),
          child: const Text('Back'),
        ),
      ),
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);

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

class _ApprovalPod {
  const _ApprovalPod({
    required this.id,
    required this.details,
    required this.hub,
    required this.vehicle,
    required this.driver,
    required this.origin,
    required this.receiver,
    required this.receiverPhone,
    required this.submission,
    required this.version,
    required this.shipped,
    required this.received,
    required this.affected,
    required this.discrepancy,
  });

  final String id;
  final String details;
  final String hub;
  final String vehicle;
  final String driver;
  final String origin;
  final String receiver;
  final String receiverPhone;
  final String submission;
  final String version;
  final String shipped;
  final String received;
  final String affected;
  final String discrepancy;
}
