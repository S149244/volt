import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_bloc.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_event.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_state.dart';

class DockerAssignmentScreens extends StatelessWidget {
  const DockerAssignmentScreens({super.key});

  static const _overrideReasons = <String>[
    'Assigned dock occupied',
    'Safety restriction',
    'Other authorised reason',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DockerAssignmentBloc, DockerAssignmentState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(
                  child: switch (state.page) {
                    DockerAssignmentPage.assignment => _buildAssignment(
                      context,
                      state,
                    ),
                    DockerAssignmentPage.overrideConfirmation =>
                      _buildOverrideConfirmation(context, state),
                    DockerAssignmentPage.dockInspection => _buildDockInspection(
                      state,
                    ),
                  },
                ),
                _footer(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DockerAssignmentState state) {
    final title = state.page == DockerAssignmentPage.dockInspection
        ? 'Dock-side inspection'
        : 'Dock assignment';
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
                case DockerAssignmentPage.assignment:
                  context.pop();
                case DockerAssignmentPage.overrideConfirmation:
                  context.read<DockerAssignmentBloc>().add(
                    const DockerAssignmentActionEvent(
                      DockerAssignmentAction.cancelOverride,
                    ),
                  );
                case DockerAssignmentPage.dockInspection:
                  context.read<DockerAssignmentBloc>().add(
                    const DockerAssignmentActionEvent(
                      DockerAssignmentAction.backToAssignment,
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
                Text('Checker · Greater Noida', style: AppTypography.caption),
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

  Widget _buildAssignment(BuildContext context, DockerAssignmentState state) {
    final isReadOnly = state.finalDockReadOnly;
    final finalLabel = isReadOnly
        ? 'Accepted final dock'
        : 'Final Dock Number (Checker)';
    final finalHelper = isReadOnly
        ? state.dockAssignmentAvailable && state.requiresOverride
              ? 'Read-only · Overridden by Checker'
              : 'Read-only\nOTM value retained'
        : !state.dockAssignmentAvailable
        ? 'Manually entered by Checker'
        : state.requiresOverride
        ? 'Overridden by Checker'
        : 'OTM value retained';

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Review dock and record arrival', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Source Gate-In', style: _cardTitle),
              const SizedBox(height: 8),
              Text(
                state.sourceGateInAcknowledged
                    ? 'Acknowledged by OTM'
                    : 'Not acknowledged by OTM',
                style: _smallText,
              ),
            ],
          ),
        ),
        _readOnlyField(
          label: 'OTM Dock Number (original)',
          value: state.dockAssignmentAvailable
              ? state.originalDockNumber
              : 'Not provided',
        ),
        const SizedBox(height: 2),
        _finalDockField(context, state, label: finalLabel, helper: finalHelper),
        if (state.progress == DockerArrivalProgress.ready &&
            state.dockAssignmentAvailable)
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () => context.read<DockerAssignmentBloc>().add(
                DockerAssignmentActionEvent(
                  DockerAssignmentAction.useOriginalDock,
                ),
              ),
              child: const Text('Use original OTM dock'),
            ),
          ),
        if (!state.sourceGateInAcknowledged)
          _noticeCard(
            title: 'Source Gate-In not acknowledged',
            message: 'Dock arrival cannot be recorded until OTM acknowledges Source Gate-In.',
            icon: Icons.lock_outline,
          ),
        if (state.progress == DockerArrivalProgress.assignmentPending)
          _noticeCard(
            title: 'Arrival request received',
            message: 'Refresh the dock assignment to check the authoritative arrival status.',
            icon: Icons.info_outline,
          ),
        if (state.progress == DockerArrivalProgress.assignmentPending)
          _noticeCard(
            title: 'Arrival request received',
            message: 'Refresh the dock assignment to check the authoritative arrival status.',
            icon: Icons.info_outline,
          ),
        if (state.progress == DockerArrivalProgress.acknowledged)
          _noticeCard(
            title: 'Arrival acknowledged',
            message: 'OTM acknowledged the reported dock arrival. Dock-side inspection is the next activity.',
            icon: Icons.check_circle_outline,
          ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Actor / assignment time', style: _cardTitle),
              const SizedBox(height: 8),
              Text(
                'Kavita Singh · Dock reviewed 13 Nov 2026, 09:09 IST',
                style: _smallText,
              ),
            ],
          ),
        ),
        if (state.progress == DockerArrivalProgress.arrivalPending)
          _noticeCard(
            title: 'Arrival pending acknowledgement',
            message: 'Arrival details were submitted. Waiting for confirmation from OTM.',
            icon: Icons.info_outline,
          ),
        if (state.progress == DockerArrivalProgress.arrivalPending &&
            state.requiresOverride)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Override: ${state.overrideReason}\nKavita Singh · 13 Nov 2026, 09:09 IST',
              style: _smallText,
            ),
          ),
      ],
    );
  }

  Widget _buildOverrideConfirmation(
    BuildContext context,
    DockerAssignmentState state,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Confirm dock override', style: _sectionTitle),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Original and final dock', style: _cardTitle),
              const SizedBox(height: 8),
              Text('Kavita Singh', style: _smallText),
              Text('13 Nov 2026, 09:09 IST', style: _smallText),
            ],
          ),
        ),
        _readOnlyField(
          label: 'OTM Dock Number (original)',
          value: state.dockAssignmentAvailable
              ? state.originalDockNumber
              : 'Not provided',
        ),
        const SizedBox(height: 12),
        _readOnlyField(
          label: 'Final Checker dock',
          value: state.finalDockNumber,
        ),
        const SizedBox(height: 12),
        Text('Override reason *', style: AppTypography.caption),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: state.overrideReason.isEmpty
              ? null
              : state.overrideReason,
          isExpanded: true,
          decoration: _fieldDecoration(),
          hint: Text(
            'Select an override reason',
            style: AppTypography.label.copyWith(color: AppColors.slate),
          ),
          items: _overrideReasons
              .map(
                (reason) => DropdownMenuItem<String>(
                  value: reason,
                  child: Text(reason, style: AppTypography.label),
                ),
              )
              .toList(),
          onChanged: (reason) {
            if (reason != null) {
              context.read<DockerAssignmentBloc>().add(
                DockerAssignmentActionEvent(
                  DockerAssignmentAction.selectOverrideReason,
                  value: reason,
                ),
              );
            }
          },
        ),
        if (state.overrideReason == 'Assigned dock occupied')
          _card(child: Text('Assigned dock occupied', style: _smallText)),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            'Plant/dock rule: an override reason is mandatory. Arrival is sent only after this separate confirmation. Keeping the original dock needs no override reason.',
            style: _smallText,
          ),
        ),
      ],
    );
  }

  Widget _buildDockInspection(DockerAssignmentState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Dock-side inspection', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(),
        _noticeCard(
          title: 'Arrival acknowledged by OTM',
          message: 'Dock-side inspection is the next assigned activity. No inspection result has been recorded here.',
          icon: Icons.check_circle_outline,
        ),
        _readOnlyField(
          label: 'Accepted final dock',
          value: state.finalDockNumber,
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
          Text('HR 55 AB 1234 · Rakesh Kumar', style: _smallText),
          Text('Greater Noida → Jaipur Hub', style: _smallText),
        ],
      ),
    );
  }

  Widget _finalDockField(
    BuildContext context,
    DockerAssignmentState state, {
    required String label,
    required String helper,
  }) {
    final isReadOnly = state.finalDockReadOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(
            '${state.page}-${state.progress}-${state.finalDockInputRevision}',
          ),
          initialValue: state.finalDockNumber,
          readOnly: isReadOnly,
          onTap: isReadOnly || state.isEditingFinalDock
              ? null
              : () => context.read<DockerAssignmentBloc>().add(
                  const DockerAssignmentActionEvent(
                    DockerAssignmentAction.beginEditingFinalDock,
                  ),
                ),
          onChanged: (value) => context.read<DockerAssignmentBloc>().add(
            DockerAssignmentActionEvent(
              DockerAssignmentAction.updateFinalDock,
              value: value,
            ),
          ),
          style: AppTypography.body.copyWith(fontSize: 13),
          decoration: _fieldDecoration(
            fillColor: isReadOnly ? AppColors.mist : AppColors.white,
            suffixIcon: isReadOnly
                ? const Icon(Icons.lock_outline, color: AppColors.slate)
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(helper, style: AppTypography.caption.copyWith(fontSize: 10)),
        if (state.isEditingFinalDock) ...[
          const SizedBox(height: 8),
          Text(
            'Enter the final dock number, then tap Done.',
            style: _smallText,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => context.read<DockerAssignmentBloc>().add(
                    const DockerAssignmentActionEvent(
                      DockerAssignmentAction.clearFinalDock,
                    ),
                  ),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<DockerAssignmentBloc>().add(
                      const DockerAssignmentActionEvent(
                        DockerAssignmentAction.cancelEditingFinalDock,
                      ),
                    );
                    FocusScope.of(context).unfocus();
                  },
                  style: _outlinedButtonStyle(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<DockerAssignmentBloc>().add(
                      const DockerAssignmentActionEvent(
                        DockerAssignmentAction.finishEditingFinalDock,
                      ),
                    );
                    FocusScope.of(context).unfocus();
                  },
                  style: _primaryButtonStyle(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _readOnlyField({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 6),
          Container(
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
                const Icon(
                  Icons.lock_outline,
                  color: AppColors.slate,
                  size: 18,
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
                const SizedBox(height: 6),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, DockerAssignmentState state) {
    final bloc = context.read<DockerAssignmentBloc>();
    if (state.page == DockerAssignmentPage.overrideConfirmation) {
      return _bottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: state.canConfirmOverride
                    ? () => bloc.add(
                        const DockerAssignmentActionEvent(
                          DockerAssignmentAction.confirmDockOverrideAndRecord,
                        ),
                      )
                    : null,
                style: _primaryButtonStyle(),
                child: const Text('Confirm override and record arrival'),
              ),
            ),
            const SizedBox(height: 8),
            _secondaryButton(
              label: 'Back to dock assignment',
              onPressed: () => bloc.add(
                const DockerAssignmentActionEvent(
                  DockerAssignmentAction.cancelOverride,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.page == DockerAssignmentPage.dockInspection) {
      return _bottomBar(
        child: _secondaryButton(
          label: 'Back to dock assignment',
          onPressed: () => bloc.add(
            const DockerAssignmentActionEvent(
              DockerAssignmentAction.backToAssignment,
            ),
          ),
        ),
      );
    }

    final Widget primary = switch (state.progress) {
      DockerArrivalProgress.ready => ElevatedButton(
        onPressed: state.canRecordDockArrival
            ? () => bloc.add(
                const DockerAssignmentActionEvent(
                  DockerAssignmentAction.recordDockArrival,
                ),
              )
            : null,
        style: _primaryButtonStyle(),
        child: const Text('Record dock arrival'),
      ),
      DockerArrivalProgress.submitting => ElevatedButton(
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
      DockerArrivalProgress.assignmentPending => OutlinedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const DockerAssignmentActionEvent(
                  DockerAssignmentAction.refreshAssignment,
                ),
              ),
        style: _outlinedButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh assignment'),
      ),
      DockerArrivalProgress.arrivalPending => ElevatedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const DockerAssignmentActionEvent(
                  DockerAssignmentAction.refreshArrivalStatus,
                ),
              ),
        style: _primaryButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh arrival status'),
      ),
      DockerArrivalProgress.acknowledged => ElevatedButton(
        onPressed: () => bloc.add(
          const DockerAssignmentActionEvent(
            DockerAssignmentAction.openDockSideInspection,
          ),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Open dock-side inspection'),
      ),
    };

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: double.infinity, height: 48, child: primary),
          const SizedBox(height: 8),
          _secondaryButton(
            label: 'Back to assigned work',
            onPressed: () => bloc.add(
              const DockerAssignmentActionEvent(
                DockerAssignmentAction.returnToAssignedWork,
              ),
            ),
          ),
        ],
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

  InputDecoration _fieldDecoration({Color? fillColor, Widget? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: fillColor ?? AppColors.white,
      suffixIcon: suffixIcon,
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

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 18);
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
