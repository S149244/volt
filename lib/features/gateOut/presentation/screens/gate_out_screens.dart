import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_bloc.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_event.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';

class GateOutScreens extends StatelessWidget {
  const GateOutScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GateOutBloc, GateOutState>(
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
                        GateOutPage.taskList => _buildTaskList(context, state),
                        GateOutPage.grossDhanCheck => _buildGrossDhanCheck(
                          context,
                          state,
                        ),
                        GateOutPage.weightCapture => _buildWeightCapture(
                          context,
                          state,
                        ),
                        GateOutPage.readiness => _buildReadiness(
                          context,
                          state,
                        ),
                      },
                    ),
                    _footer(context, state),
                  ],
                ),
                if (state.mismatchDialogVisible) _mismatchDialog(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GateOutState state) {
    final title = switch (state.page) {
      GateOutPage.taskList => 'Gate-Out',
      GateOutPage.grossDhanCheck => 'Gross / Dhan Check',
      GateOutPage.weightCapture => 'Manual capture / update',
      GateOutPage.readiness => 'Gate-Out readiness',
    };
    return Container(
      height: 84,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              final action = switch (state.page) {
                GateOutPage.taskList => null,
                GateOutPage.grossDhanCheck => GateOutAction.backToTaskList,
                GateOutPage.weightCapture => GateOutAction.cancelManualCapture,
                GateOutPage.readiness => GateOutAction.returnToCheck,
              };
              if (action == null) {
                context.pop();
              } else {
                context.read<GateOutBloc>().add(GateOutActionEvent(action));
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

  Widget _buildTaskList(BuildContext context, GateOutState state) {
    final query = state.searchQuery.trim().toLowerCase();
    final hasShipment =
        query.isEmpty ||
        'shp-100245 hr 55 ab 1234 rakesh kumar greater noida jaipur hub'
            .contains(query);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      children: [
        Text(
          'Greater Noida Plant · Gate 2',
          style: AppTypography.caption.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 18),
        Text(
          'Gate-Out — pending actions',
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
                onChanged: (value) => context.read<GateOutBloc>().add(
                  GateOutActionEvent(
                    GateOutAction.searchShipments,
                    value: value,
                  ),
                ),
                decoration: _searchDecoration(),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: OutlinedButton(
                onPressed: () => context.read<GateOutBloc>().add(
                  const GateOutActionEvent(GateOutAction.clearSearch),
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
            title: 'Gate-Out',
            detail: '3 eligible · Gross weight, Dhan and dispatch',
            onTap: () => context.read<GateOutBloc>().add(
              const GateOutActionEvent(GateOutAction.openCheck),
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
    );
  }

  Widget _buildGrossDhanCheck(BuildContext context, GateOutState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      children: [
        Text('Gross / Dhan Check', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(),
        if (!state.dhanCheckConfigured)
          _noticeCard(
            title: 'Configuration unavailable',
            message:
                'Dhan Check configuration is not available for this plant. '
                'Contact VBL Plant Operations.',
            icon: Icons.lock_outline,
          ),
        if (!state.grossReadingAvailable)
          _noticeCard(
            title: 'Gross reading unavailable',
            message:
                'The weighbridge gross reading is unavailable. Refresh the '
                'reading before continuing. Manual entry is not enabled here.',
            icon: Icons.warning_amber_outlined,
          ),
        _buildValidationStatus(context, state),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Calculate physical quantity', style: _cardTitle),
              const SizedBox(height: 12),
              _quantityRow(context, state, const ['L1', 'L2']),
              const SizedBox(height: 10),
              _quantityRow(context, state, const ['B1', 'B2', 'Misc']),
              const SizedBox(height: 10),
              _quantityRow(context, state, const ['H1', 'H2']),
              if (state.hasInvalidQuantity) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 18,
                      color: Color(0xFFB42318),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Invalid draft (cases). Not saved. Enter zero or a '
                        'positive whole number in each field.',
                        style: AppTypography.caption.copyWith(
                          color: const Color(0xFFB42318),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              _totalCard(state),
            ],
          ),
        ),
        _weightRecord(
          title: 'Tare',
          value: state.tareWeight,
          capturedAt: state.tareCapturedAt,
          reason: state.tareReason,
          readOnlyValue: _formatWeight(state.tareWeight),
        ),
        _weightRecord(
          title: 'Gross',
          value: state.grossWeight,
          capturedAt: state.grossCapturedAt,
          reason: state.grossReason,
          readOnlyValue: state.grossReadingAvailable
              ? _formatWeight(state.grossWeight)
              : 'Not available',
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Configured weight authorisation', style: _cardTitle),
              const SizedBox(height: 8),
              Text(
                state.weighbridgeReadingsRefreshed
                    ? 'Authorised weighbridge readings refreshed. Manual fallback still requires a reason.'
                    : 'Weighbridge is primary. Plant-configured manual capture is authorised only when a reason is recorded.',
                style: _smallText,
              ),
            ],
          ),
        ),
        _resultCard(
          title: 'Plant configuration',
          detail: 'Greater Noida · GN-DHAN-01',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            '(L1 + L2) + (B1 + B2) + (H1 + H2) + Miscellaneous. '
            'Tare and Gross Weight are excluded.',
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ),
        if (state.dhanCheckConfigured) ...[
          _actionButton(
            label: state.isLoading
                ? 'Refreshing weighbridge readings...'
                : 'Refresh weighbridge readings',
            onPressed: state.isLoading || state.isSubmitting
                ? null
                : () => context.read<GateOutBloc>().add(
                    const GateOutActionEvent(GateOutAction.refreshGrossReading),
                  ),
          ),
          _actionButton(
            label: 'Manual capture / update (authorised)',
            onPressed:
                state.manualCaptureAuthorized &&
                    !state.isSubmitting &&
                    !state.isLoading
                ? () => context.read<GateOutBloc>().add(
                    const GateOutActionEvent(GateOutAction.openManualCapture),
                  )
                : null,
          ),
        ],
      ],
    );
  }

  Widget _buildWeightCapture(BuildContext context, GateOutState state) {
    final isTare = state.selectedWeightField == GateOutWeightField.tare;
    final weightLabel = isTare ? 'Tare' : 'Gross';
    final savedValue = isTare ? state.tareWeight : state.grossWeight;
    final savedReason = isTare ? state.tareReason : state.grossReason;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      children: [
        Text('Manual capture / update', style: _sectionTitle),
        const SizedBox(height: 12),
        _noticeCard(
          title: 'Configured weight authorisation',
          message: 'Manual capture is authorised for Tare and Gross. Enter a positive reading and a reason; the other saved weight remains unchanged.',
          icon: Icons.lock_outline,
        ),
        _resultCard(
          title: '$weightLabel saved record',
          detail:
              '${_formatWeight(savedValue)} kg\n'
              '${_captureLocation(isTare ? state.tareReason : state.grossReason, isTare ? state.tareCapturedAt : state.grossCapturedAt)}\n'
              '${_captureSource(savedReason)}',
        ),
        Text('Select weight field', style: AppTypography.caption),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Tare'),
              selected: isTare,
              onSelected: (_) => context.read<GateOutBloc>().add(
                const GateOutActionEvent(
                  GateOutAction.selectWeightField,
                  field: 'tare',
                ),
              ),
            ),
            ChoiceChip(
              label: const Text('Gross'),
              selected: !isTare,
              onSelected: (_) => context.read<GateOutBloc>().add(
                const GateOutActionEvent(
                  GateOutAction.selectWeightField,
                  field: 'gross',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('$weightLabel weight (kg)', style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(state.selectedWeightField),
          initialValue: state.weightDraft,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          onChanged: (value) => context.read<GateOutBloc>().add(
            GateOutActionEvent(GateOutAction.updateWeightDraft, value: value),
          ),
          decoration: _searchDecoration(),
        ),
        if (!state.isWeightDraftValid) ...[
          const SizedBox(height: 6),
          Text(
            'Enter a positive whole-number weight.',
            style: AppTypography.caption.copyWith(
              color: const Color(0xFFB42318),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          'Reason for manual capture / update',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children:
              const [
                    'Weighbridge unavailable',
                    'Weighbridge discrepancy',
                    'Other authorised reason',
                  ]
                  .map(
                    (reason) => ChoiceChip(
                      label: Text(reason),
                      selected: state.weightReason == reason,
                      onSelected: (_) => context.read<GateOutBloc>().add(
                        GateOutActionEvent(
                          GateOutAction.selectWeightReason,
                          value: reason,
                        ),
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
    );
  }

  Widget _weightRecord({
    required String title,
    required String value,
    required String capturedAt,
    required String reason,
    required String readOnlyValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _lockedValue(label: '$title weight (kg)', value: readOnlyValue),
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 10),
          child: Text(
            _captureLocation(reason, capturedAt),
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ),
        _resultCard(
          title: '$title saved record',
          detail:
              '${_formatWeight(value)}\n'
              '${_captureLocation(reason, capturedAt)}\n'
              '${_captureSource(reason)}',
        ),
      ],
    );
  }

  String _captureLocation(String reason, String capturedAt) {
    return reason.isEmpty
        ? 'WB-02 · $capturedAt'
        : 'Manual capture · $capturedAt';
  }

  String _captureSource(String reason) {
    return reason.isEmpty
        ? 'Automatic weighbridge reading'
        : 'Authorised manual fallback · $reason';
  }

  String _formatWeight(String value) {
    final weight = int.tryParse(value.replaceAll(',', '').trim());
    if (weight == null) return value;
    final digits = weight.toString();
    final groups = <String>[];
    var end = digits.length;
    while (end > 3) {
      groups.insert(0, digits.substring(end - 3, end));
      end -= 3;
    }
    groups.insert(0, digits.substring(0, end));
    return groups.join(',');
  }

  Widget _buildValidationStatus(BuildContext context, GateOutState state) {
    final (String title, String detail, IconData icon, Color color)? content =
        switch (state.validationStatus) {
          GateOutValidationStatus.notCalculated => null,
          GateOutValidationStatus.awaitingValidation => (
            'Calculated, awaiting validation',
            'Submitting the physical quantity for comparison with the system record.',
            Icons.hourglass_top,
            AppColors.navy,
          ),
          GateOutValidationStatus.match => (
            'Quantity Match',
            'Physical quantity matches the system record. Continue to Gate-Out readiness.',
            Icons.check_circle_outline,
            const Color(0xFF18794E),
          ),
          GateOutValidationStatus.mismatch => (
            'Quantity Mismatch',
            'Physical quantity does not match the system record. Authorisation is required before Gate-Out can proceed.',
            Icons.warning_amber_outlined,
            const Color(0xFFB54708),
          ),
          GateOutValidationStatus.failed => (
            'Quantity validation failed',
            'The system could not validate this quantity. Check the reading and try again.',
            Icons.error_outline,
            const Color(0xFFB42318),
          ),
        };
    if (content == null) return const SizedBox.shrink();
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(content.$3, color: content.$4, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content.$1,
                  style: _bodyText.copyWith(
                    color: content.$4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(content.$2, style: _smallText),
                if (state.validationStatus ==
                        GateOutValidationStatus.mismatch &&
                    state.authorizationStatusVisible) ...[
                  const SizedBox(height: 8),
                  Text('Authorisation status', style: _cardTitle),
                  const SizedBox(height: 4),
                  Text(
                    'The quantity mismatch requires an OTM authorisation '
                    'decision. VOLT cannot approve or reject it.',
                    style: _smallText,
                  ),
                ],
                if (state.validationStatus ==
                        GateOutValidationStatus.mismatch &&
                    !state.authorizationStatusVisible) ...[
                  const SizedBox(height: 5),
                  Text(
                    'View authorisation status to check the OTM workflow.',
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadiness(BuildContext context, GateOutState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      children: [
        Text('Gate-Out readiness', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(),
        _noticeCard(
          title: 'Quantity Match',
          message:
              'The physical quantity matched the system record. Continue with '
              'the remaining dispatch checks before vehicle exit.',
          icon: Icons.check_circle_outline,
        ),
        _resultCard(
          title: 'Physical quantity',
          detail: '${state.totalPhysicalCases} cases',
        ),
        _noticeCard(
          title: 'Authoritative checks remain required',
          message:
              'This check does not itself authorise Gate-Out. Complete the '
              'remaining dispatch checks in the assigned workflow.',
          icon: Icons.info_outline,
        ),
      ],
    );
  }

  Widget _mismatchDialog(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: Container(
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
                const Icon(Icons.warning_amber_outlined, color: AppColors.navy),
                const SizedBox(height: 12),
                Text('Quantity Mismatch', style: _cardTitle),
                const SizedBox(height: 10),
                Text(
                  'SHP-100245 · HR 55 AB 1234',
                  style: AppTypography.body.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Dismiss and recheck the permitted physical measurements. '
                  'The expected numeric OTM quantity is not shown to the Guard.',
                  style: _smallText,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => context.read<GateOutBloc>().add(
                      const GateOutActionEvent(
                        GateOutAction.dismissMismatchAlert,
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

  Widget _quantityRow(
    BuildContext context,
    GateOutState state,
    List<String> fields,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < fields.length; index++) ...[
          if (index > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(5, 0, 5, 12),
              child: Text('+', style: _bodyText),
            ),
          Expanded(child: _quantityField(context, state, fields[index])),
        ],
      ],
    );
  }

  Widget _quantityField(
    BuildContext context,
    GateOutState state,
    String field,
  ) {
    final value = state.physicalQuantityDraft[field] ?? '';
    final parsed = int.tryParse(value.trim());
    final isInvalid = parsed == null || parsed < 0;
    final readOnly = state.quantityFieldsReadOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(field, style: AppTypography.caption.copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        SizedBox(
          height: 42,
          child: TextFormField(
            key: ValueKey('quantity-$field'),
            initialValue: value,
            readOnly: readOnly,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            onChanged: (value) => context.read<GateOutBloc>().add(
              GateOutActionEvent(
                GateOutAction.updateQuantity,
                field: field,
                value: value,
              ),
            ),
            style: AppTypography.body.copyWith(fontSize: 13),
            decoration: InputDecoration(
              filled: true,
              fillColor: readOnly ? AppColors.mist : AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              suffixIcon: readOnly
                  ? const Icon(Icons.lock_outline, size: 15)
                  : isInvalid
                  ? const Icon(
                      Icons.error_outline,
                      size: 16,
                      color: Color(0xFFB42318),
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.field),
                borderSide: BorderSide(
                  color: isInvalid && !readOnly
                      ? const Color(0xFFB42318)
                      : AppColors.grey,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.field),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _totalCard(GateOutState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          Expanded(child: Text('Total Physical', style: _cardTitle)),
          Text(
            state.totalPhysicalCases?.toString() ?? '—',
            style: AppTypography.title.copyWith(color: AppColors.navy),
          ),
          const SizedBox(width: 6),
          Text('cases', style: _smallText),
        ],
      ),
    );
  }

  Widget _lockedValue({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 5),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.mist,
            border: Border.all(color: AppColors.grey),
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          child: Row(
            children: [
              Expanded(child: Text(value, style: _smallText)),
              const Icon(Icons.lock_outline, color: AppColors.slate, size: 17),
            ],
          ),
        ),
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

  Widget _footer(BuildContext context, GateOutState state) {
    final bloc = context.read<GateOutBloc>();
    if (state.page == GateOutPage.taskList) {
      return _bottomBar(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: state.isLoading
                ? null
                : () => bloc.add(
                    const GateOutActionEvent(GateOutAction.refreshTasks),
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

    if (state.page == GateOutPage.weightCapture) {
      return _bottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: state.canSaveManualWeight
                    ? () => bloc.add(
                        const GateOutActionEvent(
                          GateOutAction.saveManualWeight,
                        ),
                      )
                    : null,
                style: _primaryButtonStyle(),
                child: const Text('Save selected weight'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => bloc.add(
                  const GateOutActionEvent(GateOutAction.cancelManualCapture),
                ),
                style: _outlinedButtonStyle(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      );
    }

    if (state.page == GateOutPage.readiness) {
      return _bottomBar(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () =>
                bloc.add(const GateOutActionEvent(GateOutAction.returnToCheck)),
            style: _outlinedButtonStyle(),
            child: const Text('Back to Gross / Dhan Check'),
          ),
        ),
      );
    }

    final isGrossUnavailable = !state.grossReadingAvailable;
    final isMismatch =
        state.validationStatus == GateOutValidationStatus.mismatch;
    final isMatch = state.validationStatus == GateOutValidationStatus.match;
    final primaryLabel = state.isSubmitting || state.isLoading
        ? 'Submitting values…'
        : isGrossUnavailable
        ? 'Refresh reading'
        : isMismatch
        ? state.authorizationStatusVisible
              ? 'Re-enter physical measurements'
              : 'View authorisation status'
        : 'Next';
    final VoidCallback? onPrimary = state.isSubmitting || state.isLoading
        ? null
        : isGrossUnavailable
        ? () => bloc.add(
            const GateOutActionEvent(GateOutAction.refreshGrossReading),
          )
        : !state.dhanCheckConfigured || state.hasInvalidQuantity
        ? null
        : isMismatch
        ? () => bloc.add(
            GateOutActionEvent(
              state.authorizationStatusVisible
                  ? GateOutAction.reenterPhysicalMeasurements
                  : GateOutAction.viewAuthorizationStatus,
            ),
          )
        : isMatch
        ? () => bloc.add(
            const GateOutActionEvent(GateOutAction.continueToReadiness),
          )
        : () => bloc.add(
            const GateOutActionEvent(GateOutAction.calculateQuantity),
          );
    final primary = isGrossUnavailable
        ? OutlinedButton(
            onPressed: onPrimary,
            style: _outlinedButtonStyle(),
            child: state.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(primaryLabel),
          )
        : ElevatedButton(
            onPressed: onPrimary,
            style: _primaryButtonStyle(),
            child: state.isSubmitting || state.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(primaryLabel),
          );

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: double.infinity, height: 48, child: primary),
          if (isMismatch && state.authorizationStatusVisible) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: state.isLoading
                    ? null
                    : () => bloc.add(
                        const GateOutActionEvent(
                          GateOutAction.refreshOtmStatus,
                        ),
                      ),
                style: _outlinedButtonStyle(),
                child: state.isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Refresh OTM status'),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => bloc.add(
                const GateOutActionEvent(GateOutAction.backToTaskList),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Back to gate work'),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: 'Search by Shipment ID or Truck Number',
      hintStyle: AppTypography.body.copyWith(color: AppColors.slate),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 17);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 14);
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
