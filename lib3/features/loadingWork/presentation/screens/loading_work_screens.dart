import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_bloc.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_event.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_state.dart';

class LoadingWorkScreens extends StatelessWidget {
  const LoadingWorkScreens({super.key});

  static const _varianceReasons = <String>[
    'Damaged cases not loaded',
    'Short loaded',
    'Other authorised reason',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoadingWorkBloc, LoadingWorkState>(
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
                        LoadingWorkPage.record => _buildRecord(context, state),
                        LoadingWorkPage.materials => _buildMaterials(
                          context,
                          state,
                        ),
                        LoadingWorkPage.materialReview => _buildMaterialReview(
                          context,
                          state,
                        ),
                        LoadingWorkPage.editMaterial => _buildEditMaterial(
                          context,
                          state,
                        ),
                        LoadingWorkPage.worklist => _buildWorklist(context),
                        LoadingWorkPage.completionReview =>
                          _buildCompletionReview(state),
                      },
                    ),
                    _footer(context, state),
                  ],
                ),
                if (state.isStartConfirmationVisible)
                  _startConfirmation(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, LoadingWorkState state) {
    final title = state.page == LoadingWorkPage.worklist
        ? 'Loading Activity'
        : 'Loading work';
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
                case LoadingWorkPage.record:
                  context.pop();
                case LoadingWorkPage.materials:
                  context.read<LoadingWorkBloc>().add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.backToRecord,
                    ),
                  );
                case LoadingWorkPage.materialReview:
                  context.read<LoadingWorkBloc>().add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.backToMaterialList,
                    ),
                  );
                case LoadingWorkPage.editMaterial:
                  context.read<LoadingWorkBloc>().add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.backToMaterialReview,
                    ),
                  );
                case LoadingWorkPage.worklist:
                  context.read<LoadingWorkBloc>().add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.backToRecord,
                    ),
                  );
                case LoadingWorkPage.completionReview:
                  context.read<LoadingWorkBloc>().add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.backToRecord,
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
                  state.page == LoadingWorkPage.worklist
                      ? 'Checker'
                      : 'Checker • Greater Noida',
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

  Widget _buildRecord(BuildContext context, LoadingWorkState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Record the loading activity', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(state),
        _dockCard(state),
        _loadingStatusCard(state),
        if (state.loadingStartStatus == LoadingStartStatus.pending)
          _noticeCard(
            title: 'Loading Start is pending',
            message: 'Do not record completion before the required earlier milestone is accepted.',
            icon: Icons.info_outline,
          ),
        if (state.lineDecision == LoadingLineDecision.pending)
          _noticeCard(
            title: 'Configured OTM decision pending',
            message: 'Saved quantity and reason are retained. Refresh reads this line’s stored OTM decision; it cannot create an approval.',
            icon: Icons.info_outline,
          ),
        if (state.lineDecision == LoadingLineDecision.rejected)
          _noticeCard(
            title: 'Returned OTM decision',
            message:
                'Batch ${state.batchNumber} · Planned ${state.plannedCases} · '
                'Actual ${state.actualCases ?? '—'} · '
                'Variance ${state.actualQuantityValid ? (state.actualCases! - state.plannedCases).abs() : '—'} cases',
            icon: Icons.warning_amber_outlined,
          ),
        if (state.lineDecision == LoadingLineDecision.accepted)
          _noticeCard(
            title: 'OTM quantity validation accepted',
            message: 'The saved material and batch line has an accepted OTM decision.',
            icon: Icons.check_circle_outline,
          ),
        if (state.shouldShowMaterialLine) ...[
          _materialSummaryCard(state),
          if (state.lineDecision == LoadingLineDecision.pending)
            _textAction(
              label: 'Edit batch ${state.batchNumber}',
              onPressed: () => context.read<LoadingWorkBloc>().add(
                const LoadingWorkActionEvent(
                  LoadingWorkAction.openMaterialEditor,
                ),
              ),
            )
          else if (state.lineDecision == LoadingLineDecision.rejected)
            _textAction(
              label: 'Correct rejected line',
              onPressed: () => context.read<LoadingWorkBloc>().add(
                const LoadingWorkActionEvent(
                  LoadingWorkAction.correctRejectedLine,
                ),
              ),
            )
          else
            _textAction(
              label: 'Review materials / batches',
              onPressed: () => context.read<LoadingWorkBloc>().add(
                const LoadingWorkActionEvent(LoadingWorkAction.openMaterials),
              ),
            ),
        ],
        if (state.completionStatus == LoadingCompletionStatus.pending)
          _noticeCard(
            title: 'Loading Completed is pending',
            message: 'The completion event was sent. Refresh status for the authoritative acknowledgement.',
            icon: Icons.info_outline,
          ),
      ],
    );
  }

  Widget _buildMaterials(BuildContext context, LoadingWorkState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Review materials / batches', style: _sectionTitle),
        const SizedBox(height: 12),
        _shipmentCard(state),
        _materialSummaryCard(state),
        _outlinedAction(
          label: 'Review ${state.materialCode} · ${state.batchNumber}',
          onPressed: () => context.read<LoadingWorkBloc>().add(
            const LoadingWorkActionEvent(LoadingWorkAction.openMaterialReview),
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialReview(BuildContext context, LoadingWorkState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Review selected material / batch', style: _sectionTitle),
        const SizedBox(height: 12),
        _materialIdentityCard(state),
        Text('Batch ${state.batchNumber}', style: _smallText),
        const SizedBox(height: 8),
        Text(
          'Planned ${state.plannedCases} · Actual ${state.actualCases ?? '—'} · '
          'Variance ${state.actualQuantityValid ? state.actualCases! - state.plannedCases : '—'} cases',
          style: _smallText,
        ),
        const SizedBox(height: 8),
        Text(
          'Every material and batch uses the same actual-quantity and variance-reason editor. There is no forced manifest restoration.',
          style: _smallText,
        ),
      ],
    );
  }

  Widget _buildEditMaterial(BuildContext context, LoadingWorkState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Edit material / batch', style: _sectionTitle),
        const SizedBox(height: 12),
        _materialIdentityCard(state),
        Text('Batch ${state.batchNumber}', style: _smallText),
        Text('Planned ${state.plannedCases} cases', style: _smallText),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Actual quantity (cases)', style: _cardTitle),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${state.plannedCases}', style: _smallText),
                  Text(
                    state.actualQuantityDraft,
                    style: AppTypography.title.copyWith(color: AppColors.navy),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _outlinedAction(
                      label: '-1 case',
                      onPressed: () => context.read<LoadingWorkBloc>().add(
                        const LoadingWorkActionEvent(
                          LoadingWorkAction.adjustActualQuantity,
                          delta: -1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _outlinedAction(
                      label: '+1 case',
                      onPressed: () => context.read<LoadingWorkBloc>().add(
                        const LoadingWorkActionEvent(
                          LoadingWorkAction.adjustActualQuantity,
                          delta: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!state.actualQuantityValid) ...[
                const SizedBox(height: 10),
                Text(
                  'Enter a whole number of zero or more cases.',
                  style: AppTypography.caption.copyWith(
                    color: const Color(0xFFB42318),
                  ),
                ),
              ],
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Variance reason', style: _cardTitle),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: state.varianceReason.isEmpty
                    ? null
                    : state.varianceReason,
                isExpanded: true,
                decoration: _fieldDecoration(),
                hint: Text(
                  'Select a variance reason',
                  style: AppTypography.label.copyWith(color: AppColors.slate),
                ),
                items: _varianceReasons
                    .map(
                      (reason) => DropdownMenuItem<String>(
                        value: reason,
                        child: Text(reason, style: AppTypography.label),
                      ),
                    )
                    .toList(),
                onChanged: (reason) {
                  if (reason != null) {
                    context.read<LoadingWorkBloc>().add(
                      LoadingWorkActionEvent(
                        LoadingWorkAction.selectVarianceReason,
                        value: reason,
                      ),
                    );
                  }
                },
              ),
              if (state.varianceReason.isNotEmpty) ...[
                const SizedBox(height: 12),
                _outlinedAction(label: state.varianceReason, onPressed: () {}),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorklist(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Loading Activity', style: _sectionTitle),
        const SizedBox(height: 12),
        _worklistCard(
          shipmentId: 'SHP-100245 · Dock 06',
          truck: 'HR 55 AB 1234 · 120 planned cases',
          detail: 'Inspection accepted · Acknowledged 09:20 IST',
          action: 'Open loading',
          onPressed: () => context.read<LoadingWorkBloc>().add(
            const LoadingWorkActionEvent(
              LoadingWorkAction.selectShipment,
              value: 'SHP-100245',
            ),
          ),
        ),
        _worklistCard(
          shipmentId: 'SHP-100246 · Dock 02',
          truck: 'HR 38 CD 7890 · 96 planned cases',
          detail: '3 batches · 2 materials · Started 09:30 IST',
          action: 'Continue loading',
          onPressed: () => context.read<LoadingWorkBloc>().add(
            const LoadingWorkActionEvent(
              LoadingWorkAction.selectShipment,
              value: 'SHP-100246',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Eligibility is checked independently for each shipment and final dock. Returning here never resets entered quantities or reasons. SHP-100246 retains its separate 96-case sample manifest.',
          style: _smallText,
        ),
      ],
    );
  }

  Widget _buildCompletionReview(LoadingWorkState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        Text('Confirm loading is physically finished', style: _sectionTitle),
        const SizedBox(height: 12),
        _noticeCard(
          title: 'Review before completion',
          message: 'Send one Loading Completed event only after acknowledged Loading Start and every mandatory quantity, reason and OTM validation is valid.',
          icon: Icons.info_outline,
        ),
        _shipmentCard(state),
        _dockCard(state),
        _loadingStatusCard(state),
        _materialSummaryCard(state),
      ],
    );
  }

  Widget _shipmentCard(LoadingWorkState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.shipmentId, style: _cardTitle),
          const SizedBox(height: 8),
          Text('${state.truckNumber} · ${state.driverName}', style: _smallText),
          Text('${state.origin} → ${state.destination}', style: _smallText),
        ],
      ),
    );
  }

  Widget _dockCard(LoadingWorkState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Accepted final dock / Checker', style: _cardTitle),
          const SizedBox(height: 8),
          Text(
            'Final dock: ${state.dockNumber} · Greater Noida Plant\n'
            'Checker: ${state.checkerName} · Arrival ${state.arrivalTime}',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _loadingStatusCard(LoadingWorkState state) {
    final detail = switch (state.loadingStartStatus) {
      LoadingStartStatus.notStarted => 'Loading Start not yet acknowledged',
      LoadingStartStatus.submitting => 'Submitting Loading Start',
      LoadingStartStatus.pending => 'Loading Start is pending',
      LoadingStartStatus.acknowledged =>
        'Loading Start acknowledged · 09:20 IST',
    };
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Loading status', style: _cardTitle),
          const SizedBox(height: 10),
          Text(
            state.completionStatus == LoadingCompletionStatus.acknowledged
                ? 'Loading Completed acknowledged'
                : detail,
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _materialSummaryCard(LoadingWorkState state) {
    final variance = state.actualQuantityValid
        ? state.actualCases! - state.plannedCases
        : null;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${state.materialCode} · ${state.materialName}',
            style: _cardTitle,
          ),
          const SizedBox(height: 8),
          Text(
            'Batch ${state.batchNumber}\n'
            'Planned ${state.plannedCases} · Actual ${state.actualCases ?? '—'}'
            '${variance == null ? '' : ' · Variance $variance cases'}\n'
            'Reason: ${state.varianceReason.isEmpty ? 'not required' : state.varianceReason}',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _materialIdentityCard(LoadingWorkState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${state.materialCode} · ${state.batchNumber}',
            style: _cardTitle,
          ),
          const SizedBox(height: 8),
          Text('${state.shipmentId} · ${state.dockNumber}', style: _smallText),
          Text('Planned ${state.plannedCases} cases', style: _smallText),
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

  Widget _worklistCard({
    required String shipmentId,
    required String truck,
    required String detail,
    required String action,
    required VoidCallback onPressed,
  }) {
    return _card(
      outlined: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shipmentId, style: _cardTitle),
          const SizedBox(height: 8),
          Text(truck, style: _smallText),
          Text(detail, style: _smallText),
          const SizedBox(height: 10),
          _outlinedAction(label: action, onPressed: onPressed),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, LoadingWorkState state) {
    final bloc = context.read<LoadingWorkBloc>();
    switch (state.page) {
      case LoadingWorkPage.record:
        return _recordFooter(context, state);
      case LoadingWorkPage.materials:
        return _bottomBar(
          child: _secondaryButton(
            label: 'Loading worklist - keep draft',
            onPressed: () => bloc.add(
              const LoadingWorkActionEvent(LoadingWorkAction.keepDraft),
            ),
          ),
        );
      case LoadingWorkPage.materialReview:
        return _bottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => bloc.add(
                    const LoadingWorkActionEvent(
                      LoadingWorkAction.openMaterialEditor,
                    ),
                  ),
                  style: _primaryButtonStyle(),
                  child: const Text('Edit selected line'),
                ),
              ),
              const SizedBox(height: 8),
              _secondaryButton(
                label: 'Loading worklist - keep draft',
                onPressed: () => bloc.add(
                  const LoadingWorkActionEvent(LoadingWorkAction.keepDraft),
                ),
              ),
            ],
          ),
        );
      case LoadingWorkPage.editMaterial:
        return _bottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: state.canSaveLine
                      ? () => bloc.add(
                          const LoadingWorkActionEvent(
                            LoadingWorkAction.validateAndSaveLine,
                          ),
                        )
                      : null,
                  style: _primaryButtonStyle(),
                  child: state.isLoading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Validate and save line'),
                ),
              ),
              const SizedBox(height: 8),
              _secondaryButton(
                label: 'Loading worklist - keep draft',
                onPressed: () => bloc.add(
                  const LoadingWorkActionEvent(LoadingWorkAction.keepDraft),
                ),
              ),
            ],
          ),
        );
      case LoadingWorkPage.worklist:
        return _bottomBar(
          child: _secondaryButton(
            label: 'Back',
            onPressed: () => bloc.add(
              const LoadingWorkActionEvent(LoadingWorkAction.backToRecord),
            ),
          ),
        );
      case LoadingWorkPage.completionReview:
        return _bottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: state.canCompleteLoading
                      ? () => bloc.add(
                          const LoadingWorkActionEvent(
                            LoadingWorkAction.confirmLoadingCompleted,
                          ),
                        )
                      : null,
                  style: _primaryButtonStyle(),
                  child: const Text('Confirm Loading Completed'),
                ),
              ),
              const SizedBox(height: 8),
              _secondaryButton(
                label: 'Back to review',
                onPressed: () => bloc.add(
                  const LoadingWorkActionEvent(LoadingWorkAction.backToRecord),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _recordFooter(BuildContext context, LoadingWorkState state) {
    final bloc = context.read<LoadingWorkBloc>();
    final Widget primary;
    final String? secondaryLabel;
    final VoidCallback? secondaryAction;
    final bool showLockedCompletion;

    if (state.loadingStartStatus == LoadingStartStatus.submitting) {
      primary = ElevatedButton(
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
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.completionStatus == LoadingCompletionStatus.submitting) {
      primary = ElevatedButton(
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
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.completionStatus == LoadingCompletionStatus.pending) {
      primary = OutlinedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const LoadingWorkActionEvent(LoadingWorkAction.refreshStatus),
              ),
        style: _outlinedButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh status'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.completionStatus == LoadingCompletionStatus.rejected) {
      primary = ElevatedButton(
        onPressed: () => bloc.add(
          const LoadingWorkActionEvent(LoadingWorkAction.retryLoadingCompleted),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Retry same completion'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.completionStatus == LoadingCompletionStatus.acknowledged) {
      primary = _outlinedAction(
        label: 'Loading worklist - keep draft',
        onPressed: () =>
            bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft)),
      );
      secondaryLabel = null;
      secondaryAction = null;
      showLockedCompletion = false;
    } else if (state.lineDecision == LoadingLineDecision.pending) {
      primary = OutlinedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const LoadingWorkActionEvent(
                  LoadingWorkAction.refreshOtmValidation,
                ),
              ),
        style: _outlinedButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh OTM validation'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.lineDecision == LoadingLineDecision.rejected) {
      primary = ElevatedButton(
        onPressed: () => bloc.add(
          const LoadingWorkActionEvent(LoadingWorkAction.correctRejectedLine),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Correct rejected line'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.canCompleteLoading) {
      primary = ElevatedButton(
        onPressed: () => bloc.add(
          const LoadingWorkActionEvent(LoadingWorkAction.reviewAndComplete),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Review and complete loading'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.loadingStartStatus == LoadingStartStatus.pending) {
      primary = OutlinedButton(
        onPressed: state.isLoading
            ? null
            : () => bloc.add(
                const LoadingWorkActionEvent(LoadingWorkAction.refreshStatus),
              ),
        style: _outlinedButtonStyle(),
        child: state.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Refresh status'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = false;
    } else if (state.loadingStartStatus == LoadingStartStatus.acknowledged) {
      primary = ElevatedButton(
        onPressed: () => bloc.add(
          const LoadingWorkActionEvent(LoadingWorkAction.openMaterials),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Review materials / batches'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = true;
    } else {
      primary = ElevatedButton(
        onPressed: () => bloc.add(
          const LoadingWorkActionEvent(LoadingWorkAction.recordLoadingStart),
        ),
        style: _primaryButtonStyle(),
        child: const Text('Loading Start'),
      );
      secondaryLabel = 'Loading worklist - keep draft';
      secondaryAction = () =>
          bloc.add(const LoadingWorkActionEvent(LoadingWorkAction.keepDraft));
      showLockedCompletion = true;
    }

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: double.infinity, height: 48, child: primary),
          if (showLockedCompletion) ...[
            const SizedBox(height: 8),
            _disabledCompletionButton(),
          ],
          if (showLockedCompletion) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                state.loadingStartStatus == LoadingStartStatus.acknowledged
                    ? 'Loading completion is blocked until every line has a valid OTM decision.'
                    : 'Loading completion is blocked until Loading Start is accepted.',
                style: AppTypography.caption.copyWith(fontSize: 11),
              ),
            ),
          ],
          if (secondaryLabel != null && secondaryAction != null) ...[
            const SizedBox(height: 8),
            _secondaryButton(label: secondaryLabel, onPressed: secondaryAction),
          ],
        ],
      ),
    );
  }

  Widget _disabledCompletionButton() {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton(
        onPressed: null,
        style: _outlinedButtonStyle(),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 18),
            SizedBox(width: 8),
            Flexible(
              child: Text('Loading Completed', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _startConfirmation(BuildContext context, LoadingWorkState state) {
    final bloc = context.read<LoadingWorkBloc>();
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
                Text('Record Loading Start?', style: _cardTitle),
                const SizedBox(height: 10),
                Text(
                  '${state.shipmentId} • ${state.truckNumber}',
                  style: _smallText,
                ),
                const SizedBox(height: 8),
                Text(
                  'Record the start event before loading completion. Submitted events wait for the required acknowledgement.',
                  style: _smallText,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => bloc.add(
                      const LoadingWorkActionEvent(
                        LoadingWorkAction.confirmLoadingStart,
                      ),
                    ),
                    style: _primaryButtonStyle(),
                    child: const Text('Loading Start'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => bloc.add(
                      const LoadingWorkActionEvent(
                        LoadingWorkAction.cancelLoadingStart,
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

  Widget _outlinedAction({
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

  Widget _textAction({required String label, required VoidCallback onPressed}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: AppColors.navy),
        child: Text(label),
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

  InputDecoration _fieldDecoration() {
    return InputDecoration(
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
