import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/services/phone_dialer.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_bloc.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_event.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_state.dart';

class ReportAnIssueScreen extends StatelessWidget {
  static const String _transporterSupportPhone = '+919876541234';

  const ReportAnIssueScreen({
    super.key,
    this.shipmentId = 'SHP-100245',
    this.tripId = 'TRP-240518-01',
    this.vehicleAndDriver = 'HR 55 AB 1234 · Rakesh Kumar',
    this.route = 'Greater Noida → Jaipur Hub',
    this.reporter = 'Rakesh Kumar',
  });

  final String shipmentId;
  final String tripId;
  final String vehicleAndDriver;
  final String route;
  final String reporter;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportAnIssueBloc, ReportAnIssueState>(
      listener: (context, state) {
        switch (state.message) {
          case 'VIEW_EVIDENCE':
            _showEvidence(context);
          case 'REQUIRED_FIELDS':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Complete the incident details and attach a photo.',
                ),
              ),
            );
          case 'SUBMITTED':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Incident report submitted.')),
            );
          case 'CONTACT_SUPPORT':
            unawaited(_openSupportDialer(context));
          case 'BACK':
            context.pop();
          default:
            break;
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildContent(context, state)),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, ReportAnIssueState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          SizedBox(
            height: 68,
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
                  child: state.showSearch
                      ? TextField(
                          autofocus: true,
                          onChanged: (value) => _dispatch(
                            context,
                            ReportAnIssueAction.search,
                            value: value,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search issue report',
                            border: InputBorder.none,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Report a trip issue',
                              style: AppTypography.title,
                            ),
                            const SizedBox(height: 4),
                            Text('Driver', style: AppTypography.caption),
                          ],
                        ),
                ),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () =>
                      _dispatch(context, ReportAnIssueAction.toggleSearch),
                  icon: Icon(
                    state.showSearch ? Icons.close : Icons.search,
                    color: AppColors.navy,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ReportAnIssueState state) {
    final matches = '$shipmentId $tripId $vehicleAndDriver $route $reporter'
        .toLowerCase()
        .contains(state.query.toLowerCase());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
      children: [
        Text('Breakdown report', style: _sectionTitle),
        const SizedBox(height: 14),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shipmentId, style: _cardTitle),
              const SizedBox(height: 4),
              Text('Trip ID · $tripId', style: _helperText),
              const SizedBox(height: 16),
              Text('$vehicleAndDriver\n$route', style: _mutedText),
            ],
          ),
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Actual reporter / assigned Driver', style: _cardTitle),
              const SizedBox(height: 16),
              Text(
                '$reporter · assigned Driver and reporting user',
                style: _mutedText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text('Incident type', style: _bodyText),
        const SizedBox(height: 8),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _fieldDecoration(),
          child: Row(
            children: [
              Expanded(child: Text('Breakdown', style: _bodyText)),
              const Icon(Icons.lock_outline, color: AppColors.slate, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Separate report types; no inferred shipment outcome.',
          style: _helperText,
        ),
        const SizedBox(height: 16),
        Text('Incident date / time', style: _bodyText),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectIncidentDateTime(context),
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: _fieldDecoration(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    state.incidentDateTime.isEmpty
                        ? 'Capture date/time + time zone'
                        : state.incidentDateTime,
                    style: _bodyText.copyWith(
                      color: state.incidentDateTime.isEmpty
                          ? AppColors.charcoal
                          : AppColors.navy,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.slate,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Preserve original event time.', style: _helperText),
        const SizedBox(height: 16),
        Text('Location', style: _bodyText),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: state.location,
          onChanged: (value) =>
              _dispatch(context, ReportAnIssueAction.setLocation, value: value),
          minLines: 2,
          maxLines: 2,
          style: _bodyText,
          decoration: _inputDecoration(
            hint: 'Permitted location / user-entered incident location',
          ),
        ),
        const SizedBox(height: 16),
        Text('Description', style: _bodyText),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: state.description,
          minLines: 4,
          maxLines: 4,
          onChanged: (value) => _dispatch(
            context,
            ReportAnIssueAction.setDescription,
            value: value,
          ),
          style: _bodyText,
          decoration: _inputDecoration(hint: 'Enter incident description'),
        ),
        const SizedBox(height: 16),
        _evidenceCard(context, state),
        if (state.submitted)
          _statusCard(
            title: 'Incident report submitted',
            message: 'Your report has been recorded for support follow-up.',
          ),
        if (state.query.isNotEmpty && !matches)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'No trip issue matches your search.',
              style: _mutedText,
            ),
          ),
      ],
    );
  }

  Widget _evidenceCard(BuildContext context, ReportAnIssueState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.navy,
                size: 22,
              ),
              const SizedBox(width: 12),
              Text('Incident photographs', style: _bodyText),
            ],
          ),
          const SizedBox(height: 12),
          Text('Attach a clear photo of the affected area.', style: _mutedText),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: state.photoCaptured
                ? OutlinedButton(
                    onPressed: () =>
                        _dispatch(context, ReportAnIssueAction.viewEvidence),
                    style: _outlinedButtonStyle(),
                    child: const Text('View evidence'),
                  )
                : FilledButton(
                    onPressed: () =>
                        _dispatch(context, ReportAnIssueAction.capturePhoto),
                    style: _primaryButtonStyle(),
                    child: const Text('Capture photo'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, ReportAnIssueState state) {
    final canSubmit =
        !state.isLoading &&
        !state.submitted &&
        state.incidentDateTime.trim().isNotEmpty &&
        state.location.trim().isNotEmpty &&
        state.description.trim().isNotEmpty &&
        state.photoCaptured;
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: canSubmit
                  ? () => _dispatch(context, ReportAnIssueAction.submitIncident)
                  : null,
              style: canSubmit || state.isLoading
                  ? _primaryButtonStyle()
                  : TextButton.styleFrom(
                      foregroundColor: AppColors.charcoal,
                      disabledForegroundColor: AppColors.charcoal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.field),
                      ),
                      textStyle: _bodyText,
                    ),
              child: state.isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Submitting report...',
                          style: _bodyText.copyWith(color: AppColors.white),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!canSubmit) ...[
                          const Icon(
                            Icons.lock_outline,
                            color: AppColors.slate,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                        ],
                        Text(
                          state.submitted
                              ? 'Incident submitted'
                              : 'Submit incident',
                          style: _bodyText.copyWith(
                            color: canSubmit
                                ? AppColors.white
                                : AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () =>
                  _dispatch(context, ReportAnIssueAction.contactSupport),
              style: _outlinedButtonStyle(),
              child: const Text('Contact support'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: () =>
                  _dispatch(context, ReportAnIssueAction.backToAssignedWork),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
                textStyle: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Back to assigned work'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  Widget _statusCard({required String title, required String message}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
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
                Text(title, style: _bodyText),
                const SizedBox(height: 8),
                Text(message, style: _mutedText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppRadii.field),
      border: Border.all(color: AppColors.grey),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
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

  Future<void> _selectIncidentDateTime(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null || !context.mounted) return;
    final dateText =
        '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
    final timeText =
        '${time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod}:${time.minute.toString().padLeft(2, '0')} ${time.period == DayPeriod.am ? 'AM' : 'PM'} IST';
    _dispatch(
      context,
      ReportAnIssueAction.setIncidentDateTime,
      value: '$dateText, $timeText',
    );
  }

  String _month(int month) {
    const months = [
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
    ];
    return months[month - 1];
  }

  Future<void> _showEvidence(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_outlined, color: AppColors.navy, size: 72),
            const SizedBox(height: 12),
            Text('Incident photograph', style: _cardTitle),
            const SizedBox(height: 8),
            Text(
              'Sample incident photo evidence',
              style: _mutedText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: _outlinedButtonStyle(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _dispatch(
    BuildContext context,
    ReportAnIssueAction action, {
    String? value,
  }) {
    context.read<ReportAnIssueBloc>().add(
      ReportAnIssueActionEvent(action, value: value),
    );
  }

  Future<void> _openSupportDialer(BuildContext context) async {
    final opened = await PhoneDialer.open(_transporterSupportPhone);
    if (!context.mounted || opened) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open the phone dialer.')),
    );
  }

  static final _sectionTitle = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 20,
  );
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _bodyText = AppTypography.body.copyWith(fontSize: 14);
  static final _mutedText = AppTypography.caption.copyWith(
    fontSize: 14,
    height: 20 / 14,
  );
  static final _helperText = AppTypography.caption.copyWith(
    fontSize: 12,
    color: AppColors.charcoal,
  );
}
