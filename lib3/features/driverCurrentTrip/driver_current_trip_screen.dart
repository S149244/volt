import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_bloc.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_event.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_state.dart';

class DriverCurrentTripScreen extends StatelessWidget {
  const DriverCurrentTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverCurrentTripBloc, DriverCurrentTripState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
        if (state.message == 'ACTIVE_TRIP') {
          context.push('/DriverActiveTrip');
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildTripContent(state)),
                _buildFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DriverCurrentTripState state) {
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My current trip', style: AppTypography.title),
                      const SizedBox(height: 4),
                      Text(
                        'Driver · OTM-assigned work only',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                /*IconButton(
                  tooltip: 'Search current trip',
                  onPressed: () => context.read<DriverCurrentTripBloc>().add(
                    DriverCurrentTripActionEvent(
                      DriverCurrentTripAction.toggleSearch,
                    ),
                  ),
                  icon: const Icon(
                    Icons.search,
                    color: AppColors.navy,
                    size: 24,
                  ),
                ),*/
              ],
            ),
          ),
          if (state.showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: TextField(
                onChanged: (value) => context.read<DriverCurrentTripBloc>().add(
                  DriverCurrentTripActionEvent(
                    DriverCurrentTripAction.search,
                    query: value,
                  ),
                ),
                decoration: InputDecoration(
                  hintText: 'Search shipment',
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTripContent(DriverCurrentTripState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        Text(
          'Your current trip',
          style: AppTypography.section.copyWith(
            color: AppColors.navy,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SHP-100245',
                style: AppTypography.title.copyWith(
                  color: AppColors.white,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Greater Noida → Jaipur Hub',
                style: AppTypography.body.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 14),
              Text(
                'Normal trip · In transit',
                style: AppTypography.label.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 14),
              Text(
                'HR 55 AB 1234 · Rakesh Kumar',
                style: AppTypography.label.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Assigned trip context', style: _cardTitle),
              const SizedBox(height: 16),
              Text('Order / tender references', style: _mutedText),
              const SizedBox(height: 6),
              Text('OTM order reference · TND-20031', style: _bodyText),
              const SizedBox(height: 16),
              Text('Schedule', style: _mutedText),
              const SizedBox(height: 6),
              Text('OTM date/time + time zone', style: _bodyText),
            ],
          ),
        ),
        Container(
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
                    Text('Source Gate-Out acknowledged', style: _bodyText),
                    const SizedBox(height: 12),
                    Text(
                      'This normal trip is active from the OTM event, '
                      'not a manual Driver action.',
                      style: _mutedText,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (state.query.isNotEmpty &&
            !'SHP-100245'.toLowerCase().contains(state.query.toLowerCase()))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'No other OTM-assigned trips match your search.',
              style: _mutedText,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: () => context.read<DriverCurrentTripBloc>().add(
            DriverCurrentTripActionEvent(
              DriverCurrentTripAction.viewActiveTrip,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('View active trip'),
        ),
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

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 16);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 14);
  TextStyle get _mutedText =>
      AppTypography.caption.copyWith(fontSize: 14, height: 20 / 14);
}
