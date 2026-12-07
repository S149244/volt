import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/globalSearch/presentation/bloc/global_search_bloc.dart';
import 'package:volt/features/globalSearch/presentation/bloc/global_search_state.dart';

class GlobalSearchScreens extends StatelessWidget {
  const GlobalSearchScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GlobalSearchBloc, GlobalSearchState>(
      listener: (context, state) {
        if (state.message == "DONE") {
          context.pop();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          body: LayoutBuilder(
            builder: (context, constraints) {
              return const _buildCanvas2();
            },
          ),
        );
      },
    );
  }
}

// ignore: camel_case_types
class _buildCanvas2 extends StatelessWidget {
  const _buildCanvas2();

  static const List<_SearchResult> _results = [
    _SearchResult(
      shipmentId: 'SHP-100245',
      vehicle: 'HR 55 AB 1234',
      driver: 'Rakesh Kumar',
      route: 'Greater Noida → Jaipur Hub',
      status: 'In transit',
    ),
    _SearchResult(
      shipmentId: 'SHP-100246',
      vehicle: 'UP 16 CT 5678',
      driver: 'Amit Sharma',
      route: 'Delhi → Lucknow Hub',
      status: 'Dispatched',
    ),
    _SearchResult(
      shipmentId: 'SHP-100247',
      vehicle: 'RJ 14 GD 9012',
      driver: 'Suresh Yadav',
      route: 'Jaipur → Ajmer Depot',
      status: 'In transit',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).viewPadding.top;
    final double statusAreaRemainder = topInset < 40 ? 40 - topInset : 0;

    return Scaffold(
      backgroundColor: AppColors.mist,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: statusAreaRemainder),
            Container(
              height: 76,
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 20,
                      color: AppColors.navy,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Global search', style: AppTypography.title),
                          const SizedBox(height: 8),
                          Text('Authorised user', style: AppTypography.caption),
                        ],
                      ),
                    ),
                  ),
                  /*IconButton(
                    tooltip: 'Search',
                    onPressed: () => FocusScope.of(context).unfocus(),
                    icon: SvgPicture.asset(
                      AppIcons.voltSearch,
                      width: 24,
                      height: 24,
                    ),
                  ),*/
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Global search', style: AppTypography.heading),
                    const SizedBox(height: 14),
                    Text(
                      'Shipment, indent or vehicle',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: TextFormField(
                        initialValue: 'SHP-10024',
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.grey,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: _results.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _buildResultCard(_results[index]),
                      ),
                    ),
                    SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => context.pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(
                            color: AppColors.navy,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          textStyle: AppTypography.label.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(_SearchResult result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            result.shipmentId,
            style: AppTypography.title.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            '${result.vehicle} · ${result.driver}\n'
            '${result.route} · ${result.status}',
            style: AppTypography.label,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.navy, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Open shipment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResult {
  const _SearchResult({
    required this.shipmentId,
    required this.vehicle,
    required this.driver,
    required this.route,
    required this.status,
  });

  final String shipmentId;
  final String vehicle;
  final String driver;
  final String route;
  final String status;
}
