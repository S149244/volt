import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_bloc.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_event.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_state.dart';

class IndentAssignedWorkScreens extends StatelessWidget {
  const IndentAssignedWorkScreens({
    super.key,
    this.showDetails = false,
    this.indentId,
    this.tenderId,
    this.shipmentId,
    this.origin,
    this.destination,
    this.cases,
    this.status,
  });

  final bool showDetails;
  final String? indentId;
  final String? tenderId;
  final String? shipmentId;
  final String? origin;
  final String? destination;
  final String? cases;
  final String? status;

  static const List<_AssignedIndent> _indents = [
    _AssignedIndent(
      indentId: 'IND-30042',
      tenderId: 'TND-20031',
      shipmentId: 'SHP-100245',
      origin: 'Greater Noida',
      destination: 'Jaipur Hub',
      cases: '120',
      status: 'Assigned · Placement required',
      finalAward: 'Confirmed by OTM',
    ),
    _AssignedIndent(
      indentId: 'IND-30043',
      tenderId: 'TND-20032',
      shipmentId: 'SHP-100246',
      origin: 'Greater Noida',
      destination: 'Agra Hub',
      cases: '96',
      status: 'Vehicle placed',
      finalAward: 'Confirmed by OTM',
    ),
    _AssignedIndent(
      indentId: 'IND-30044',
      tenderId: 'TND-20033',
      shipmentId: '',
      origin: 'Greater Noida',
      destination: 'Ajmer Hub',
      cases: '',
      status: 'Finance approved · Assignment pending',
      finalAward: 'Awaiting final assignment',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final subtitle = DemoUserSession.instance.activeRole == DemoRole.transporter
        ? 'Transporter · authorised carrier'
        : 'Transporter';

    return BlocConsumer<IndentAssignedWorkBloc, IndentAssignedWorkState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final indent = _indentFromArguments();
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, subtitle),
                if (!showDetails && state.showFilters)
                  _buildSearchFilter(context),
                Expanded(
                  child: showDetails
                      ? _buildAssignedWorkDetails(indent)
                      : _buildIndentList(context, state),
                ),
                showDetails
                    ? _buildDetailsFooter(context, indent)
                    : _buildListFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  _AssignedIndent _indentFromArguments() {
    return _AssignedIndent(
      indentId: indentId ?? 'IND-30042',
      tenderId: tenderId ?? 'TND-20031',
      shipmentId: shipmentId ?? 'SHP-100245',
      origin: origin ?? 'Greater Noida',
      destination: destination ?? 'Jaipur Hub',
      cases: cases ?? '120',
      status: status ?? 'Assigned · Placement required',
      finalAward: status == 'Finance approved · Assignment pending'
          ? 'Awaiting final assignment'
          : 'Confirmed by OTM',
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
                Text(
                  showDetails ? 'Accepted / assigned work' : 'Accepted Indents',
                  style: AppTypography.title,
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Search indents',
            onPressed: () => context.read<IndentAssignedWorkBloc>().add(
              IndentAssignedWorkActionEvent(
                IndentAssignedWorkAction.openFilters,
              ),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildSearchFilter(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: TextField(
        decoration: _inputDecoration(hintText: 'Search indents or shipments'),
        onChanged: (value) => context.read<IndentAssignedWorkBloc>().add(
          IndentAssignedWorkActionEvent(
            IndentAssignedWorkAction.selectFilter,
            filterName: 'shipment',
            filterValue: value,
          ),
        ),
        onSubmitted: (_) => context.read<IndentAssignedWorkBloc>().add(
          IndentAssignedWorkActionEvent(IndentAssignedWorkAction.applyFilters),
        ),
      ),
    );
  }

  Widget _buildIndentList(BuildContext context, IndentAssignedWorkState state) {
    final query = state.filtersApplied
        ? (state.shipment ?? '').trim().toLowerCase()
        : '';
    final visibleIndents = _indents.where((indent) {
      if (query.isEmpty) return true;
      return '${indent.indentId} ${indent.tenderId} ${indent.shipmentId} '
              '${indent.destination}'
          .toLowerCase()
          .contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Text(
            'Accepted Indents',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 26,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              for (final indent in visibleIndents) ...[
                _indentCard(context, indent),
                const SizedBox(height: 14),
              ],
              if (visibleIndents.isEmpty)
                _card(
                  child: Text(
                    'No accepted indents match your search.',
                    style: _bodyText,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _indentCard(BuildContext context, _AssignedIndent indent) {
    final hasShipment = indent.shipmentId.isNotEmpty;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${indent.indentId} · ${indent.tenderId}', style: _cardTitle),
          const SizedBox(height: 8),
          Text(
            hasShipment
                ? '${indent.shipmentId} · ${indent.origin} → '
                      '${indent.destination}\n'
                      '${indent.cases} cases · ${indent.status}'
                : '${indent.origin} → ${indent.destination}\n${indent.status}',
            style: _bodyText,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: hasShipment
                  ? () => _openDetails(context, indent)
                  : () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('This Spot Feature is Coming soon'),
                      ),
                    ),
              style: _outlinedButtonStyle(),
              child: Text(hasShipment ? 'View indent' : 'View award status'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedWorkDetails(_AssignedIndent indent) {
    final hasShipment = indent.shipmentId.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      children: [
        Text(
          'Accepted / assigned work',
          style: AppTypography.section.copyWith(
            color: AppColors.navy,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(indent.tenderId, style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                '${indent.origin} → ${indent.destination}',
                style: _mutedText,
              ),
              const SizedBox(height: 18),
              _detailField(
                'Tender / indent',
                '${indent.tenderId} · ${indent.indentId}',
              ),
              if (hasShipment) _detailField('Shipment ID', indent.shipmentId),
              if (hasShipment)
                _detailField(
                  'Carrier / load / equipment',
                  'Northline Logistics · ${indent.cases} cases\n'
                      '19-ft closed-body truck',
                ),
              _detailField(
                'Commercial status',
                indent.status.startsWith('Finance approved')
                    ? 'Finance approved'
                    : 'Accepted · Assigned',
              ),
              _detailField(
                'Final award / assignment',
                indent.finalAward,
                last: true,
              ),
            ],
          ),
        ),
        if (indent.finalAward == 'Confirmed by OTM')
          _readinessCard()
        else
          _statusCard(
            icon: Icons.schedule,
            title: 'Assignment pending',
            message: 'Final award / assignment confirmation is pending.',
          ),
      ],
    );
  }

  Widget _detailField(String label, String value, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _mutedText),
          const SizedBox(height: 6),
          Text(value, style: _bodyText),
        ],
      ),
    );
  }

  Widget _readinessCard() {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.teal,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ready for placement', style: _bodyText),
                const SizedBox(height: 10),
                Text(
                  'OTM has confirmed final award/assignment for this work.',
                  style: _mutedText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.navy, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                const SizedBox(height: 10),
                Text(message, style: _mutedText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsFooter(BuildContext context, _AssignedIndent indent) {
    return _footer(
      context,
      primaryLabel: 'Place vehicle',
      primaryEnabled: indent.finalAward == 'Confirmed by OTM',
      onPrimaryTap: () => context.push(
        Uri(
          path: '/VehiclePlacement',
          queryParameters: {
            'indentId': indent.indentId,
            'tenderId': indent.tenderId,
            'shipmentId': indent.shipmentId,
            'origin': indent.origin,
            'destination': indent.destination,
            'cases': indent.cases,
          },
        ).toString(),
      ),
      secondaryLabel: 'Back to accepted work',
    );
  }

  Widget _buildListFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton(
          onPressed: () => context.read<IndentAssignedWorkBloc>().add(
            IndentAssignedWorkActionEvent(
              IndentAssignedWorkAction.backToOverview,
            ),
          ),
          style: _outlinedButtonStyle(),
          child: const Text('Back'),
        ),
      ),
    );
  }

  Widget _footer(
    BuildContext context, {
    required String primaryLabel,
    required bool primaryEnabled,
    required VoidCallback onPrimaryTap,
    required String secondaryLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: primaryEnabled ? onPrimaryTap : null,
              style: _primaryButtonStyle(),
              child: Text(primaryLabel),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton(
              onPressed: () => context.read<IndentAssignedWorkBloc>().add(
                IndentAssignedWorkActionEvent(
                  IndentAssignedWorkAction.backToOverview,
                ),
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
              child: Text(secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
      disabledBackgroundColor: AppColors.primary,
      disabledForegroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);

  void _openDetails(BuildContext context, _AssignedIndent indent) {
    final uri = Uri(
      path: '/IndentAssignedWork',
      queryParameters: {
        'view': 'details',
        'indentId': indent.indentId,
        'tenderId': indent.tenderId,
        'shipmentId': indent.shipmentId,
        'origin': indent.origin,
        'destination': indent.destination,
        'cases': indent.cases,
        'status': indent.status,
      },
    );
    context.push(uri.toString());
  }
}

class _AssignedIndent {
  const _AssignedIndent({
    required this.indentId,
    required this.tenderId,
    required this.shipmentId,
    required this.origin,
    required this.destination,
    required this.cases,
    required this.status,
    required this.finalAward,
  });

  final String indentId;
  final String tenderId;
  final String shipmentId;
  final String origin;
  final String destination;
  final String cases;
  final String status;
  final String finalAward;
}
