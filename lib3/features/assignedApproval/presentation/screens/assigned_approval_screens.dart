import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_bloc.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_event.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_state.dart';

class AssignedApprovalScreens extends StatelessWidget {
  const AssignedApprovalScreens({super.key});

  @override
  Widget build(BuildContext context) => const AssignedApproval();
}

class AssignedApproval extends StatelessWidget {
  const AssignedApproval({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AssignedApprovalBloc, AssignedApprovalState>(
      listenWhen: (previous, current) =>
          previous.message != current.message ||
          (!previous.showEvidenceDialog && current.showEvidenceDialog) ||
          (previous.confirmationAction == null &&
              current.confirmationAction != null),
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
        if (state.showEvidenceDialog) _showEvidenceDialog(context);
        final action = state.confirmationAction;
        if (action != null) _showDecisionDialog(context, action);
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
                    AssignedApprovalPage.inbox => _buildInbox(context, state),
                    AssignedApprovalPage.detail => _buildRequest(
                      context,
                      state,
                    ),
                    AssignedApprovalPage.sourceStatus => _buildSourceStatus(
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

  Widget _buildHeader(BuildContext context, AssignedApprovalState state) {
    return Container(
      height: 88,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (state.page == AssignedApprovalPage.inbox) {
                context.pop();
              } else {
                context.read<AssignedApprovalBloc>().add(
                  const AssignedApprovalActionEvent(
                    AssignedApprovalAction.backToInbox,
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
                Text('Assigned approvals', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  'VBL / RJ Corp OTM Approver',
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

  Widget _buildInbox(BuildContext context, AssignedApprovalState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pageTitle('Only your assigned decisions'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              if (state.hasAssignedRequest) ...[
                _requestSummaryCard(),
                _evidenceCard(context),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.read<AssignedApprovalBloc>().add(
                      const AssignedApprovalActionEvent(
                        AssignedApprovalAction.openSourceStatus,
                      ),
                    ),
                    child: const Text('View source status'),
                  ),
                ),
              ] else
                _noticeCard(
                  title: 'No assigned approvals',
                  message: 'Only assigned approval requests appear here.',
                  icon: Icons.info_outline,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequest(BuildContext context, AssignedApprovalState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pageTitle('Only your assigned decisions'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _requestSummaryCard(),
              _evidenceCard(context),
              if (state.decisionStatus == AssignedDecisionStatus.none)
                _reasonField(context, state)
              else
                _decisionStatusCard(state.decisionStatus),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSourceStatus(AssignedApprovalState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pageTitle('Only your assigned decisions'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quantity mismatch / source status',
                      style: _cardTitle,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Shipping correction pending · Read-only status',
                      style: _smallText,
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

  Widget _pageTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Text(title, style: _sectionTitle),
    );
  }

  Widget _requestSummaryCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MOB-049 gate / dock deviation', style: _cardTitle),
          const SizedBox(height: 10),
          Text(
            'OTM-assigned request · SHP-100245 · actual requester/role, affected check, reason and source status',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _evidenceCard(BuildContext context) {
    return _card(
      outlined: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Authorised request evidence', style: _bodyText),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('View only the actual source attachment.', style: _smallText),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => context.read<AssignedApprovalBloc>().add(
                const AssignedApprovalActionEvent(
                  AssignedApprovalAction.viewEvidence,
                ),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('View evidence'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reasonField(BuildContext context, AssignedApprovalState state) {
    final showError =
        state.showReasonError && state.approverReason.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Approver comments / reason', style: AppTypography.caption),
          const SizedBox(height: 6),
          TextFormField(
            key: const ValueKey('assigned-approval-reason'),
            initialValue: state.approverReason,
            minLines: 3,
            maxLines: 3,
            onChanged: (value) => context.read<AssignedApprovalBloc>().add(
              AssignedApprovalActionEvent(
                AssignedApprovalAction.updateReason,
                value: value,
              ),
            ),
            style: _bodyText,
            decoration: _fieldDecoration(
              hintText: showError
                  ? 'Enter required reason'
                  : 'Add decision remarks',
              suffixIcon: showError
                  ? const Icon(
                      Icons.warning_amber_outlined,
                      color: AppColors.navy,
                    )
                  : null,
              hasError: showError,
            ),
          ),
          if (showError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Mandatory according to the assigned workflow.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.navy,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _decisionStatusCard(AssignedDecisionStatus status) {
    final isAcknowledged = status == AssignedDecisionStatus.acknowledged;
    return _noticeCard(
      title: isAcknowledged
          ? 'Decision acknowledged'
          : 'Decision awaiting acknowledgement',
      message:
          'The affected activity stays blocked until clearance is confirmed.',
      icon: Icons.info_outline,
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
                const SizedBox(height: 8),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, AssignedApprovalState state) {
    final bloc = context.read<AssignedApprovalBloc>();
    if (state.page == AssignedApprovalPage.sourceStatus) {
      return _bottomBar(
        child: _actionButton(
          label: 'Refresh source status',
          isLoading: state.isLoading,
          onPressed: state.isLoading
              ? null
              : () => bloc.add(
                  const AssignedApprovalActionEvent(
                    AssignedApprovalAction.refreshSourceStatus,
                  ),
                ),
          outlined: true,
        ),
      );
    }

    if (state.page == AssignedApprovalPage.inbox) {
      return _bottomBar(
        child: _actionButton(
          label: state.hasAssignedRequest
              ? 'View assigned request'
              : 'Refresh inbox',
          isLoading: state.isLoading,
          onPressed: state.isLoading
              ? null
              : () => bloc.add(
                  AssignedApprovalActionEvent(
                    state.hasAssignedRequest
                        ? AssignedApprovalAction.openRequest
                        : AssignedApprovalAction.refreshInbox,
                  ),
                ),
          outlined: !state.hasAssignedRequest,
        ),
      );
    }

    if (state.decisionStatus != AssignedDecisionStatus.none) {
      return _bottomBar(
        child: _actionButton(
          label: 'Refresh status',
          isLoading: state.isLoading,
          onPressed: state.isLoading
              ? null
              : () => bloc.add(
                  const AssignedApprovalActionEvent(
                    AssignedApprovalAction.refreshStatus,
                  ),
                ),
          outlined: true,
        ),
      );
    }

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!state.canChooseDecision && !state.isLoading)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: null,
                style: _primaryButtonStyle(),
                icon: const Icon(Icons.lock_outline, size: 18),
                label: const Text('Approve request'),
              ),
            )
          else
            _actionButton(
              label: 'Approve request',
              onPressed: state.canChooseDecision
                  ? () => bloc.add(
                      const AssignedApprovalActionEvent(
                        AssignedApprovalAction.requestApprove,
                      ),
                    )
                  : null,
              isLoading: state.isLoading,
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: state.canChooseDecision
                  ? () => bloc.add(
                      const AssignedApprovalActionEvent(
                        AssignedApprovalAction.requestReject,
                      ),
                    )
                  : null,
              style: _outlinedButtonStyle(),
              icon: Icon(
                state.canChooseDecision
                    ? Icons.cancel_outlined
                    : Icons.lock_outline,
                size: 18,
              ),
              label: const Text('Reject request'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    bool outlined = false,
  }) {
    final child = isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: _outlinedButtonStyle(),
              child: child,
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: _primaryButtonStyle(),
              child: child,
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

  InputDecoration _fieldDecoration({
    String? hintText,
    Widget? suffixIcon,
    bool hasError = false,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      hintText: hintText,
      hintStyle: AppTypography.label.copyWith(color: AppColors.slate),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: BorderSide(
          color: hasError ? AppColors.navy : AppColors.grey,
          width: hasError ? 1.5 : 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: BorderSide(
          color: hasError ? AppColors.navy : AppColors.primary,
          width: hasError ? 1.5 : 1,
        ),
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

  void _showEvidenceDialog(BuildContext context) {
    final bloc = context.read<AssignedApprovalBloc>();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Authorised request evidence'),
        content: const Text(
          'No source attachment is linked to this demo request. Review the authoritative source record before deciding.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              bloc.add(
                const AssignedApprovalActionEvent(
                  AssignedApprovalAction.dismissEvidence,
                ),
              );
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDecisionDialog(
    BuildContext context,
    AssignedDecisionAction action,
  ) {
    final bloc = context.read<AssignedApprovalBloc>();
    final isApproval = action == AssignedDecisionAction.approve;
    final title = isApproval
        ? 'Approve this assigned deviation?'
        : 'Reject this assigned deviation?';
    final actionLabel = isApproval ? 'Approve request' : 'Reject request';
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                isApproval ? Icons.lock_outline : Icons.warning_amber_outlined,
                color: AppColors.navy,
                size: 22,
              ),
              const SizedBox(height: 12),
              Text(title, style: _cardTitle),
              const SizedBox(height: 10),
              Text(
                'Authorised source record / selected item',
                style: _bodyText,
              ),
              const SizedBox(height: 8),
              Text(
                'Submit only the assigned/supported action and required reason. Display the authoritative outcome, not an assumed local success.',
                style: _smallText,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    bloc.add(
                      const AssignedApprovalActionEvent(
                        AssignedApprovalAction.confirmDecision,
                      ),
                    );
                  },
                  style: _primaryButtonStyle(),
                  child: Text(actionLabel),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    bloc.add(
                      const AssignedApprovalActionEvent(
                        AssignedApprovalAction.cancelDecision,
                      ),
                    );
                  },
                  style: _outlinedButtonStyle(),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
