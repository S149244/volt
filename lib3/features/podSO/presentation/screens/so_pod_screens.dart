import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_bloc.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_event.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_state.dart';

class SoPodScreens extends StatelessWidget {
  const SoPodScreens({
    super.key,
    this.shipmentId,
    this.hub,
    this.vehicle,
    this.driver,
    this.origin,
    this.receiver,
    this.receiverPhone,
    this.submission,
    this.version,
    this.shipped,
    this.received,
    this.affected,
    this.discrepancy,
  });

  final String? shipmentId;
  final String? hub;
  final String? vehicle;
  final String? driver;
  final String? origin;
  final String? receiver;
  final String? receiverPhone;
  final String? submission;
  final String? version;
  final String? shipped;
  final String? received;
  final String? affected;
  final String? discrepancy;

  @override
  Widget build(BuildContext context) {
    final role = DemoUserSession.instance.activeRole;
    final subtitle = role == DemoRole.distributor
        ? 'Distributor'
        : 'Transporter';
    final title = role == DemoRole.distributor
        ? 'Distributor POD'
        : 'Transporter POD';

    return BlocConsumer<SoPodBloc, SoPodState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final displayShipment = state.shipment ?? shipmentId ?? 'SHP-100245';

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, title, subtitle),
                if (state.showFilters) _buildSearchFilter(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    children: [
                      Text('SO POD details', style: _sectionTitle),
                      const SizedBox(height: 14),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$displayShipment · ${hub ?? 'Jaipur Hub'}',
                              style: _cardTitle,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '${vehicle ?? 'HR 55 AB 1234'} · assigned Driver '
                              '${driver ?? 'Rakesh Kumar'}\n'
                              '${origin ?? 'Greater Noida'} → '
                              '${hub ?? 'Jaipur Hub'}',
                              style: _mutedText,
                            ),
                          ],
                        ),
                      ),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Submitter / version', style: _cardTitle),
                            const SizedBox(height: 14),
                            Text(
                              '${submission ?? 'Distributor-submitted SO POD'}'
                              ' · Version ${version ?? '2'}',
                              style: _mutedText,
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
                            Row(
                              children: [
                                _quantity('Shipped', shipped ?? '120'),
                                _quantity('Received', received ?? '116'),
                                _quantity('Affected', affected ?? '4'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              discrepancy ??
                                  'Shortage · 4 cases missing at delivery',
                              style: _smallText,
                            ),
                          ],
                        ),
                      ),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Receiver / discrepancy details',
                              style: _cardTitle,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Receiver: ${receiver ?? 'Neeraj Sharma'} · '
                              '${receiverPhone ?? '+91 •••••• 4821'}\n'
                              '${discrepancy ?? 'Shortage · 4 cases'} · '
                              'Outer cases missing',
                              style: _mutedText,
                            ),
                          ],
                        ),
                      ),
                      _card(
                        outlined: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Authorised receiver signature',
                              style: _bodyText,
                            ),
                            const SizedBox(height: 12),
                            _evidencePreview(
                              icon: Icons.lock_outline,
                              label: 'Authorised signature preview',
                            ),
                          ],
                        ),
                      ),
                      _card(
                        outlined: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  color: AppColors.navy,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text('POD evidence', style: _bodyText),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Add a clear photo if needed.',
                              style: _mutedText,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {},
                              style: _outlinedButtonStyle(),
                              child: const Text('View evidence'),
                            ),
                          ],
                        ),
                      ),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (role != DemoRole.distributor) ...[
                              Text(
                                'Decision reason / comments',
                                style: _smallText,
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                minLines: 3,
                                maxLines: 4,
                                decoration: _inputDecoration(
                                  hintText: 'Add remarks for this decision',
                                ),
                              ),
                            ],
                            if (role != DemoRole.distributor)
                              const SizedBox(height: 16),
                            Text('Rejection reason', style: _smallText),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue:
                                  'Quantity differs from delivery record',
                              decoration: _inputDecoration(),
                              items: const [
                                DropdownMenuItem(
                                  value:
                                      'Quantity differs from delivery record',
                                  child: Text(
                                    'Quantity differs from delivery record',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'Evidence is unclear',
                                  child: Text('Evidence is unclear'),
                                ),
                                DropdownMenuItem(
                                  value: 'Other',
                                  child: Text('Other'),
                                ),
                              ],
                              onChanged: (_) {},
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildActions(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, String title, String subtitle) {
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
                Text(title, style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          IconButton(
            tooltip: 'POD search filters',
            onPressed: () => context.read<SoPodBloc>().add(
              SoPodActionEvent(SoPodAction.openFilters),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilter(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: _inputDecoration(hintText: 'Search shipment'),
              onChanged: (value) => context.read<SoPodBloc>().add(
                SoPodActionEvent(
                  SoPodAction.selectFilter,
                  filterName: 'shipment',
                  filterValue: value,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => context.read<SoPodBloc>().add(
              SoPodActionEvent(SoPodAction.applyFilters),
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, SoPodState state) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: state.isLoading
                  ? null
                  : () => _showDecisionDialog(
                      context,
                      title: 'Approve Distributor-submitted POD?',
                      description: 'Source POD reference / submitted version',
                      confirmLabel: 'Approve POD',
                      icon: Icons.lock_outline,
                    ),
              style: _primaryButtonStyle(),
              child: const Text('Approve POD'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: state.isLoading
                  ? null
                  : () => _showDecisionDialog(
                      context,
                      title: 'Reject this POD version?',
                      description: 'Source POD reference / submitted version',
                      confirmLabel: 'Reject POD',
                      icon: Icons.warning_amber_outlined,
                      isRejection: true,
                    ),
              style: _outlinedButtonStyle(),
              icon: const Icon(Icons.cancel_outlined, size: 22),
              label: const Text('Reject POD'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: () => context.read<SoPodBloc>().add(
                SoPodActionEvent(SoPodAction.backToOverview),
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
              child: const Text('Back to POD list'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDecisionDialog(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    required IconData icon,
    bool isRejection = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, color: AppColors.navy, size: 24),
            const SizedBox(height: 14),
            Text(title, style: _cardTitle),
            const SizedBox(height: 14),
            Text('$description / stop', style: _bodyText),
            const SizedBox(height: 12),
            Text(
              'Submit this decision? Confirmation will appear after it is received.',
              style: _mutedText,
            ),
            const SizedBox(height: 16),
            if (isRejection)
              OutlinedButton.icon(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: _outlinedButtonStyle(),
                icon: const Icon(Icons.cancel_outlined, size: 22),
                label: Text(confirmLabel),
              )
            else
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: _primaryButtonStyle(),
                child: Text(confirmLabel),
              ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: _outlinedButtonStyle(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      context.pop();
    }
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey, width: 1) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  Widget _evidencePreview({required IconData icon, required String label}) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mist,
        border: Border.all(color: AppColors.grey, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.navy, size: 22),
          const SizedBox(height: 10),
          Text(label, style: _bodyText),
        ],
      ),
    );
  }

  Widget _quantity(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _smallText),
          const SizedBox(height: 10),
          Text(value, style: AppTypography.label),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: _mutedText,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.all(12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
    );
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 20);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 15);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);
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

  ButtonStyle _primaryButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
