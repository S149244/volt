import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_bloc.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_event.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_state.dart';

class TenderIntentScreens extends StatelessWidget {
  const TenderIntentScreens({super.key});

  static const List<_TenderSummary> _tenders = [
    _TenderSummary(
      id: 'TND-20031',
      status: 'Open',
      detail:
          'IND-30042 · Greater Noida → Jaipur Hub\n'
          '120 cases · Respond by 13 Nov, 18:00 IST',
      action: 'View tender',
    ),
    _TenderSummary(
      id: 'TND-20042',
      status: 'Awaiting response',
      detail:
          'Kosi → Agra Hub · 96 cases\n'
          'Respond by 13 Nov, 19:00 IST',
      action: 'View tender',
    ),
    _TenderSummary(
      id: 'TND-20043',
      status: 'Accepted',
      detail: 'Greater Noida → Bhiwadi\nAssignment confirmation pending',
      action: 'View tender status',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isTransporter =
        DemoUserSession.instance.activeRole == DemoRole.transporter;

    return BlocConsumer<TenderIntentBloc, TenderIntentState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final showEmptyState =
            isTransporter && state.responseReceived && state.decision == null;

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, isTransporter),
                Expanded(
                  child: showEmptyState
                      ? _buildEmptyState(state)
                      : _buildTenderList(context, state),
                ),
                _buildRefreshButton(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isTransporter) {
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
                Text('Tenders / Indents', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  isTransporter
                      ? 'Transporter · authorised carrier'
                      : 'Transportation · authorised viewer',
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

  Widget _buildTenderList(BuildContext context, TenderIntentState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Tenders / Indents',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _tenders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final tender = _tenders[index];
              return _tenderCard(
                context,
                tender,
                status: state.decision != null && index == 0
                    ? state.decision!
                    : tender.status,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tenderCard(
    BuildContext context,
    _TenderSummary tender, {
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${tender.id} · $status', style: _cardTitle),
          const SizedBox(height: 8),
          Text(tender.detail, style: _bodyText),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: () => context.push('/TransporterTender'),
              style: _outlinedStyle(),
              child: Text(tender.action),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(TenderIntentState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Text(
            'Regular tenders',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Text(
            'Open tenders and indents assigned to your carrier.',
            style: _bodyText,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(
            padding: const EdgeInsets.all(18),
            color: AppColors.white,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.navy, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isLoading
                            ? 'Checking assigned tenders'
                            : 'No open tenders',
                        style: _cardTitle,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.isLoading
                            ? 'Refreshing the carrier worklist.'
                            : 'No open tenders. Refresh to check for new work.',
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

  Widget _buildRefreshButton(BuildContext context, TenderIntentState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: state.isLoading
              ? null
              : () => context.read<TenderIntentBloc>().add(
                  TenderIntentActionEvent(TenderIntentAction.refreshStatus),
                ),
          style: _outlinedStyle(),
          child: state.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Refresh'),
        ),
      ),
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);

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

class _TenderSummary {
  const _TenderSummary({
    required this.id,
    required this.status,
    required this.detail,
    required this.action,
  });

  final String id;
  final String status;
  final String detail;
  final String action;
}
