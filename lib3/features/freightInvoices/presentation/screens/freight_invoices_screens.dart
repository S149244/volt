import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_bloc.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_event.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_state.dart';

class FreightInvoicesScreens extends StatelessWidget {
  const FreightInvoicesScreens({super.key});

  static const List<_Invoice> _invoices = [
    _Invoice(
      id: 'INV-2026-1184',
      amount: '18,500',
      shipment: 'SHP-100245',
      date: '13 Nov 2026',
      status: 'Uploaded · Pending Finance review',
    ),
    _Invoice(
      id: 'INV-2026-1183',
      amount: '16,200',
      shipment: 'SHP-100244',
      date: '12 Nov 2026',
      status: 'Approved',
    ),
    _Invoice(
      id: 'INV-2026-1182',
      amount: '21,000',
      shipment: 'SHP-100243',
      date: '12 Nov 2026',
      status: 'Rejected · Invoice copy unreadable',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final subtitle = DemoUserSession.instance.activeRole == DemoRole.transporter
        ? 'Transporter'
        : 'Transporter';

    return BlocConsumer<FreightInvoicesBloc, FreightInvoicesState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final invoice = _selectedInvoice(state.selectedInvoiceId);
        final screen = state.placementAcknowledged
            ? 'submitted'
            : state.currentScreen;

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, subtitle),
                Expanded(
                  child: switch (screen) {
                    'upload' => _buildUploadForm(context, state, invoice),
                    'details' || 'submitted' => _buildInvoiceDetails(invoice),
                    _ => _buildInvoiceList(context),
                  },
                ),
                _buildFooter(context, state, screen),
              ],
            ),
          ),
        );
      },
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
                Text('Transporter invoices', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search invoices',
            onPressed: () => context.read<FreightInvoicesBloc>().add(
              FreightInvoicesActionEvent(FreightInvoicesAction.openFilters),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Text('Freight Invoices', style: _sectionTitle),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              for (final invoice in _invoices) ...[
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${invoice.id} · ₹${invoice.amount}',
                        style: _cardTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${invoice.shipment} · ${invoice.date}\n'
                        '${invoice.status}',
                        style: _bodyText,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => _selectInvoice(
                          context,
                          invoice,
                          details: !invoice.status.startsWith('Rejected'),
                        ),
                        style: _outlinedButtonStyle(),
                        child: Text(
                          invoice.status.startsWith('Rejected')
                              ? 'Replace attachment'
                              : 'View invoice',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadForm(
    BuildContext context,
    FreightInvoicesState state,
    _Invoice invoice,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        Text('Freight invoices', style: _sectionTitle),
        const SizedBox(height: 18),
        _fieldLabel('Shipment Number'),
        _textField(
          initialValue: state.shipmentNumber ?? invoice.shipment,
          onChanged: (value) => _updateField(context, 'shipment', value),
        ),
        const SizedBox(height: 36),
        _fieldLabel('Invoice number'),
        _textField(
          initialValue: state.invoiceNumber ?? invoice.id,
          onChanged: (value) => _updateField(context, 'invoice', value),
          hintText: 'INV-2026-1184',
        ),
        const SizedBox(height: 18),
        _fieldLabel('Invoice date'),
        _textField(
          initialValue: state.date ?? invoice.date,
          readOnly: true,
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.slate,
            size: 20,
          ),
          onTap: () => _selectDate(context),
        ),
        const SizedBox(height: 4),
        Text('Invoice issue date · IST', style: _smallText),
        const SizedBox(height: 18),
        _fieldLabel('Amount'),
        _textField(
          initialValue: state.amount ?? invoice.amount,
          onChanged: (value) => _updateField(context, 'amount', value),
        ),
        const SizedBox(height: 4),
        Text('INR · Amount shown on invoice', style: _smallText),
        const SizedBox(height: 18),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Invoice information', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                'Northline Logistics · ${invoice.shipment}\n'
                'Freight amount ₹${invoice.amount}',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Invoice attachment', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                'INV-2026-1184.pdf · PDF · 248 KB\nReady to upload',
                style: _mutedText,
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => context.read<FreightInvoicesBloc>().add(
                  FreightInvoicesActionEvent(FreightInvoicesAction.openFilters),
                ),
                style: _outlinedButtonStyle(),
                child: const Text('Select document'),
              ),
            ],
          ),
        ),
        if (state.showFilters) _buildSelectedDocuments(context),
      ],
    );
  }

  Widget _buildSelectedDocuments(BuildContext context) {
    return Column(
      children: [
        _selectedDocumentRow(context, 'image 001.jpg'),
        _selectedDocumentRow(context, 'image 002.jpg'),
      ],
    );
  }

  Widget _selectedDocumentRow(BuildContext context, String filename) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.grey,
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(filename, style: _smallText)),
          IconButton(
            tooltip: 'Remove $filename',
            onPressed: () => context.read<FreightInvoicesBloc>().add(
              FreightInvoicesActionEvent(FreightInvoicesAction.applyFilters),
            ),
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFF9A82D2),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceDetails(_Invoice invoice) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        Text('Freight invoices', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${invoice.shipment} · Jaipur Hub', style: _cardTitle),
              const SizedBox(height: 14),
              Text('HR 55 AB 1234 · Rakesh Kumar', style: _mutedText),
              const SizedBox(height: 4),
              Text('TND-20031 · Greater Noida → Jaipur Hub', style: _mutedText),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Submitted invoice document', style: _cardTitle),
              const SizedBox(height: 14),
              Text('${invoice.id}.pdf · PDF · 248 KB', style: _mutedText),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                style: _outlinedButtonStyle(),
                child: const Text('View document'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    FreightInvoicesState state,
    String screen,
  ) {
    if (screen == 'list') {
      return _footerButton(
        context,
        label: 'Upload invoice',
        secondaryLabel: 'Back to shipments',
        onPressed: () => _setScreen(context, 'upload'),
        onSecondaryPressed: _back(context),
      );
    }
    if (screen == 'upload') {
      return _footerButton(
        context,
        label: state.isLoading ? 'Submitting...' : 'Submit invoice upload',
        secondaryLabel: 'Back to invoice worklist',
        onPressed: state.isLoading
            ? null
            : () => context.read<FreightInvoicesBloc>().add(
                FreightInvoicesActionEvent(
                  FreightInvoicesAction.submitPlacement,
                ),
              ),
        onSecondaryPressed: _back(context),
      );
    }
    return _footerButton(
      context,
      label: 'Back to invoice worklist',
      onPressed: () => context.read<FreightInvoicesBloc>().add(
        FreightInvoicesActionEvent(FreightInvoicesAction.refreshStatus),
      ),
      secondaryLabel: null,
      onSecondaryPressed: null,
    );
  }

  Widget _footerButton(
    BuildContext context, {
    required String label,
    required String? secondaryLabel,
    required VoidCallback? onPressed,
    required VoidCallback? onSecondaryPressed,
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
              onPressed: onPressed,
              style: _primaryButtonStyle(),
              child: Text(label),
            ),
          ),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: onSecondaryPressed,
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
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  Widget _fieldLabel(String text) =>
      Text(text, style: AppTypography.label.copyWith(fontSize: 13));

  Widget _textField({
    String? initialValue,
    String? hintText,
    bool readOnly = false,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      initialValue: initialValue,
      readOnly: readOnly,
      onChanged: onChanged,
      onTap: onTap,
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: const BorderSide(color: AppColors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: const BorderSide(color: AppColors.grey),
        ),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }

  TextStyle get _sectionTitle =>
      AppTypography.section.copyWith(color: AppColors.navy, fontSize: 26);
  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 12);

  _Invoice _selectedInvoice(String? id) {
    return _invoices.firstWhere(
      (invoice) => invoice.id == id,
      orElse: () => _invoices.first,
    );
  }

  void _selectInvoice(
    BuildContext context,
    _Invoice invoice, {
    required bool details,
  }) {
    context.read<FreightInvoicesBloc>().add(
      FreightInvoicesActionEvent(
        FreightInvoicesAction.selectFilter,
        filterName: 'selectedInvoiceId',
        filterValue: invoice.id,
      ),
    );
    _setScreen(context, details ? 'details' : 'upload');
  }

  void _setScreen(BuildContext context, String screen) {
    context.read<FreightInvoicesBloc>().add(
      FreightInvoicesActionEvent(
        FreightInvoicesAction.selectFilter,
        filterName: 'screen',
        filterValue: screen,
      ),
    );
  }

  void _updateField(BuildContext context, String field, String value) {
    context.read<FreightInvoicesBloc>().add(
      FreightInvoicesActionEvent(
        FreightInvoicesAction.selectFilter,
        filterName: field,
        filterValue: value,
      ),
    );
  }

  VoidCallback _back(BuildContext context) {
    return () => context.read<FreightInvoicesBloc>().add(
      FreightInvoicesActionEvent(FreightInvoicesAction.backToOverview),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 11, 13),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !context.mounted) return;
    context.read<FreightInvoicesBloc>().add(
      FreightInvoicesActionEvent(
        FreightInvoicesAction.selectFilter,
        filterName: 'date',
        filterValue: '${date.day} ${_monthName(date.month)} ${date.year}',
      ),
    );
  }

  String _monthName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];
}

class _Invoice {
  const _Invoice({
    required this.id,
    required this.amount,
    required this.shipment,
    required this.date,
    required this.status,
  });

  final String id;
  final String amount;
  final String shipment;
  final String date;
  final String status;
}
