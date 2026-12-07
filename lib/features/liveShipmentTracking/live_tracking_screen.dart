import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_bloc.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_event.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_state.dart';

class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({
    super.key,
    this.shipmentId = 'SHP-100245',
    this.vehicle = 'HR 55 AB 1234',
    this.origin = 'Greater Noida Plant',
    this.destination = 'Jaipur Distribution Hub',
    this.status = 'In transit · On planned route',
    this.location = 'Near Behror · NH 48',
    this.eta = '13 Nov, 16:00 IST',
    this.vehicleSource = 'Freight Tiger GPS',
  });

  final String shipmentId;
  final String vehicle;
  final String origin;
  final String destination;
  final String status;
  final String location;
  final String eta;
  final String vehicleSource;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LiveTrackingBloc, LiveTrackingState>(
      listener: (context, state) {
        if (state.message == 'REFRESHED') {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Tracking refreshed')));
        }
      },
      builder: (context, state) {
        final matches =
            '$shipmentId $vehicle $origin $destination $status $location'
                .toLowerCase()
                .contains(state.query.toLowerCase());
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
                    children: [
                      if (matches) ...[
                        _shipmentCard(),
                        const SizedBox(height: 0),
                        _LiveRouteMap(origin: origin, destination: destination),
                        const SizedBox(height: 16),
                        // _statusCard(state),
                        // _vehicleCard(state),
                      ] else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'No tracking details match your search.',
                            style: _bodyText,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, LiveTrackingState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox(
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
                      onChanged: (value) =>
                          _dispatch(context, SearchLiveTracking(value)),
                      decoration: const InputDecoration(
                        hintText: 'Search tracking',
                        border: InputBorder.none,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shipment tracking', style: _headerTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Authorised tracking user',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
            ),
            IconButton(
              tooltip: 'Search',
              onPressed: () => _dispatch(
                context,
                ToggleLiveTrackingSearch(!state.showSearch),
              ),
              icon: Icon(
                state.showSearch ? Icons.close : Icons.search,
                color: AppColors.navy,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shipmentCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$shipmentId · $vehicle', style: _cardTitle),
          const SizedBox(height: 8),
          Text('$origin → $destination', style: _bodyText),
        ],
      ),
    );
  }

  Widget _statusCard(LiveTrackingState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status, style: _cardTitle),
          const SizedBox(height: 10),
          Text(
            '$location\n'
            'Last vehicle update: ${state.lastUpdated}\n'
            'ETA Jaipur: $eta',
            style: _bodyText,
          ),
        ],
      ),
    );
  }

  Widget _vehicleCard(LiveTrackingState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vehicle source: $vehicleSource', style: _bodyText),
          const SizedBox(height: 8),
          Text(
            'Driver handset: Active · Last update 13:00 IST\n'
            'Next update at ${state.nextUpdate}',
            style: _bodyText,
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
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }

  Widget _buildFooter(BuildContext context, LiveTrackingState state) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: state.isLoading
                  ? null
                  : () => _dispatch(context, const RefreshLiveTracking()),
              style: _outlinedButtonStyle(),
              child: state.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Refresh tracking'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () => context.pop(),
              style: _outlinedButtonStyle(),
              child: const Text('Back to shipment'),
            ),
          ),
        ],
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

  void _dispatch(BuildContext context, LiveTrackingEvent event) {
    context.read<LiveTrackingBloc>().add(event);
  }

  static final _headerTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _bodyText = AppTypography.body.copyWith(fontSize: 14);
}

class _LiveRouteMap extends StatefulWidget {
  const _LiveRouteMap({required this.origin, required this.destination});

  final String origin;
  final String destination;

  @override
  State<_LiveRouteMap> createState() => _LiveRouteMapState();
}

class _LiveRouteMapState extends State<_LiveRouteMap> {
  late final WebViewController _controller;
  bool _hasError = false;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (error) {
            if (error.isForMainFrame == false || !mounted) return;
            setState(() {
              _hasError = true;
              _isLoading = false;
              _loadError = error.description;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _hasError = false;
              _isLoading = false;
              _loadError = null;
            });
          },
        ),
      )
      ..loadRequest(_directionsUri);
  }

  @override
  void didUpdateWidget(covariant _LiveRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.origin != oldWidget.origin ||
        widget.destination != oldWidget.destination) {
      setState(() {
        _hasError = false;
        _isLoading = true;
        _loadError = null;
      });
      _controller.loadRequest(_directionsUri);
    }
  }

  static final Uri _directionsUri = Uri.parse(
    'https://www.google.com',
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Stack(
          children: [
            if (!_hasError) WebViewWidget(controller: _controller),
            if (_hasError)
              Container(
                color: AppColors.white,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Google Maps could not load${_loadError == null ? '.' : ': $_loadError'}',
                  style: AppTypography.label,
                  textAlign: TextAlign.center,
                ),
              ),
            if (_isLoading && !_hasError)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
