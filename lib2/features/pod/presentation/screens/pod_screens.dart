import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/pod/presentation/bloc/pod_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/pod_state.dart';

class PODScreens extends StatelessWidget {
  const PODScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PODBloc, PODState>(
      listener: (context, state) {
        if (state.message == 'DONE') {
          context.pop();
        }
      },
      builder: (context, state) {
        final role = DemoUserSession.instance.activeRole;
        final subtitle = role == DemoRole.vblFinance
            ? 'VBL Finance'
            : 'Transporter';

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, subtitle),
                Expanded(
                  child: state.hasPod
                      ? _buildPodEvidence(context, state)
                      : _buildNoPod(),
                ),
                _buildBottomActions(context, state),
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
                Text('POD visibility', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /*PopupMenuButton<bool>(
            tooltip: 'Choose shipment',
            onSelected: (hasPod) => context.read<PODBloc>().add(
              PODActionEvent(PODAction.selectRecord, hasPod: hasPod),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: true,
                child: Text('SHP-100245 · POD available'),
              ),
              PopupMenuItem(
                value: false,
                child: Text('SHP-100251 · No POD available'),
              ),
            ],
          ),*/
        ],
      ),
    );
  }

  Widget _buildPodEvidence(BuildContext context, PODState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'POD evidence and status',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SHP-100245 · Jaipur Hub', style: _cardTitle),
                    const SizedBox(height: 12),
                    Text(
                      'HR 55 AB 1234 · Rakesh Kumar\n'
                      'TND-20031 · Greater Noida → Jaipur Hub',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              _card(
                outlined: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PEP750 · Pepsi PET 750 ml', style: _bodyText),
                    const SizedBox(height: 14),
                    const Row(
                      children: [
                        Expanded(
                          child: _Quantity(label: 'Shipped', value: '96'),
                        ),
                        Expanded(
                          child: _Quantity(label: 'Received', value: '96'),
                        ),
                        Expanded(
                          child: _Quantity(label: 'Affected', value: '0'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('No discrepancy', style: _smallText),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'POD submitter / version / discrepancy',
                      style: _cardTitle,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Final/current source-selected POD version, received '
                      'quantities, discrepancy and remarks',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Review / OTM transfer', style: _cardTitle),
                    const SizedBox(height: 12),
                    Text(
                      'Required SO review decision and independent OTM '
                      'transfer acknowledgement',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Authorised receiver / signed POD evidence',
                      style: _cardTitle,
                    ),
                    const SizedBox(height: 12),
                    Text('INV-2026-1184.pdf · PDF · 248 KB', style: _bodyText),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () {},
                      style: _outlinedButtonStyle(),
                      child: const Text('View document'),
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Billing eligibility', style: _cardTitle),
                    const SizedBox(height: 12),
                    Text(
                      'Awaiting required POD approval. Invoice upload is '
                      'blocked.',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              if (state.showRelatedStatus)
                _card(
                  outlined: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Related status', style: _cardTitle),
                      const SizedBox(height: 10),
                      Text(
                        'POD review and OTM transfer acknowledgement are '
                        'tracked separately.',
                        style: _bodyText,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoPod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'POD evidence and status',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _card(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_outlined,
                  color: AppColors.navy,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No POD available', style: _bodyText),
                      const SizedBox(height: 12),
                      Text(
                        'No final evidence or approval is invented.',
                        style: _bodyText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            outlined: true,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context, PODState state) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.hasPod)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => context.read<PODBloc>().add(
                  PODActionEvent(PODAction.viewRelatedStatus),
                ),
                style: _outlinedButtonStyle(),
                child: Text(
                  state.showRelatedStatus
                      ? 'Hide related status'
                      : 'View related status',
                ),
              ),
            ),
          if (state.hasPod) const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton(
              onPressed: () => context.read<PODBloc>().add(
                PODActionEvent(PODAction.backToWork),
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
              child: const Text('Back to authorised work'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey, width: 1) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);

  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 15);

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

class _Quantity extends StatelessWidget {
  const _Quantity({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption.copyWith(fontSize: 14)),
        const SizedBox(height: 10),
        Text(value, style: AppTypography.label),
      ],
    );
  }
}
