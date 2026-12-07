import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_bloc.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_event.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_state.dart';

class DriverTripSummaryScreen extends StatelessWidget {
  const DriverTripSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverTripSummaryBloc, DriverTripSummaryState>(
      listener: (context, state) {
        if (state.message == 'POD_STATUS') {
          context.push('/PendingPOD', extra: DemoRole.driver);
        } else if (state.message == 'HOME') {
          context.go('/home');
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildContent(state)),
                _buildFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DriverTripSummaryState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          SizedBox(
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trip summary', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text(
                        'Driver / authorised viewer',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () =>
                      _dispatch(context, DriverTripSummaryAction.toggleSearch),
                  icon: const Icon(
                    Icons.search,
                    color: AppColors.navy,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          if (state.showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: TextField(
                onChanged: (value) => _dispatch(
                  context,
                  DriverTripSummaryAction.search,
                  value: value,
                ),
                decoration: InputDecoration(
                  hintText: 'Search trip summary',
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(DriverTripSummaryState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      children: [
        Text('Trip completion summary', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          children: [
            Text('SHP-100245 · Jaipur Hub', style: _cardTitle),
            const SizedBox(height: 16),
            Text(
              'HR 55 AB 1234 · Rakesh Kumar\n'
              'TND-20031 · Greater Noida → Jaipur Hub',
              style: _mutedText,
            ),
          ],
        ),
        _card(
          children: [
            Text('Trip / completion event', style: _cardTitle),
            const SizedBox(height: 16),
            Text(
              'Destination Gate-Out acknowledged\n13 Nov 2026,17:00 IST',
              style: _mutedText,
            ),
          ],
        ),
        _card(
          children: [
            Text('Tracking', style: _cardTitle),
            const SizedBox(height: 16),
            Text(
              'Stopped at the applicable acknowledged boundary',
              style: _mutedText,
            ),
          ],
        ),
        _card(
          children: [
            Text('POD review / deadline', style: _cardTitle),
            const SizedBox(height: 16),
            Text(
              'Distributor review pending · Due 16 Nov, 17:00 IST',
              style: _mutedText,
            ),
          ],
        ),
        _card(
          children: [
            Text('POD OTM transfer', style: _cardTitle),
            const SizedBox(height: 16),
            Text('POD awaiting review · Trip completed', style: _mutedText),
          ],
        ),
        _card(
          children: [
            Text('Pending synchronization', style: _cardTitle),
            const SizedBox(height: 16),
            Text(
              'No pending Gate-Out event · Destination Gate-Out acknowledged',
              style: _mutedText,
            ),
          ],
        ),
        _acknowledgementCard(),
        if (state.query.isNotEmpty && !state.hasMatches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'No trip summary matches your search.',
              style: _mutedText,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () =>
                  _dispatch(context, DriverTripSummaryAction.viewPodStatus),
              style: _outlinedButtonStyle(),
              child: const Text('View POD status'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () =>
                  _dispatch(context, DriverTripSummaryAction.backHome),
              style: _homeButtonStyle(),
              child: const Text('Back to authorised Home'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _acknowledgementCard() {
    return Container(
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trip completion acknowledged', style: _bodyText),
                const SizedBox(height: 12),
                Text(
                  'POD review and transfer continue separately. '
                  'Any unacknowledged evidence remains retained under '
                  'the existing policy.',
                  style: _mutedText,
                ),
              ],
            ),
          ),
        ],
      ),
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

  ButtonStyle _homeButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.navy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

  void _dispatch(
    BuildContext context,
    DriverTripSummaryAction action, {
    String? value,
  }) {
    context.read<DriverTripSummaryBloc>().add(
      DriverTripSummaryActionEvent(action, value: value),
    );
  }

  static final _sectionTitle = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 20,
  );
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _bodyText = AppTypography.body.copyWith(fontSize: 14);
  static final _mutedText = AppTypography.caption.copyWith(
    fontSize: 14,
    height: 20 / 14,
  );
}
