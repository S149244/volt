import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_bloc.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_event.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_state.dart';

class GateReportScreens extends StatelessWidget {
  const GateReportScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GateReportBloc, GateReportState>(
      listener: (context, state) {
        if (state.message == 'DONE') {
          context.pop();
        } else if (state.message == 'OPEN_SOURCE_GATE_IN') {
          context.push('/gate-in');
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
                    _buildHeader(context, state),
                    Expanded(
                      child: switch (state.page) {
                        GateReportPage.overview => _buildOverview(
                          context,
                          state,
                        ),
                        GateReportPage.findShipment => _buildFindShipment(
                          context,
                          state,
                        ),
                        GateReportPage.preEntryChecklist =>
                          _buildPreEntryChecklist(context, state),
                        GateReportPage.reportedAtGate => _buildReportedAtGate(
                          state,
                        ),
                      },
                    ),
                    _footer(context, state),
                  ],
                ),
                if (state.isConfirmationVisible)
                  _confirmationDialog(context, state, isReject: false),
                if (state.isRejectionConfirmationVisible)
                  _confirmationDialog(context, state, isReject: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GateReportState state) {
    final title = switch (state.page) {
      GateReportPage.overview => 'Gate Reporting',
      GateReportPage.findShipment => 'Find shipment',
      GateReportPage.preEntryChecklist => 'Pre-entry checklist',
      GateReportPage.reportedAtGate => 'Reported At Gate',
    };
    return Container(
      height: 88,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              switch (state.page) {
                case GateReportPage.overview:
                  context.pop();
                case GateReportPage.findShipment:
                  context.read<GateReportBloc>().add(
                    const GateReportActionEvent(
                      GateReportAction.backToOverview,
                    ),
                  );
                case GateReportPage.preEntryChecklist:
                  context.read<GateReportBloc>().add(
                    const GateReportActionEvent(
                      GateReportAction.backToFindShipment,
                    ),
                  );
                case GateReportPage.reportedAtGate:
                  context.read<GateReportBloc>().add(
                    const GateReportActionEvent(
                      GateReportAction.returnToChecklist,
                    ),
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
                Text(
                  'Security Guard · Greater Noida',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () {
              if (state.page == GateReportPage.findShipment) {
                context.read<GateReportBloc>().add(
                  GateReportActionEvent(
                    GateReportAction.searchShipments,
                    value: state.searchQuery,
                  ),
                );
              } else {
                context.push('/global-search');
              }
            },
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(BuildContext context, GateReportState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      children: [
        Text(
          'Greater Noida Plant · Gate 2',
          style: AppTypography.caption.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 18),
        Text(
          'Gate Reporting — pending actions',
          style: AppTypography.section.copyWith(
            color: AppColors.navy,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 18),
        Text('Local shipment search', style: _bodyText),
        const SizedBox(height: 8),
        _searchField(context, state),
        const SizedBox(height: 16),
        _shipmentCard('SHP-100245'),
        _taskCard(
          title: 'Other authorised OTM match',
          detail: 'SHP-100246 · Agra Hub · HR 38 CD 7890',
          onTap: () => context.read<GateReportBloc>().add(
            const GateReportActionEvent(GateReportAction.openAuthorisedMatch),
          ),
        ),
        _taskCard(
          title: 'Gate Reporting',
          detail: '8 waiting · Documents, then physical checks',
          onTap: () => context.read<GateReportBloc>().add(
            const GateReportActionEvent(GateReportAction.openGateReporting),
          ),
        ),
      ],
    );
  }

  Widget _buildFindShipment(BuildContext context, GateReportState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Find the right shipment', style: _sectionTitle),
        const SizedBox(height: 12),
        Text('Shipment ID or vehicle number', style: AppTypography.caption),
        const SizedBox(height: 6),
        _searchField(context, state),
        const SizedBox(height: 12),
        switch (state.searchStatus) {
          GateReportSearchStatus.idle => const SizedBox.shrink(),
          GateReportSearchStatus.searching => _searchingCard(),
          GateReportSearchStatus.noMatches => _noticeCard(
            title: 'No matching shipments',
            message: 'No shipments match this activity. Try another Shipment ID or Truck Number.',
            icon: Icons.info_outline,
          ),
          GateReportSearchStatus.multipleMatches => _multipleMatches(context),
          GateReportSearchStatus.shipmentUnavailable => _noticeCard(
            title: 'Shipment data unavailable',
            message:
                'Use the authoritative result; do not invent shipment context.',
            icon: Icons.warning_amber_outlined,
          ),
          GateReportSearchStatus.notEligibleNoOutOfPlantRecord => _noticeCard(
            title: 'Not eligible for this activity',
            message: 'No out-of-plant record details are displayed. Check the authoritative shipment record.',
            icon: Icons.lock_outline,
          ),
          GateReportSearchStatus.notEligibleMilestonePending => _noticeCard(
            title: 'Not eligible for this activity',
            message:
                'A required preceding milestone has not been accepted by OTM.',
            icon: Icons.lock_outline,
          ),
          GateReportSearchStatus.found => _foundShipment(context, state),
        },
      ],
    );
  }

  Widget _buildPreEntryChecklist(BuildContext context, GateReportState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Pre-entry checklist', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(state.selectedShipment),
        _checklistCard(
          title: 'RC, Insurance, PUC and Driver Licence',
          passed: !state.checklistRequiresRecheck,
        ),
        _checklistCard(
          title: 'Vehicle physical checks',
          passed: !state.checklistRequiresRecheck,
        ),
        _checklistCard(
          title: 'Driver physical checks',
          passed: !state.checklistRequiresRecheck,
        ),
        if (state.checklistRequiresRecheck)
          _noticeCard(
            title: 'Required result must be rechecked',
            message: 'Recheck the required documents and physical checks before continuing.',
            icon: Icons.access_time,
          ),
      ],
    );
  }

  Widget _buildReportedAtGate(GateReportState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Review before reporting', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(state.selectedShipment),
        _checklistCard(
          title: 'RC, Insurance, PUC and Driver Licence',
          passed: !state.checklistRequiresRecheck,
        ),
        _checklistCard(
          title: 'Vehicle physical checks',
          passed: !state.checklistRequiresRecheck,
        ),
        _checklistCard(
          title: 'Driver physical checks',
          passed: !state.checklistRequiresRecheck,
        ),
        if (state.progress == GateReportProgress.middlewarePending)
          _noticeCard(
            title: 'Received by middleware',
            message: 'The Reported At Gate request was received. Refresh for the authoritative acknowledgement.',
            icon: Icons.info_outline,
          ),
        if (state.progress == GateReportProgress.acknowledged)
          _noticeCard(
            title: 'Reported At Gate acknowledged',
            message: 'OTM acknowledged Reported At Gate. Source Gate-In remains a separate milestone.',
            icon: Icons.check_circle_outline,
          ),
        if (state.progress == GateReportProgress.rejected)
          _noticeCard(
            title: 'Vehicle rejected',
            message: 'The vehicle was rejected at the gate.',
            icon: Icons.cancel_outlined,
          ),
      ],
    );
  }

