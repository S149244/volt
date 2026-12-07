import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_bloc.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_event.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_state.dart';

class GateInScreens extends StatelessWidget {
  const GateInScreens({super.key});

  static const _reasons = <String>[
    'Weighbridge unavailable',
    'Weighbridge discrepancy',
    'Other authorised reason',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GateInBloc, GateInState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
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
                        GateInPage.taskList => _buildTaskList(context, state),
                        GateInPage.record => _buildRecord(context, state),
                        GateInPage.weightCapture => _buildWeightCapture(
                          context,
                          state,
                        ),
                      },
                    ),
                    _footer(context, state),
                  ],
                ),
                if (state.isConfirmationVisible) _confirmationDialog(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GateInState state) {
    final title = switch (state.page) {
      GateInPage.taskList => 'Gate-In',
      GateInPage.record => 'Source Gate-In',
      GateInPage.weightCapture => 'Weight capture / update',
    };
    final subtitle = state.page == GateInPage.weightCapture
        ? 'Security Guard • authorised workflow'
        : 'Security Guard • Greater Noida';
    return Container(
      height: state.page == GateInPage.weightCapture ? 88 : 72,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (state.page == GateInPage.weightCapture) {
                context.read<GateInBloc>().add(
                  const GateInActionEvent(GateInAction.cancelWeightEdit),
                );
              } else if (state.page == GateInPage.record) {
                context.read<GateInBloc>().add(
                  const GateInActionEvent(GateInAction.returnToTaskList),
                );
              } else {
                context.pop();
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
                Text(subtitle, style: AppTypography.caption),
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

  Widget _buildTaskList(BuildContext context, GateInState state) {
    final query = state.searchQuery.trim().toLowerCase();
    final hasShipment =
        query.isEmpty ||
        'shp-100245 hr 55 ab 1234 rakesh kumar greater noida jaipur hub'
            .contains(query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            children: [
              Text(
                'Greater Noida Plant · Gate 2',
                style: AppTypography.caption.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 18),
              Text(
                'Gate-In — pending actions',
                style: AppTypography.section.copyWith(
                  color: AppColors.navy,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 18),
              Text('Local shipment search', style: _bodyText),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: ValueKey(state.searchClearToken),
                      onChanged: (value) => context.read<GateInBloc>().add(
                        GateInActionEvent(
                          GateInAction.searchShipments,
                          value: value,
                        ),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by Shipment ID or Truck Number',
                        hintStyle: AppTypography.body.copyWith(
                          color: AppColors.slate,
                        ),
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
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => context.read<GateInBloc>().add(
                        const GateInActionEvent(GateInAction.clearSearch),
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
              ),
              const SizedBox(height: 16),
              if (hasShipment) ...[
                _shipmentCard(),
                _taskCard(
                  title: 'Gate-In',
                  detail: '5 eligible · Tare weight and entry',
                  onTap: () => context.read<GateInBloc>().add(
                    const GateInActionEvent(GateInAction.openRecord),
                  ),
                ),
              ] else
                _card(
                  child: Text(
                    'No local shipments match this search.',
                    style: _smallText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecord(BuildContext context, GateInState state) {
    final isManual = state.weightSource == GateInWeightSource.manualFallback;
    final isUnavailable = state.weightSource == GateInWeightSource.unavailable;
    final tareIsManual =
        isManual && state.selectedWeightField == GateInWeightField.tare;
    final tareIsUnavailable =
        isUnavailable && state.selectedWeightField == GateInWeightField.tare;
    final grossIsManual =
        isManual && state.selectedWeightField == GateInWeightField.gross;
    final grossIsUnavailable =
        isUnavailable && state.selectedWeightField == GateInWeightField.gross;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      children: [
        Text('Record Source Gate-In', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(),
        _resultCard(
          title: 'Reported At Gate',
          detail: 'Acknowledged by OTM • prerequisite already recorded',
        ),
        if (isManual) _manualFallbackNotice(),
        Text(
          tareIsUnavailable ? 'Current Tare weight (kg)' : 'Tare weight (kg)',
          style: AppTypography.caption.copyWith(color: AppColors.charcoal),
        ),
        const SizedBox(height: 6),
        if (tareIsManual)
          _manualWeightField(context, state)
        else
          _readOnlyWeightField(
            tareIsUnavailable
                ? 'Not available'
                : _formatWeight(state.savedTareWeight),
          ),
        const SizedBox(height: 5),
        Text(
          _captureLocation(state, true),
          style: AppTypography.caption.copyWith(
            color: AppColors.charcoal,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 10),
        _savedWeightCard(state),
        Text(
          grossIsUnavailable
              ? 'Current Gross weight (kg)'
              : 'Gross weight (kg)',
          style: AppTypography.caption.copyWith(color: AppColors.charcoal),
        ),
        const SizedBox(height: 6),
        if (grossIsManual)
          _manualWeightField(context, state)
        else
          _readOnlyWeightField(
            grossIsUnavailable
                ? 'Not available'
                : _formatWeight(state.savedGrossWeight),
          ),
        const SizedBox(height: 5),
        Text(
          _captureLocation(state, false),
          style: AppTypography.caption.copyWith(
            color: AppColors.charcoal,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 10),
        _savedGrossWeightCard(state),
        _captureAuditCard(state),
        if (state.progress == GateInProgress.ready) ...[
          _actionButton(
            label: state.isLoading
                ? 'Refreshing weighbridge readings...'
                : 'Refresh weighbridge readings',
            onPressed: state.isLoading
                ? null
                : () => context.read<GateInBloc>().add(
                    const GateInActionEvent(
                      GateInAction.refreshWeighbridgeReadings,
                    ),
                  ),
          ),
          _actionButton(
            label: 'Manual capture / update (authorised)',
            onPressed: state.isLoading || !state.manualFallbackAuthorized
                ? null
                : () => context.read<GateInBloc>().add(
                    const GateInActionEvent(GateInAction.openWeightCapture),
                  ),
          ),
        ],
        _noticeCard(
          title: 'Configured weight authorisation',
          message: state.weighbridgeReadingsRefreshed
              ? 'Authorised weighbridge readings refreshed. Manual fallback still requires a reason.'
              : 'Plant-configured capture/update permission verified for both Tare and Gross. Weighbridge is primary; approved manual fallback requires a reason.',
        ),
        if (state.progress == GateInProgress.awaitingOtm)
          _noticeCard(
            title: 'Source Gate-In received by middleware',
            message:
                'Refresh for the authoritative Source Gate-In acknowledgement.',
          ),
        if (state.progress == GateInProgress.acknowledged)
          _noticeCard(
            title: 'Source Gate-In acknowledged',
            message: 'Tare is retained for dispatch. Vehicle moves to the loading area; Checker receives dock work.',
            icon: Icons.check_circle_outline,
            iconColor: AppColors.teal,
          ),
        if (isUnavailable && state.manualFallbackAuthorized)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              onPressed: () => context.read<GateInBloc>().add(
                const GateInActionEvent(GateInAction.enableManualFallback),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Use authorised manual fallback'),
            ),
          ),
        if (isManual) _reasonChoices(context, state),
      ],
    );
  }

  Widget _buildWeightCapture(BuildContext context, GateInState state) {
    final isTare = state.selectedWeightField == GateInWeightField.tare;
    final selectedSavedWeight = isTare
        ? state.savedTareWeight
        : state.savedGrossWeight;
    final fieldLabel = isTare ? 'Tare' : 'Gross';
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      children: [
        Text('S-29 / Source Gate-In', style: _sectionTitle),
        const SizedBox(height: 12),
        _noticeCard(
          title: 'Authorised per-field update',
          message:
              'Weighbridge remains primary. Save changes only the selected weight, '
              'after a valid reading and a required reason. The other weight is retained.',
        ),
        _resultCard(
          title: 'Saved record before this edit',
          detail:
              '$fieldLabel · ${_formatWeight(selectedSavedWeight)} kg\n'
              '${_captureLocation(state, isTare)}\n'
              '${_savedSource(state, isTare)}',
        ),
        Text('Select weight field', style: AppTypography.caption),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Tare'),
              selected: isTare,
              onSelected: (_) => context.read<GateInBloc>().add(
                const GateInActionEvent(
                  GateInAction.selectWeightField,
                  value: 'tare',
                ),
              ),
            ),
            ChoiceChip(
              label: const Text('Gross'),
              selected: !isTare,
              onSelected: (_) => context.read<GateInBloc>().add(
                const GateInActionEvent(
                  GateInAction.selectWeightField,
                  value: 'gross',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Capture or update only this weight. The other saved reading is retained.',
          style: _smallText,
        ),
        const SizedBox(height: 8),
        Text('$fieldLabel weight (kg)', style: AppTypography.caption),
        const SizedBox(height: 6),
        _weightInput(context, state),
        if (!state.isWeightValid) ...[
          const SizedBox(height: 5),
          Text(
            'Invalid draft (kg)',
            style: AppTypography.caption.copyWith(
              color: const Color(0xFFB42318),
            ),
          ),
          Text(
            'Not saved. Positive kg and a reason are required.',
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton(
              onPressed: () => context.read<GateInBloc>().add(
                const GateInActionEvent(GateInAction.addFortyKg),
              ),
              child: const Text('Add 40 kg'),
            ),
            OutlinedButton(
              onPressed: () => context.read<GateInBloc>().add(
                const GateInActionEvent(
                  GateInAction.updateTareWeight,
                  value: '-100',
                ),
              ),
              child: const Text('Invalid sample −100'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Reason for change', style: AppTypography.caption),
        const SizedBox(height: 6),
        _reasonChoices(context, state),
      ],
    );
  }

  Widget _shipmentCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SHP-100245', style: _cardTitle),
          const SizedBox(height: 8),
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
          const SizedBox(height: 8),
          Text(detail, style: _smallText),
        ],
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

  Widget _readOnlyWeightField(String value) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.mist,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          Expanded(child: Text(value, style: _smallText)),
          const Icon(Icons.lock_outline, color: AppColors.slate, size: 18),
        ],
      ),
    );
  }

  Widget _manualWeightField(BuildContext context, GateInState state) {
    return TextFormField(
      key: ValueKey('${state.selectedWeightField}-${state.weightSource}'),
      initialValue: _formatWeight(_selectedDraft(state)),
      keyboardType: TextInputType.number,
      onChanged: (value) => _updateSelectedWeight(context, state, value),
      decoration: _weightInputDecoration(),
    );
  }

  Widget _weightInput(BuildContext context, GateInState state) {
    return TextFormField(
      key: ValueKey(state.selectedWeightField),
      initialValue: _selectedDraft(state),
      keyboardType: TextInputType.number,
      onChanged: (value) => _updateSelectedWeight(context, state, value),
      decoration: _weightInputDecoration(),
    );
  }

  String _selectedDraft(GateInState state) {
    return state.selectedWeightField == GateInWeightField.tare
        ? state.tareWeightDraft
        : state.grossWeightDraft;
  }

  void _updateSelectedWeight(
    BuildContext context,
    GateInState state,
    String value,
  ) {
    context.read<GateInBloc>().add(
      GateInActionEvent(
        state.selectedWeightField == GateInWeightField.tare
            ? GateInAction.updateTareWeight
            : GateInAction.updateGrossWeight,
        value: value.replaceAll(',', ''),
      ),
    );
  }

  InputDecoration _weightInputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Widget _savedWeightCard(GateInState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tare saved record', style: _cardTitle),
          const SizedBox(height: 8),
          Text(_formatWeight(state.savedTareWeight), style: _smallText),
          const SizedBox(height: 8),
          Text(_captureLocation(state, true), style: _captureTextStyle),
          Text(
            _savedSource(state, true),
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _savedGrossWeightCard(GateInState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gross saved record', style: _cardTitle),
          const SizedBox(height: 8),
          Text(_formatWeight(state.savedGrossWeight), style: _smallText),
          const SizedBox(height: 8),
          Text(_captureLocation(state, false), style: _captureTextStyle),
          Text(
            _savedSource(state, false),
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _captureAuditCard(GateInState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Per-field capture audit', style: _cardTitle),
          const SizedBox(height: 8),
          Text(
            'Tare · ${_formatWeight(state.savedTareWeight)} kg · '
            '${_captureLocation(state, true)} · ${_savedSource(state, true)}',
            style: _smallText,
          ),
          const SizedBox(height: 8),
          Text(
            'Gross · ${_formatWeight(state.savedGrossWeight)} kg · '
            '${_captureLocation(state, false)} · ${_savedSource(state, false)}',
            style: _smallText,
          ),
          const SizedBox(height: 8),
          Text(
            'Each saved weight retains its own source, capture time and reason. '
            'Draft errors and submission retries do not overwrite saved readings.',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  String _savedSource(GateInState state, bool isTare) {
    final reason = isTare ? state.savedReason : state.savedGrossReason;
    return reason.isEmpty
        ? 'Automatic weighbridge reading'
        : 'Authorised manual fallback · $reason';
  }

  String _captureLocation(GateInState state, bool isTare) {
    final reason = isTare ? state.savedReason : state.savedGrossReason;
    final capturedAt = isTare
        ? state.savedTareCapturedAt
        : state.savedGrossCapturedAt;
    return reason.isEmpty
        ? 'WB-02 · $capturedAt'
        : 'Manual capture · $capturedAt';
  }

  Widget _actionButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: onPressed,
          style: _outlinedButtonStyle(),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _manualFallbackNotice() {
    return _noticeCard(
      title: 'Authorised manual fallback',
      message:
          'Configured capture/update permission verified for both weights. '
          'Manual fallback requires a reason.',
    );
  }

  Widget _reasonChoices(BuildContext context, GateInState state) {
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      children: _reasons.map((reason) {
        return ChoiceChip(
          label: Text(reason),
          selected: state.reason == reason,
          onSelected: (_) => context.read<GateInBloc>().add(
            GateInActionEvent(GateInAction.selectReason, value: reason),
          ),
          labelStyle: AppTypography.caption,
        );
      }).toList(),
    );
  }

  Widget _noticeCard({
    required String title,
    required String message,
    IconData icon = Icons.info_outline,
    Color iconColor = AppColors.navy,
  }) {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: iconColor),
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

  Widget _confirmationDialog(BuildContext context) {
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
                const Icon(Icons.lock_outline, color: AppColors.navy),
                const SizedBox(height: 12),
                Text('Confirm Source Gate-In?', style: _cardTitle),
                const SizedBox(height: 10),
                Text(
                  'SHP-100245 • HR 55 AB 1234',
                  style: AppTypography.body.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Confirm tare and gross and their retained source/time. '
                  'Record Source Gate-In once; completion awaits OTM acknowledgement.',
                  style: _smallText,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => context.read<GateInBloc>().add(
                      const GateInActionEvent(GateInAction.submitGateIn),
                    ),
                    style: _primaryButtonStyle(),
                    child: const Text('Confirm Gate-In'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => context.read<GateInBloc>().add(
                      const GateInActionEvent(GateInAction.cancelConfirmation),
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

  Widget _footer(BuildContext context, GateInState state) {
    final bloc = context.read<GateInBloc>();
    if (state.page == GateInPage.taskList) {
      return _bottomBar(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: state.isLoading
                ? null
                : () => bloc.add(
                    const GateInActionEvent(GateInAction.refreshTasks),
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
    }

    final isEditingWeight = state.page == GateInPage.weightCapture;
    final primaryLabel = isEditingWeight
        ? 'Save selected weight'
        : switch (state.progress) {
            GateInProgress.ready => 'Confirm Gate-In',
            GateInProgress.submitting => 'Submitting Gate-In…',
            GateInProgress.awaitingOtm ||
            GateInProgress.acknowledged => 'Refresh status',
          };
    final isSubmissionButton =
        !isEditingWeight && state.progress == GateInProgress.ready;
    final canSubmit = isEditingWeight
        ? state.manualFallbackAuthorized &&
              !state.isLoading &&
              state.isWeightValid &&
              state.reason.trim().isNotEmpty
        : state.canConfirmGateIn;

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: isSubmissionButton
                ? ElevatedButton(
                    onPressed: canSubmit
                        ? () => bloc.add(
                            const GateInActionEvent(GateInAction.confirmGateIn),
                          )
                        : null,
                    style: _primaryButtonStyle(),
                    child: canSubmit
                        ? Text(primaryLabel)
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_outline, size: 18),
                              SizedBox(width: 8),
                              Text('Confirm Gate-In'),
                            ],
                          ),
                  )
                : OutlinedButton(
                    onPressed: isEditingWeight
                        ? canSubmit
                              ? () => bloc.add(
                                  const GateInActionEvent(
                                    GateInAction.saveWeight,
                                  ),
                                )
                              : null
                        : state.progress == GateInProgress.submitting ||
                              state.isLoading
                        ? null
                        : () => bloc.add(
                            const GateInActionEvent(GateInAction.refreshStatus),
                          ),
                    style: _outlinedButtonStyle(),
                    child:
                        state.progress == GateInProgress.submitting ||
                            state.isLoading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(primaryLabel),
                  ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => bloc.add(
                GateInActionEvent(
                  isEditingWeight
                      ? GateInAction.cancelWeightEdit
                      : GateInAction.returnToGateHome,
                ),
              ),
              style: _outlinedButtonStyle(),
              child: Text(
                isEditingWeight
                    ? 'Cancel / keep saved readings'
                    : 'Return to Gate Home',
              ),
            ),
          ),
        ],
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
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  String _formatWeight(String rawValue) {
    final value = int.tryParse(rawValue.replaceAll(',', '').trim());
    if (value == null) return rawValue;
    final digits = value.abs().toString();
    final groups = <String>[];
    var end = digits.length;
    while (end > 3) {
      groups.insert(0, digits.substring(end - 3, end));
      end -= 3;
    }
    groups.insert(0, digits.substring(0, end));
    return '${value < 0 ? '-' : ''}${groups.join(',')}';
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 17);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 14);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 12);
  TextStyle get _captureTextStyle =>
      AppTypography.caption.copyWith(fontSize: 10);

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
