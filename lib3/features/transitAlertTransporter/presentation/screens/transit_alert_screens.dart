import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_bloc.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_event.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_state.dart';

class TransitAlertScreens extends StatelessWidget {
  const TransitAlertScreens({super.key});

  static const List<_TransitAlertRecord> _records = [
    _TransitAlertRecord(
      shipment: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      title: 'Route deviation reported',
      details:
          'Vehicle is 2.4 km off NH 48 near Behror. Last update 13:05 IST.',
      icon: Icons.warning_amber_outlined,
      showContext: true,
    ),
    _TransitAlertRecord(
      shipment: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      title: 'E-way Bill expiry warning',
      details: 'E-Way Bill EWB-2411260245 expires 13 Nov, 23:59 IST.',
      icon: Icons.warning_amber_outlined,
      showContext: true,
    ),
    _TransitAlertRecord(
      shipment: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      title: 'Destination arrival recorded',
      details: 'Transit-only expiry alerts are no longer shown.',
      icon: Icons.info_outline,
      showContext: false,
    ),
    _TransitAlertRecord(
      shipment: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      title: 'Alert unavailable',
      details: 'No alert or delivery result is assumed.',
      icon: Icons.diamond_outlined,
      showContext: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransitAlertBloc, TransitAlertState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final record = _records[state.selectedRecord];
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(child: _buildAlert(record, state)),
                _buildFooter(context, state),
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
                Text('Transit alert', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  'Authorised alert recipient',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          PopupMenuButton<int>(
            tooltip: 'Choose alert',
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
            onSelected: (index) => context.read<TransitAlertBloc>().add(
              TransitAlertActionEvent(
                TransitAlertAction.selectRecord,
                recordIndex: index,
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 0, child: Text('Route deviation')),
              PopupMenuItem(value: 1, child: Text('E-way Bill expiry')),
              PopupMenuItem(value: 2, child: Text('Destination arrival')),
              PopupMenuItem(value: 3, child: Text('Alert unavailable')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlert(_TransitAlertRecord record, TransitAlertState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Text(
            'Transit information',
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
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.shipment, style: _cardTitle),
                    const SizedBox(height: 12),
                    Text(
                      '${record.vehicle} · ${record.driver}\n${record.route}',
                      style: _bodyText,
                    ),
                  ],
                ),
              ),
              _card(
                outlined: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(record.icon, color: AppColors.navy, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.title, style: _bodyText),
                          const SizedBox(height: 10),
                          Text(record.details, style: _smallText),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (record.showContext)
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Event / expiry / recipient context',
                        style: _cardTitle,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Source timestamp + time zone, relevant location, '
                        'expiry if applicable and authorised recipient scope',
                        style: _smallText,
                      ),
                    ],
                  ),
                ),
              if (state.trackingOpened)
                _card(
                  outlined: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tracking information', style: _cardTitle),
                      const SizedBox(height: 10),
                      Text(
                        'Latest source update: 13:05 IST · '
                        'Greater Noida → Jaipur Hub',
                        style: _bodyText,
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

  Widget _buildFooter(BuildContext context, TransitAlertState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton(
          onPressed: () {
            if (state.trackingOpened) {
              context.read<TransitAlertBloc>().add(
                TransitAlertActionEvent(TransitAlertAction.backToWork),
              );
            } else {
              context.read<TransitAlertBloc>().add(
                TransitAlertActionEvent(TransitAlertAction.openTracking),
              );
            }
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.navy, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(
            state.trackingOpened ? 'Back to authorised work' : 'Open tracking',
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, bool outlined = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey, width: 1) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 15);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 13);
}

class _TransitAlertRecord {
  const _TransitAlertRecord({
    required this.shipment,
    required this.vehicle,
    required this.driver,
    required this.route,
    required this.title,
    required this.details,
    required this.icon,
    required this.showContext,
  });

  final String shipment;
  final String vehicle;
  final String driver;
  final String route;
  final String title;
  final String details;
  final IconData icon;
  final bool showContext;
}
