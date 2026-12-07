import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_Invoice_review_bloc.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_invoice_review_event.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_invoice_review_state.dart';

class FinanceInvoiceReviewScreens extends StatelessWidget {
  const FinanceInvoiceReviewScreens({super.key});

  static const List<_InvoiceReview> _invoices = [
    _InvoiceReview(
      invoiceNumber: 'INV-2026-1184',
      amount: '₹18,500',
      shipment: 'SHP-100245',
      carrier: 'Northline Logistics',
      date: '13 Nov 2026',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      trip: 'TND-20031',
      route: 'Greater Noida → Jaipur Hub',
      document: 'INV-2026-1184.pdf',
    ),
    _InvoiceReview(
      invoiceNumber: 'INV-2026-1186',
      amount: '₹16,200',
      shipment: 'SHP-100254',
      carrier: 'Northline Logistics',
      date: '13 Nov 2026',
      vehicle: 'UP 16 CT 5678',
      driver: 'Amit Sharma',
      trip: 'TND-20038',
      route: 'Greater Noida → Lucknow Hub',
      document: 'INV-2026-1186.pdf',
    ),
    _InvoiceReview(
      invoiceNumber: 'INV-2026-1187',
      amount: '₹21,000',
      shipment: 'SHP-100255',
      carrier: 'Northline Logistics',
      date: '13 Nov 2026',
      vehicle: 'RJ 14 GD 9012',
      driver: 'Suresh Yadav',
      trip: 'TND-20042',
      route: 'Jaipur → Ajmer Depot',
      document: 'INV-2026-1187.pdf',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FinanceInvoiceReviewBloc, FinanceInvoiceReviewState>(
      listener: (context, state) {
        if (state.message == 'DONE') {
          context.pop();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(
                  child: state.showDetail
                      ? _buildInvoiceDetail(state)
                      : _buildAssignedInvoices(context, state),
                ),
                state.showDetail
                    ? _buildDetailActions(context, state)
                    : _buildAssignedAction(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, FinanceInvoiceReviewState state) {
    return Container(
      height: 58,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (state.showDetail) {
                context.read<FinanceInvoiceReviewBloc>().add(
                  FinanceInvoiceReviewActionEvent(
                    FinanceInvoiceReviewAction.backToList,
                  ),
                );
              } else {
                context.pop();
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.navy,
              size: 18,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Finance invoice review', style: AppTypography.title),
                const SizedBox(height: 3),
                Text('VBL Finance', style: _secondaryText),
              ],
            ),
          ),
          /* IconButton(
            tooltip: 'Search',
            onPressed: () {},
            icon: const Icon(Icons.search, color: AppColors.navy, size: 23),
          ),*/
        ],
      ),
    );
  }

  Widget _buildAssignedInvoices(
    BuildContext context,
    FinanceInvoiceReviewState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Text(
            'Assigned invoice reviews',
            style: AppTypography.section.copyWith(
              color: AppColors.charcoal,
              fontSize: 22,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _invoices.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final invoice = _invoices[index];
              return InkWell(
                borderRadius: BorderRadius.circular(AppRadii.field),
                onTap: () => {
                  context.read<FinanceInvoiceReviewBloc>().add(
                  FinanceInvoiceReviewActionEvent(
                    FinanceInvoiceReviewAction.selectInvoice,
                    invoiceIndex: index,
                  ),
                ),
                  context.read<FinanceInvoiceReviewBloc>().add(
                    FinanceInvoiceReviewActionEvent(
                      FinanceInvoiceReviewAction.openInvoice,
                    ),
                  )
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(
                      color: state.selectedIndex == index
                          ? AppColors.primary
                          : AppColors.grey,
                      width: state.selectedIndex == index ? 1.4 : 0.8,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${invoice.invoiceNumber} · ${invoice.amount}',
                              style: AppTypography.label.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${invoice.shipment} · ${invoice.carrier}\n'
                              '${invoice.date} · Pending review',
                              style: _secondaryText,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.navy),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceDetail(FinanceInvoiceReviewState state) {
    final invoice = _invoices[state.selectedIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Text(
            'Finance invoice review',
            style: AppTypography.label.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${invoice.shipment} · Jaipur Hub',
                      style: _cardHeading,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${invoice.vehicle} · ${invoice.driver}\n'
                      '${invoice.trip} · ${invoice.route}',
                      style: _secondaryText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice / Transporter / source amounts',
                      style: _cardHeading,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${invoice.invoiceNumber} · ${invoice.carrier}\n'
                      '${invoice.date} · ${invoice.amount} · INR',
                      style: _secondaryText,
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Uploaded invoice image / PDF', style: _cardHeading),
                    const SizedBox(height: 10),
                    Text(
                      '${invoice.document} · PDF · 248 KB',
                      style: _secondaryText,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {},
                      style: _outlinedButtonStyle(),
                      child: const Text('View document'),
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('POD / billing eligibility', style: _cardHeading),
                    const SizedBox(height: 10),
                    Text(
                      'Delivery acknowledged · POD approved · POD transfer '
                      'acknowledged\nFinance decision submitted · '
                      'Acknowledgement pending',
                      style: _secondaryText,
                    ),
                  ],
                ),
              ),
              if (state.decision != null)
                _card(
                  child: Row(
                    children: [
                      Icon(
                        state.decision == 'Approved'
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text('Invoice ${state.decision}', style: _cardHeading),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedAction(BuildContext context) {
    return _bottomBar(
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () => context.read<FinanceInvoiceReviewBloc>().add(
            FinanceInvoiceReviewActionEvent(
              FinanceInvoiceReviewAction.openInvoice,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('View assigned invoice'),
        ),
      ),
    );
  }

  Widget _buildDetailActions(
    BuildContext context,
    FinanceInvoiceReviewState state,
  ) {
    if (state.decision != null) {
      return _bottomBar(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => context.read<FinanceInvoiceReviewBloc>().add(
              FinanceInvoiceReviewActionEvent(
                FinanceInvoiceReviewAction.refreshStatus,
              ),
            ),
            style: _outlinedButtonStyle(),
            child: const Text('Refresh status'),
          ),
        ),
      );
    }

    return _bottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () =>
                  _showDecisionDialog(context, state, approve: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                textStyle: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Approve invoice'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _showDecisionDialog(context, state, approve: false),
              icon: const Icon(Icons.cancel_outlined, size: 17),
              label: const Text('Reject invoice'),
              style: _outlinedButtonStyle(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDecisionDialog(
    BuildContext context,
    FinanceInvoiceReviewState state, {
    required bool approve,
  }) async {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.navy.withValues(alpha: 0.24),
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                approve ? Icons.lock_outline : Icons.warning_amber_outlined,
                color: AppColors.navy,
                size: 20,
              ),
              const SizedBox(height: 10),
              Text(
                approve ? 'Approve this invoice?' : 'Reject this invoice?',
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Source invoice reference • '
                '${_invoices[state.selectedIndex].shipment}',
                style: AppTypography.label,
              ),
              const SizedBox(height: 12),
              Text(
                'Confirm the Finance decision and remarks. '
                'Payment status remains separate.',
                style: _secondaryText,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: approve
                    ? ElevatedButton(
                        onPressed: () {
                          context.read<FinanceInvoiceReviewBloc>().add(
                            FinanceInvoiceReviewActionEvent(
                              FinanceInvoiceReviewAction.approveInvoice,
                            ),
                          );
                          Navigator.of(dialogContext).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text('Approve invoice'),
                      )
                    : OutlinedButton.icon(
                        onPressed: () {
                          context.read<FinanceInvoiceReviewBloc>().add(
                            FinanceInvoiceReviewActionEvent(
                              FinanceInvoiceReviewAction.rejectInvoice,
                            ),
                          );
                          Navigator.of(dialogContext).pop();
                        },
                        icon: const Icon(Icons.cancel_outlined, size: 17),
                        label: const Text('Reject invoice'),
                        style: _outlinedButtonStyle(),
                      ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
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

  Widget _bottomBar({required Widget child}) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: child,
    );
  }

  Container _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  TextStyle get _cardHeading => AppTypography.label.copyWith(
    color: AppColors.navy,
    fontWeight: FontWeight.w700,
  );

  TextStyle get _secondaryText => AppTypography.caption.copyWith(fontSize: 14);

  ButtonStyle _outlinedButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      side: const BorderSide(color: AppColors.navy, width: 1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _InvoiceReview {
  const _InvoiceReview({
    required this.invoiceNumber,
    required this.amount,
    required this.shipment,
    required this.carrier,
    required this.date,
    required this.vehicle,
    required this.driver,
    required this.trip,
    required this.route,
    required this.document,
  });

  final String invoiceNumber;
  final String amount;
  final String shipment;
  final String carrier;
  final String date;
  final String vehicle;
  final String driver;
  final String trip;
  final String route;
  final String document;
}
