import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_bloc.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_event.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_state.dart';

class VehiclePlacementScreens extends StatelessWidget {
  const VehiclePlacementScreens({
    super.key,
    this.indentId,
    this.tenderId,
    this.shipmentId,
    this.origin,
    this.destination,
    this.cases,
  });

  final String? indentId;
  final String? tenderId;
  final String? shipmentId;
  final String? origin;
  final String? destination;
  final String? cases;

  static const List<_DriverRecord> _drivers = [
    _DriverRecord(name: 'Rakesh Kumar', licenceEnding: '8217'),
    _DriverRecord(name: 'Sunil Singh', licenceEnding: '5432'),
  ];

  @override
  Widget build(BuildContext context) {
    final subtitle = DemoUserSession.instance.activeRole == DemoRole.transporter
        ? 'Transporter · authorised carrier'
        : 'Transporter';

    return BlocConsumer<VehiclePlacementBloc, VehiclePlacementState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
        if (state.showFilters) _showDriverDialog(context, state.transporter);
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, subtitle),
                Expanded(
                  child: state.placementAcknowledged
                      ? _buildAcknowledged()
                      : _buildPlacementForm(context, state),
                ),
                _buildFooter(context, state),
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
                Text('Vehicle placement', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Search',
            onPressed: () => context.read<VehiclePlacementBloc>().add(
              VehiclePlacementActionEvent(VehiclePlacementAction.openFilters),
            ),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildPlacementForm(
    BuildContext context,
    VehiclePlacementState state,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(
          'Place vehicle and Driver',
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
              Text(shipmentId ?? 'SHP-100245', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                '${tenderId ?? 'TND-20031'} · '
                '${origin ?? 'Greater Noida'} → '
                '${destination ?? 'Jaipur Hub'}',
                style: _mutedText,
              ),
            ],
          ),
        ),
        _fieldLabel('Vehicle number'),
        TextFormField(
          key: const ValueKey('vehicle-number'),
          initialValue: 'HR55AB1234',
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
          ],
          decoration: _inputDecoration(),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Driver name'),
        InkWell(
          onTap: () => context.read<VehiclePlacementBloc>().add(
            VehiclePlacementActionEvent(VehiclePlacementAction.openFilters),
          ),
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: InputDecorator(
            decoration: _inputDecoration(
              suffixIcon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.slate,
              ),
            ),
            child: Text(
              state.transporter ?? _drivers.first.name,
              style: _bodyText,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Driving Licence details'),
        TextFormField(
          key: ValueKey(state.transporter),
          initialValue: _selectedDriver(state.transporter).licence,
          decoration: _inputDecoration(),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Driver contact'),
        TextFormField(
          initialValue: '+91 •••••• 1234',
          decoration: _inputDecoration(),
        ),
        const SizedBox(height: 4),
        Text('Registered Driver contact', style: _smallText),
        const SizedBox(height: 16),
        _fieldLabel('Expected placement date and time'),
        TextFormField(
          key: ValueKey(state.date),
          readOnly: true,
          initialValue: state.date ?? '13 Nov 2026,10:00 IST',
          onTap: () => _selectDate(context),
          decoration: _inputDecoration(
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              color: AppColors.slate,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('IST (UTC+05:30)', style: _smallText),
        // const SizedBox(height: 16),
        // _fieldLabel('Placement remarks'),
        // TextFormField(
        //   initialValue: 'Report at Gate 2 before 10:00 IST.',
        //   minLines: 3,
        //   maxLines: 4,
        //   decoration: _inputDecoration(),
        // ),
      ],
    );
  }

  Widget _buildAcknowledged() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(
          'Place vehicle and Driver',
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
              Text(shipmentId ?? 'SHP-100245', style: _cardTitle),
              const SizedBox(height: 14),
              Text(
                '${tenderId ?? 'TND-20031'} · '
                '${origin ?? 'Greater Noida'} → '
                '${destination ?? 'Jaipur Hub'}',
                style: _mutedText,
              ),
              const SizedBox(height: 16),
              Text('Submitted vehicle / Driver', style: _mutedText),
              const SizedBox(height: 6),
              Text('HR55AB1234 · Rakesh Kumar', style: _bodyText),
            ],
          ),
        ),
        _statusCard(
          icon: Icons.check_circle_outline,
          title: 'Placement acknowledged by OTM',
          message: 'Normal trip activation still waits for confirmed Source Gate-Out.',
          acknowledged: true,
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, VehiclePlacementState state) {
    final acknowledged = state.placementAcknowledged;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: state.isLoading
                  ? null
                  : acknowledged
                  ? () => context.pop()
                  : () => context.read<VehiclePlacementBloc>().add(
                      VehiclePlacementActionEvent(
                        VehiclePlacementAction.submitPlacement,
                      ),
                    ),
              style: _primaryButtonStyle(),
              child: state.isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Submitting...'),
                      ],
                    )
                  : Text(
                      acknowledged ? 'View assigned work' : 'Submit placement',
                    ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton(
              onPressed: () => context.read<VehiclePlacementBloc>().add(
                VehiclePlacementActionEvent(
                  VehiclePlacementAction.backToOverview,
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
              child: Text(acknowledged ? 'Back to assigned work' : 'Cancel'),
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
    bool acknowledged = false,
  }) {
    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: acknowledged ? AppColors.teal : AppColors.navy,
            size: 22,
          ),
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

  Future<void> _showDriverDialog(
    BuildContext context,
    String? selectedDriver,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(dialogContext).width - 16,
          maxWidth: MediaQuery.sizeOf(dialogContext).width - 16,
        ),
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: const Text('Select Driver', style: _dialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Example records · OTM validates on submission',
                style: _smallText,
              ),
            ),
            const SizedBox(height: 10),
            for (final driver in _drivers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () {
                    context.read<VehiclePlacementBloc>().add(
                      VehiclePlacementActionEvent(
                        VehiclePlacementAction.selectFilter,
                        filterName: 'driver',
                        filterValue: driver.name,
                      ),
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  style: _driverButtonStyle(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(driver.name, style: _bodyText),
                            const SizedBox(height: 6),
                            Text(
                              'Licence ending ${driver.licenceEnding}'
                              '${selectedDriver == driver.name ? ' · Selected' : ''}',
                              style: _mutedText,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.navy,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () {
                  context.read<VehiclePlacementBloc>().add(
                    VehiclePlacementActionEvent(
                      VehiclePlacementAction.applyFilters,
                    ),
                  );
                  Navigator.of(dialogContext).pop();
                },
                style: _outlinedButtonStyle(),
                child: const Text('Cancel Driver selection'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 11, 13),
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
    );
    if (selected == null || !context.mounted) return;
    final date =
        '${selected.day} ${_monthName(selected.month)} '
        '${selected.year},10:00 IST';
    context.read<VehiclePlacementBloc>().add(
      VehiclePlacementActionEvent(
        VehiclePlacementAction.selectFilter,
        filterName: 'date',
        filterValue: date,
      ),
    );
  }

  _DriverRecord _selectedDriver(String? name) {
    return _drivers.firstWhere(
      (driver) => driver.name == name,
      orElse: () => _drivers.first,
    );
  }

  String _monthName(int month) {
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

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: _labelText),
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

  InputDecoration _inputDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      suffixIcon: suffixIcon,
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

  ButtonStyle _driverButtonStyle() {
    return _outlinedButtonStyle().copyWith(
      alignment: Alignment.centerLeft,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      side: const WidgetStatePropertyAll(
        BorderSide(color: AppColors.grey, width: 1),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 76)),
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

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 12);
  TextStyle get _labelText => AppTypography.label.copyWith(fontSize: 13);

  static const TextStyle _dialogTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );
}

class _DriverRecord {
  const _DriverRecord({required this.name, required this.licenceEnding});

  final String name;
  final String licenceEnding;

  String get licence => 'HR-052011004$licenceEnding';
}