  Widget _foundShipment(BuildContext context, GateReportState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _shipmentCard(state.selectedShipment),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current milestone / eligibility', style: _cardTitle),
              const SizedBox(height: 10),
              Text('Pre-entry checks pending', style: _smallText),
              const SizedBox(height: 4),
              Text(
                'Entry checks required before Reported at Gate.',
                style: _smallText,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () => context.read<GateReportBloc>().add(
              const GateReportActionEvent(
                GateReportAction.openPreEntryChecklist,
              ),
            ),
            style: _primaryButtonStyle(),
            child: const Text('Open pre-entry checklist'),
          ),
        ),
      ],
    );
  }

  Widget _multipleMatches(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _noticeCard(
          title: 'More than one authorised match',
          message: 'Select the correct shipment before opening an activity.',
          icon: Icons.warning_amber_outlined,
        ),
        _matchCard(
          context,
          id: 'SHP-100245',
          detail: 'Greater Noida · HR 55 AB 1234 · Awaiting entry checks',
        ),
        _matchCard(
          context,
          id: 'Other authorised OTM match',
          detail: 'SHP-100246 · Agra Hub · HR 38 CD 7890',
          selectedId: 'SHP-100246',
        ),
      ],
    );
  }

  Widget _searchingCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text('Searching...'),
            ],
          ),
          const SizedBox(height: 14),
          const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context, GateReportState state) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            key: ValueKey('${state.page}-${state.searchClearToken}'),
            initialValue: state.searchQuery,
            onChanged: (value) => context.read<GateReportBloc>().add(
              GateReportActionEvent(
                GateReportAction.updateSearchQuery,
                value: value,
              ),
            ),
            onFieldSubmitted: (value) => context.read<GateReportBloc>().add(
              GateReportActionEvent(
                GateReportAction.searchShipments,
                value: value,
              ),
            ),
            textInputAction: TextInputAction.search,
            style: AppTypography.body,
            decoration: InputDecoration(
              hintText: 'Search by Shipment ID or Truck Number',
              hintStyle: AppTypography.body.copyWith(color: AppColors.slate),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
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
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          height: 48,
          child: OutlinedButton(
            onPressed: () => context.read<GateReportBloc>().add(
              const GateReportActionEvent(GateReportAction.clearSearch),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.navy,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.field),
              ),
            ),
            child: const Text('X'),
          ),
        ),
      ],
    );
  }

  Widget _shipmentCard(String shipmentId) {
    final isOtherShipment = shipmentId == 'SHP-100246';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shipmentId, style: _cardTitle),
          const SizedBox(height: 8),
          Text(
            isOtherShipment
                ? 'HR 38 CD 7890 · Authorised OTM match'
                : 'HR 55 AB 1234 · Rakesh Kumar',
            style: _smallText,
          ),
          Text(
            isOtherShipment ? 'Agra Hub' : 'Greater Noida → Jaipur Hub',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _matchCard(
    BuildContext context, {
    required String id,
    required String detail,
    String? selectedId,
  }) {
    final shipmentId = selectedId ?? id;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: () => context.read<GateReportBloc>().add(
          GateReportActionEvent(
            GateReportAction.selectShipment,
            value: shipmentId,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.grey),
          padding: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(id, style: _bodyText),
                  const SizedBox(height: 8),
                  Text(detail, style: _smallText),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.navy),
          ],
        ),
      ),
    );
  }

  Widget _taskCard({
    required String title,
    required String detail,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.grey),
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _bodyText),
                  const SizedBox(height: 8),
                  Text(detail, style: _smallText),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.navy),
          ],
        ),
      ),
    );
  }

  Widget _checklistCard({required String title, required bool passed}) {
    final color = passed ? const Color(0xFF0097A7) : AppColors.navy;
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            passed ? Icons.check_circle_outline : Icons.access_time,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 8),
                Text(
                  passed
                      ? 'All mandatory checks passed'
                      : 'Required result must be rechecked',
                  style: _smallText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _noticeCard({
    required String title,
    required String message,
    required IconData icon,
  }) {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _bodyText.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, GateReportState state) {
    final bloc = context.read<GateReportBloc>();
    switch (state.page) {
      case GateReportPage.overview:
        return _bottomBar(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: state.isLoading
                  ? null
                  : () => bloc.add(
                      const GateReportActionEvent(
                        GateReportAction.refreshTasks,
                      ),
                    ),
              style: _outlinedButtonStyle(),
              child: state.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Refresh tasks'),
            ),
          ),
        );
      case GateReportPage.findShipment:
        return _bottomBar(
          child: _secondaryButton(
            label: 'Back to Gate Home',
            onPressed: () => bloc.add(
              const GateReportActionEvent(GateReportAction.returnToGateHome),
            ),
          ),
        );
      case GateReportPage.preEntryChecklist:
        return _bottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => bloc.add(
                    const GateReportActionEvent(
                      GateReportAction.completePreEntryChecklist,
                    ),
                  ),
                  style: _primaryButtonStyle(),
                  child: Text(
                    state.checklistRequiresRecheck
                        ? 'Recheck and continue'
                        : 'Continue to Reported At Gate',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _secondaryButton(
                label: 'Back to shipment search',
                onPressed: () => bloc.add(
                  const GateReportActionEvent(
                    GateReportAction.backToFindShipment,
                  ),
                ),
              ),
            ],
          ),
        );
      case GateReportPage.reportedAtGate:
        return _reportedAtGateFooter(context, state);
    }
  }

  Widget _reportedAtGateFooter(BuildContext context, GateReportState state) {
    final bloc = context.read<GateReportBloc>();
    final primary = switch (state.progress) {
      GateReportProgress.ready => ElevatedButton(
        onPressed: state.canReportAtGate
            ? () => bloc.add(
                const GateReportActionEvent(
                  GateReportAction.acceptReportAtGate,
                ),
              )
            : null,
        style: _primaryButtonStyle(),
        child: state.canReportAtGate
            ? const Text('Accept and Report at Gate')
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 18),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Accept and Report at Gate',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
      ),
      GateReportProgress.submitting => ElevatedButton(
        onPressed: null,
        style: _primaryButtonStyle(),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Submitting...'),
          ],
        ),
      ),
      GateReportProgress.middlewarePending => OutlinedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const GateReportActionEvent(GateReportAction.refreshStatus),
              ),
        style: _outlinedButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh status'),
      ),
      GateReportProgress.acknowledged => ElevatedButton(
        onPressed: () => bloc.add(
          const GateReportActionEvent(GateReportAction.openSourceGateIn),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Open Source Gate-In'),
      ),
      GateReportProgress.rejected => const SizedBox.shrink(),
    };
    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.progress == GateReportProgress.ready) ...[
            SizedBox(width: double.infinity, height: 48, child: primary),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => bloc.add(
                  const GateReportActionEvent(GateReportAction.rejectVehicle),
                ),
                style: _outlinedButtonStyle(),
                child: const Text('Reject vehicle'),
              ),
            ),
          ] else if (state.progress != GateReportProgress.rejected)
            SizedBox(width: double.infinity, height: 48, child: primary),
          const SizedBox(height: 8),
          _secondaryButton(
            label: 'Return to checklist',
            onPressed: () => bloc.add(
              const GateReportActionEvent(GateReportAction.returnToChecklist),
            ),
          ),
        ],
      ),
    );
  }

  Widget _confirmationDialog(
    BuildContext context,
    GateReportState state, {
    required bool isReject,
  }) {
    final bloc = context.read<GateReportBloc>();
    final truckNumber = state.selectedShipment == 'SHP-100246'
        ? 'HR 38 CD 7890'
        : 'HR 55 AB 1234';
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: Container(
            width: 340,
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
                const Icon(Icons.lock_outline, color: AppColors.navy),
                const SizedBox(height: 12),
                Text(
                  isReject ? 'Reject vehicle?' : 'Accept and Report at Gate?',
                  style: _cardTitle,
                ),
                const SizedBox(height: 10),
                Text(
                  '${state.selectedShipment} • $truckNumber',
                  style: _smallText,
                ),
                const SizedBox(height: 8),
                Text(
                  isReject
                      ? 'This records the vehicle rejection at the gate.'
                      : 'Both checklist sections have passed. This records '
                            'Reported At Gate only; it does not record Source Gate-In.',
                  style: _smallText,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => bloc.add(
                      GateReportActionEvent(
                        isReject
                            ? GateReportAction.confirmRejectVehicle
                            : GateReportAction.submitReportAtGate,
                      ),
                    ),
                    style: _primaryButtonStyle(),
                    child: Text(
                      isReject
                          ? 'Confirm rejection'
                          : 'Accept and Report at Gate',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => bloc.add(
                      GateReportActionEvent(
                        isReject
                            ? GateReportAction.cancelRejection
                            : GateReportAction.cancelConfirmation,
                      ),
                    ),
                    style: _outlinedButtonStyle(),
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

  Widget _secondaryButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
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

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 18);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 15);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 12);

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
