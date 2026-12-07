import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_bloc.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_event.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_state.dart';

class FinancialStatusScreens extends StatelessWidget {
  const FinancialStatusScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FinancialStatusBloc, FinancialStatusState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: state.showFilters
                      ? _buildFilters(context, state)
                      : _buildOverview(state),
                ),
                if (state.showFilters)
                  _filterActions(context, state)
                else
                  _overviewActions(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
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
                Text('Finance overview', style: AppTypography.title),
                const SizedBox(height: 4),
                Text('VBL Finance', style: AppTypography.caption),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Search',
            onPressed: () {},
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildOverview(FinancialStatusState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Finance overview',
            style: AppTypography.section.copyWith(
              color: AppColors.navy,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _summaryCard('Completed shipments', '28 completed shipments'),
              _summaryCard('POD stages', '18 approved · 7 awaiting review'),
              _summaryCard(
                'Freight invoices',
                '7 pending · 18 approved · 2 rejected',
              ),
              _summaryCard(
                'Debit / credit notes',
                '3 debit notes · 2 credit notes received',
              ),
              if (state.sourceAggregatesLoading)
                _noticeCard(
                  title: 'Loading source aggregates',
                  message: 'Finance information is temporarily unavailable. Please refresh.',
                  icon: Icons.info_outline,
                )
              else
                _noticeCard(
                  title: 'Payment information unavailable',
                  message:
                      'No settlement state is inferred from invoice approval.',
                  icon: Icons.info_outline,
                ),
              if (state.filtersApplied)
                _summaryCard(
                  'Active filters',
                  '${state.plant} · ${state.transporter} · '
                      '${state.shipment} · ${state.date}',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, FinancialStatusState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Text(
            'Finance overview',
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
              _filterField(
                context,
                label: 'Plant',
                value: state.plant,
                values: const ['Greater Noida Plant', 'Jaipur Plant'],
              ),
              _filterField(
                context,
                label: 'Transporter',
                value: state.transporter,
                values: const ['Northline Logistics', 'VBL Transport'],
              ),
              _filterField(
                context,
                label: 'Shipment',
                value: state.shipment,
                values: const ['SHP-100245', 'SHP-100254', 'SHP-100255'],
              ),
              _filterField(
                context,
                label: 'Date',
                value: state.date,
                values: const ['13 Nov 2026', '12 Nov 2026', '11 Nov 2026'],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterField(
    BuildContext context, {
    required String label,
    required String? value,
    required List<String> values,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(label, style: AppTypography.label),
          ),
          DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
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
            hint: Text(
              'Select $label',
              style: AppTypography.label.copyWith(color: AppColors.slate),
            ),
            items: values
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item, style: AppTypography.label),
                  ),
                )
                .toList(),
            onChanged: (selected) {
              if (selected != null) {
                context.read<FinancialStatusBloc>().add(
                  FinancialStatusActionEvent(
                    FinancialStatusAction.selectFilter,
                    filterName: label,
                    filterValue: selected,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String detail) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _cardTitle),
          const SizedBox(height: 10),
          Text(detail, style: _bodyText),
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
                const SizedBox(height: 8),
                Text(message, style: _smallText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewActions(BuildContext context, FinancialStatusState state) {
    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => context.read<FinancialStatusBloc>().add(
                FinancialStatusActionEvent(FinancialStatusAction.refreshStatus),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Refresh dashboard'),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Updated 13 Nov 2026, 16:30 IST',
              style: AppTypography.caption.copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => context.read<FinancialStatusBloc>().add(
                FinancialStatusActionEvent(FinancialStatusAction.openFilters),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Filter records'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterActions(BuildContext context, FinancialStatusState state) {
    final bool canApply =
        state.plant != null &&
        state.transporter != null &&
        state.shipment != null &&
        state.date != null;

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: canApply
                  ? () => context.read<FinancialStatusBloc>().add(
                      FinancialStatusActionEvent(
                        FinancialStatusAction.applyFilters,
                      ),
                    )
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.mist,
                disabledForegroundColor: AppColors.slate,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                textStyle: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Apply filters'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => context.read<FinancialStatusBloc>().add(
                FinancialStatusActionEvent(
                  FinancialStatusAction.backToOverview,
                ),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Refresh dashboard'),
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
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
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
