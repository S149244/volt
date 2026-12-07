import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:volt/app/dependency_injection/injection_container.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_bloc.dart';
import 'package:volt/features/assignedApproval/presentation/screens/assigned_approval_screens.dart';
import 'package:volt/features/assignedApproval/repository/assigned_approval_repo.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_bloc.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/screens/indent_assigned_work_screens.dart';
import 'package:volt/features/acceptIndents_assignedWork/repository/indent_assigned_work_repo.dart';
import 'package:volt/features/authentication/data/repositories/mock_driver_otp_repository.dart';
import 'package:volt/features/authentication/data/repositories/mock_otm_identity_repository.dart';
import 'package:volt/features/authentication/data/repositories/mock_vbl_corporate_identity_repository.dart';
import 'package:volt/features/authentication/presentation/bloc/driver_otp_bloc.dart';
import 'package:volt/features/authentication/presentation/bloc/otm_credentials_bloc.dart';
import 'package:volt/features/authentication/presentation/bloc/sign_in_method_bloc.dart';
import 'package:volt/features/authentication/presentation/bloc/vbl_sso_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/driver_otp_screen.dart';
import 'package:volt/features/authentication/presentation/screens/otm_credentials_screen.dart';
import 'package:volt/features/authentication/presentation/screens/sign_in_method_screen.dart';
import 'package:volt/features/authentication/presentation/screens/vbl_sso_screen.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_bloc.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_state.dart';
import 'package:volt/features/capture_pod/presentation/screens/capture_photos_file_screen.dart';
import 'package:volt/features/capture_pod/presentation/screens/capture_pod_screens.dart';
import 'package:volt/features/capture_pod/repository/capture_pod_repo.dart';
import 'package:volt/features/completeShipment/complete_shipment_screens.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_bloc.dart';
import 'package:volt/features/completeShipment/repository/complete_shipment_repo.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_bloc.dart';
import 'package:volt/features/dockerAssignment/presentation/screens/docker_assignment_screens.dart';
import 'package:volt/features/dockerAssignment/repository/docker_assignment_repo.dart';
import 'package:volt/features/driverCurrentTrip/driver_current_trip_screen.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_bloc.dart';
import 'package:volt/features/driverCurrentTrip/repository/driver_current_trip_repo.dart';
import 'package:volt/features/driverActiveTrip/driver_active_trip_screen.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_bloc.dart';
import 'package:volt/features/driverActiveTrip/repository/driver_active_trip_repo.dart';
import 'package:volt/features/driverDestinationGateIn/destination_gate_in_screen.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_bloc.dart';
import 'package:volt/features/driverDestinationGateIn/repository/destination_gate_in_repo.dart';
import 'package:volt/features/driverDestinationGateOut/destination_gate_out_screen.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_bloc.dart';
import 'package:volt/features/driverDestinationGateOut/repository/destination_gate_out_repo.dart';
import 'package:volt/features/driverTripSummary/driver_trip_summary_screen.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_bloc.dart';
import 'package:volt/features/driverTripSummary/repository/driver_trip_summary_repo.dart';
import 'package:volt/features/driverVlsiTrip/driver_vlsi_start_trip_screen.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_bloc.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_start_trip_repo.dart';
import 'package:volt/features/driverVlsiTrip/driver_vlsi_stop_trip_screen.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_bloc.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_stop_trip_repo.dart';
import 'package:volt/features/dristributorIncomingShipments/incoming_shipments_screen.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_bloc.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_event.dart';
import 'package:volt/features/dristributorIncomingShipments/repository/incoming_shipments_repo.dart';
import 'package:volt/features/dristributorDestinationGateIn/dristributor_gate_in_screen.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_bloc.dart';
import 'package:volt/features/dristributorDestinationGateIn/repository/distributor_gate_in_repo.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_Invoice_review_bloc.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/screens/finance_invoice_review_screens.dart';
import 'package:volt/features/financeInvoiceReviews/repository/finance_invoice_review_repo.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_bloc.dart';
import 'package:volt/features/financialStatus/presentation/screens/financial_status_screens.dart';
import 'package:volt/features/financialStatus/repository/financial_status_repo.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_bloc.dart';
import 'package:volt/features/freightInvoices/presentation/screens/freight_invoices_screens.dart';
import 'package:volt/features/freightInvoices/repository/freight_invoices_repo.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_bloc.dart';
import 'package:volt/features/gateIn/presentation/screens/gate_in_screens.dart';
import 'package:volt/features/gateIn/repository/gate_in_repo.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_bloc.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';
import 'package:volt/features/gateOut/presentation/screens/gate_out_screens.dart';
import 'package:volt/features/gateOut/repository/gate_out_repo.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_bloc.dart';
import 'package:volt/features/gateReport/presentation/screens/gate_report_screens.dart';
import 'package:volt/features/gateReport/repository/gate_report_repo.dart';
import 'package:volt/features/globalSearch/presentation/bloc/global_search_bloc.dart';
import 'package:volt/features/globalSearch/presentation/screens/global_search_screens.dart';
import 'package:volt/features/globalSearch/repository/global_search_repo.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_bloc.dart';
import 'package:volt/features/loadingWork/presentation/screens/loading_work_screens.dart';
import 'package:volt/features/loadingWork/repository/loading_work_repo.dart';
import 'package:volt/features/onboarding/data/repositories/shared_preferences_consent_repository.dart';
import 'package:volt/features/onboarding/data/services/permission_handler_location_permission_gateway.dart';
import 'package:volt/features/onboarding/data/services/permission_handler_onboarding_permission_gateway.dart';
import 'package:volt/features/onboarding/presentation/bloc/location_consent_bloc.dart';
import 'package:volt/features/onboarding/presentation/bloc/privacy_notice_bloc.dart';
import 'package:volt/features/onboarding/presentation/screens/location_consent_screen.dart';
import 'package:volt/features/onboarding/presentation/screens/privacy_notice_screen.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pod_bloc.dart';
import 'package:volt/features/pod/presentation/screens/approval_pod_screens.dart';
import 'package:volt/features/pod/presentation/screens/pending_pod_screens.dart';
import 'package:volt/features/pod/presentation/screens/pod_screens.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_bloc.dart';
import 'package:volt/features/podSO/presentation/screens/so_pod_screens.dart';
import 'package:volt/features/podSO/repository/so_pod_repo.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_bloc.dart';
import 'package:volt/features/profileAndAbout/presentation/screens/profile_and_about_screen.dart';
import 'package:volt/features/profileAndAbout/repository/profile_and_search_repo.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_bloc.dart';
import 'package:volt/features/reportAnIssue/report_an_issue_screen.dart';
import 'package:volt/features/reportAnIssue/repository/report_an_issue_repo.dart';
import 'package:volt/features/notification/notification_screen.dart';
import 'package:volt/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:volt/features/notification/presentation/bloc/notification_event.dart';
import 'package:volt/features/notification/repository/notification_repo.dart';
import 'package:volt/features/liveShipmentTracking/live_tracking_screen.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_bloc.dart';
import 'package:volt/features/liveShipmentTracking/repository/live_tracking_repo.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_bloc.dart';
import 'package:volt/features/qualityMismatch/presentation/screens/quality_mismatch_screens.dart';
import 'package:volt/features/qualityMismatch/repository/quality_mismatch_repo.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_bloc.dart';
import 'package:volt/features/shipmentComplete/presentation/screens/shipment_complete_screens.dart';
import 'package:volt/features/shipmentComplete/repository/shipment_complete_repo.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_bloc.dart';
import 'package:volt/features/shipmentTracking/presentation/screens/shipment_tracking_screens.dart';
import 'package:volt/features/shipmentTracking/repository/shipment_tracking_repo.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_bloc.dart';
import 'package:volt/features/shippingStore/presentation/screens/shippping_store_screens.dart';
import 'package:volt/features/shippingStore/repository/shippping_store_repo.dart';
import 'package:volt/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:volt/features/splash/presentation/screens/splash_screen.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_bloc.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/screens/tender_intent_screens.dart';
import 'package:volt/features/tenderIntentTransporter/repository/tender_intent_repo.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_bloc.dart';
import 'package:volt/features/transitAlertTransporter/presentation/screens/transit_alert_screens.dart';
import 'package:volt/features/transitAlertTransporter/repository/transit_alert_repo.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_bloc.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/screens/transporter_tender_screens.dart';
import 'package:volt/features/tenderDetailTransporter/repository/transporter_tender_repo.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_bloc.dart';
import 'package:volt/features/unloading/presentation/screens/unloading_screens.dart';
import 'package:volt/features/unloading/repository/unloading_repo.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_bloc.dart';
import 'package:volt/features/vehiclePlacement/presentation/screens/vehicle_placement_screens.dart';
import 'package:volt/features/vehiclePlacement/repository/vehicle_placement_repo.dart';

class AppRouter {
  late final GoRouter router;

  AppRouter() {
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) {
            return BlocProvider(
              create: (_) =>
                  InjectionContainer.createSplashBloc()
                    ..add(const SplashStarted()),
              child: const SplashScreen(),
            );
          },
        ),
        GoRoute(
          path: '/sign-in',
          name: 'signIn',
          builder: (context, state) => BlocProvider(
            create: (_) => SignInMethodBloc(),
            child: const SignInMethodScreen(),
          ),
          routes: [
            GoRoute(
              path: 'vbl-sso',
              name: 'vblSso',
              builder: (context, state) {
                final VblSsoPreviewMode previewMode =
                    VblSsoPreview.fromEnvironment();
                return BlocProvider(
                  create: (_) => VblSsoBloc(
                    repository: MockVblCorporateIdentityRepository(
                      shouldFail: previewMode == VblSsoPreviewMode.failed,
                    ),
                    previewMode: previewMode,
                  ),
                  child: const VblSsoScreen(),
                );
              },
            ),
            GoRoute(
              path: 'otm-credentials',
              name: 'otmCredentials',
              builder: (context, state) {
                final OtmCredentialsPreviewMode previewMode =
                    OtmCredentialsPreview.fromEnvironment();
                return BlocProvider(
                  create: (_) => OtmCredentialsBloc(
                    repository: const MockOtmIdentityRepository(),
                    previewMode: previewMode,
                  ),
                  child: const OtmCredentialsScreen(),
                );
              },
            ),
            GoRoute(
              path: 'driver-otp',
              name: 'driverOtp',
              builder: (context, state) {
                final DriverOtpPreviewMode previewMode =
                    DriverOtpPreview.fromEnvironment();
                return BlocProvider(
                  create: (_) => DriverOtpBloc(
                    repository: const MockDriverOtpRepository(),
                    previewMode: previewMode,
                  ),
                  child: const DriverOtpScreen(),
                );
              },
            ),
            GoRoute(
              path: 'location-consent',
              name: 'locationConsent',
              builder: (context, state) {
                final LocationConsentPreviewMode previewMode =
                    LocationConsentPreview.fromEnvironment();
                return BlocProvider(
                  create: (_) => LocationConsentBloc(
                    repository: SharedPreferencesConsentRepository(),
                    permissionGateway:
                        PermissionHandlerLocationPermissionGateway(),
                    previewMode: previewMode,
                  )..add(const LocationConsentInitialised()),
                  child: const LocationConsentScreen(),
                );
              },
            ),
            GoRoute(
              path: 'privacy-notice',
              name: 'privacyNotice',
              builder: (context, state) {
                final PrivacyNoticePreviewMode previewMode =
                    PrivacyNoticePreview.fromEnvironment();
                return BlocProvider(
                  create: (_) => PrivacyNoticeBloc(
                    repository: SharedPreferencesConsentRepository(
                      simulatePrivacyAcknowledgementFailure:
                          previewMode ==
                          PrivacyNoticePreviewMode.acknowledgementFailed,
                    ),
                    locationPermissionGateway:
                        PermissionHandlerLocationPermissionGateway(),
                    onboardingPermissionGateway:
                        const PermissionHandlerOnboardingPermissionGateway(),
                    previewMode: previewMode,
                  )..add(const PrivacyNoticeInitialised()),
                  child: const PrivacyNoticeScreen(),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/global-search',
          name: 'globalSearch',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => GlobalSearchBloc(
                repository: context.read<GlobalSearchRepository>(),
              ),
              child: const GlobalSearchScreens(),
            );
          },
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => ProfileAndSearchBloc(
                repository: context.read<ProfileAndSearchRepo>(),
              ),
              child: const ProfileAndAboutScreen(),
            );
          },
        ),
        GoRoute(
          path: '/financeInvoiceReview',
          name: 'financeInvoiceReview',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => FinanceInvoiceReviewBloc(
                repository: context.read<FinanceInvoiceReviewRepo>(),
              ),
              child: const FinanceInvoiceReviewScreens(),
            );
          },
        ),
        GoRoute(
          path: '/POD',
          name: 'POD',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => PODBloc(repository: context.read<PODRepo>()),
              child: const PODScreens(),
            );
          },
        ),
        GoRoute(
          path: '/FinancialStatus',
          name: 'FinancialStatus',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => FinancialStatusBloc(
                repository: context.read<FinancialStatusRepo>(),
              ),
              child: const FinancialStatusScreens(),
            );
          },
        ),
        GoRoute(
          path: '/TransitAlert',
          name: 'TransitAlert',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => TransitAlertBloc(
                repository: context.read<TransitAlertRepo>(),
              ),
              child: const TransitAlertScreens(),
            );
          },
        ),
        GoRoute(
          path: '/TransporterTender',
          name: 'TransporterTender',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => TransporterTenderBloc(
                repository: context.read<TransporterTenderRepo>(),
              ),
              child: const TransporterTenderScreens(),
            );
          },
        ),
        GoRoute(
          path: '/LiveShipmentTracking',
          name: 'LiveShipmentTracking',
          builder: (context, state) {
            final extra = state.extra;
            final details = extra is Map<String, String>
                ? extra
                : const <String, String>{};
            return BlocProvider(
              create: (context) => LiveTrackingBloc(
                repository: context.read<LiveTrackingRepo>(),
              ),
              child: LiveTrackingScreen(
                shipmentId: details['shipmentId'] ?? 'SHP-100245',
                vehicle: details['vehicle'] ?? 'HR 55 AB 1234',
                origin: details['origin'] ?? 'Greater Noida Plant',
                destination:
                    details['destination'] ?? 'Jaipur Distribution Hub',
                status: details['status'] ?? 'In transit · On planned route',
                location: details['location'] ?? 'Near Behror · NH 48',
                eta: details['eta'] ?? '13 Nov, 16:00 IST',
                vehicleSource: details['vehicleSource'] ?? 'Freight Tiger GPS',
              ),
            );
          },
        ),
        GoRoute(
          path: '/ShipmentTracking',
          name: 'ShipmentTracking',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => ShipmentTrackingBloc(
                repository: context.read<ShipmentTrackingRepo>(),
              ),
              child: ShipmentTrackingScreens(
                role: state.extra is DemoRole
                    ? state.extra! as DemoRole
                    : DemoUserSession.instance.activeRole,
              ),
            );
          },
        ),
        GoRoute(
          path: '/Notifications',
          name: 'Notifications',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  NotificationBloc(repository: context.read<NotificationRepo>())
                    ..add(const LoadNotifications()),
              child: const NotificationScreen(),
            );
          },
        ),
        GoRoute(
          path: '/CompleteShipment',
          name: 'CompleteShipment',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => CompleteShipmentBloc(
                repository: context.read<CompleteShipmentRepo>(),
              ),
              child: CompleteShipmentScreens(
                role: state.extra is DemoRole
                    ? state.extra! as DemoRole
                    : DemoUserSession.instance.activeRole,
              ),
            );
          },
        ),
        GoRoute(
          path: '/DriverCurrentTrip',
          name: 'DriverCurrentTrip',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DriverCurrentTripBloc(
                repository: context.read<DriverCurrentTripRepo>(),
              ),
              child: const DriverCurrentTripScreen(),
            );
          },
        ),
        GoRoute(
          path: '/DriverActiveTrip',
          name: 'DriverActiveTrip',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DriverActiveTripBloc(
                repository: context.read<DriverActiveTripRepo>(),
              ),
              child: const DriverActiveTripScreen(),
            );
          },
        ),
        GoRoute(
          path: '/ReportAnIssue',
          name: 'ReportAnIssue',
          builder: (context, state) {
            final extra = state.extra;
            final details = extra is Map<String, String>
                ? extra
                : const <String, String>{};
            return BlocProvider(
              create: (context) => ReportAnIssueBloc(
                repository: context.read<ReportAnIssueRepo>(),
              ),
              child: ReportAnIssueScreen(
                shipmentId: details['shipmentId'] ?? 'SHP-100245',
                tripId: details['tripId'] ?? 'TRP-240518-01',
                route: details['route'] ?? 'Greater Noida → Jaipur Hub',
                reporter: details['reporter'] ?? 'Rakesh Kumar',
              ),
            );
          },
        ),
        GoRoute(
          path: '/DriverDestinationGateIn',
          name: 'DriverDestinationGateIn',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DestinationGateInBloc(
                repository: context.read<DestinationGateInRepo>(),
              ),
              child: DestinationGateInScreen(
                showStopDetailsButton: state.extra == true,
              ),
            );
          },
        ),
        GoRoute(
          path: '/DriverDestinationGateOut',
          name: 'DriverDestinationGateOut',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DestinationGateOutBloc(
                repository: context.read<DestinationGateOutRepo>(),
              ),
              child: const DestinationGateOutScreen(),
            );
          },
        ),
        GoRoute(
          path: '/DistributorDestinationGateIn',
          name: 'DistributorDestinationGateIn',
          builder: (context, state) {
            final extra = state.extra;
            final details = extra is Map<String, String>
                ? extra
                : const <String, String>{};
            final shipmentId = details['shipmentId'] ?? 'SHP-100245';
            return BlocProvider(
              create: (context) => DistributorGateInBloc(
                repository: context.read<DistributorGateInRepo>(),
                shipmentId: shipmentId,
              ),
              child: DristributorGateInScreen(
                shipmentId: shipmentId,
                stop: details['stop'] ?? 'Stop 1',
                route:
                    '${details['plant'] ?? 'Greater Noida Plant'} → Jaipur Distribution Hub',
                vehicle: details['vehicle'] ?? 'HR 55 AB 1234',
                driver: details['driver'] ?? 'Rakesh Kumar',
                transporter: details['transporter'] ?? 'Northline Logistics',
                eta: details['eta'] ?? 'ETA 13 Nov, 16:00 IST',
                product:
                    details['product'] ??
                    'PEP750 · Pepsi PET 750 ml · 120 cases',
              ),
            );
          },
        ),
        GoRoute(
          path: '/IncomingShipments',
          name: 'IncomingShipments',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => IncomingShipmentsBloc(
                repository: context.read<IncomingShipmentsRepo>(),
              )..add(const LoadIncomingShipments()),
              child: const IncomingShipmentsScreen(),
            );
          },
        ),
        GoRoute(
          path: '/DriverTripSummary',
          name: 'DriverTripSummary',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DriverTripSummaryBloc(
                repository: context.read<DriverTripSummaryRepo>(),
              ),
              child: const DriverTripSummaryScreen(),
            );
          },
        ),
        GoRoute(
          path: '/DriverVlsiStartTrip',
          name: 'DriverVlsiStartTrip',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DriverVlsiStartTripBloc(
                repository: context.read<DriverVlsiStartTripRepo>(),
              ),
              child: const DriverVlsiStartTripScreen(),
            );
          },
        ),
        GoRoute(
          path: '/DriverVlsiStopTrip',
          name: 'DriverVlsiStopTrip',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DriverVlsiStopTripBloc(
                repository: context.read<DriverVlsiStopTripRepo>(),
              ),
              child: const DriverVlsiStopTripScreen(),
            );
          },
        ),
        GoRoute(
          path: '/ShipmentComplete',
          name: 'ShipmentComplete',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => ShipmentCompleteBloc(
                repository: context.read<ShipmentCompleteRepo>(),
              ),
              child: const ShipmentCompleteScreens(),
            );
          },
        ),
        GoRoute(
          path: '/TenderIntent',
          name: 'TenderIntent',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => TenderIntentBloc(
                repository: context.read<TenderIntentRepo>(),
              ),
              child: const TenderIntentScreens(),
            );
          },
        ),
        GoRoute(
          path: '/PendingPOD',
          name: 'PendingPOD',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  PendingPodBloc(repository: context.read<PODRepo>()),
              child: PendingPodScreens(
                role: state.extra is DemoRole
                    ? state.extra! as DemoRole
                    : DemoUserSession.instance.activeRole,
              ),
            );
          },
        ),
        GoRoute(
          path: '/CapturePOD',
          name: 'CapturePOD',
          builder: (context, state) {
            final queryParameters = state.uri.queryParameters;
            final affectedQuantity = queryParameters['affectedQuantity'] ?? '4';
            final discrepancy = queryParameters['discrepancy'];
            return BlocProvider(
              create: (context) => CapturePodBloc(
                repository: context.read<CapturePodRepo>(),
                initialState: CapturePodState(
                  receivedQuantity: queryParameters['receivedQuantity'] ?? '',
                  discrepancyType: affectedQuantity == '0'
                      ? 'None'
                      : 'Shortage',
                  affectedQuantity: affectedQuantity,
                  skuRemarks: discrepancy ?? '4 cases missing at delivery.',
                ),
              ),
              child: CapturePodScreens(
                role: state.extra is DemoRole
                    ? state.extra! as DemoRole
                    : DemoUserSession.instance.activeRole,
                shipmentId: queryParameters['shipmentId'],
                orderId: queryParameters['orderId'],
                product: queryParameters['product'],
                shippedQuantity: queryParameters['shippedQuantity'],
                receivedQuantity: queryParameters['receivedQuantity'],
                affectedQuantity: queryParameters['affectedQuantity'],
                discrepancy: discrepancy,
              ),
            );
          },
        ),
        GoRoute(
          path: '/CapturePhotoFile',
          name: 'CapturePhotoFile',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  CapturePodBloc(repository: context.read<CapturePodRepo>()),
              child: CapturePhotosFileScreen(),
            );
          },
        ),
        GoRoute(
          path: '/ApprovalPod',
          name: 'ApprovalPod',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  ApprovalPodBloc(repository: context.read<PODRepo>()),
              child: ApprovalPodScreens(),
            );
          },
        ),
        GoRoute(
          path: '/SoPOD',
          name: 'SoPOD',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  SoPodBloc(repository: context.read<SoPodRepo>()),
              child: SoPodScreens(
                shipmentId: state.uri.queryParameters['shipmentId'],
                hub: state.uri.queryParameters['hub'],
                vehicle: state.uri.queryParameters['vehicle'],
                driver: state.uri.queryParameters['driver'],
                origin: state.uri.queryParameters['origin'],
                receiver: state.uri.queryParameters['receiver'],
                receiverPhone: state.uri.queryParameters['receiverPhone'],
                submission: state.uri.queryParameters['submission'],
                version: state.uri.queryParameters['version'],
                shipped: state.uri.queryParameters['shipped'],
                received: state.uri.queryParameters['received'],
                affected: state.uri.queryParameters['affected'],
                discrepancy: state.uri.queryParameters['discrepancy'],
              ),
            );
          },
        ),
        GoRoute(
          path: '/IndentAssignedWork',
          name: 'IndentAssignedWork',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => IndentAssignedWorkBloc(
                repository: context.read<IndentAssignedWorkRepo>(),
              ),
              child: IndentAssignedWorkScreens(
                showDetails: state.uri.queryParameters['view'] == 'details',
                indentId: state.uri.queryParameters['indentId'],
                tenderId: state.uri.queryParameters['tenderId'],
                shipmentId: state.uri.queryParameters['shipmentId'],
                origin: state.uri.queryParameters['origin'],
                destination: state.uri.queryParameters['destination'],
                cases: state.uri.queryParameters['cases'],
                status: state.uri.queryParameters['status'],
              ),
            );
          },
        ),
        GoRoute(
          path: '/VehiclePlacement',
          name: 'VehiclePlacement',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => VehiclePlacementBloc(
                repository: context.read<VehiclePlacementRepo>(),
              ),
              child: VehiclePlacementScreens(
                indentId: state.uri.queryParameters['indentId'],
                tenderId: state.uri.queryParameters['tenderId'],
                shipmentId: state.uri.queryParameters['shipmentId'],
                origin: state.uri.queryParameters['origin'],
                destination: state.uri.queryParameters['destination'],
                cases: state.uri.queryParameters['cases'],
              ),
            );
          },
        ),
        GoRoute(
          path: '/FreightInvoices',
          name: 'FreightInvoices',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => FreightInvoicesBloc(
                repository: context.read<FreightInvoicesRepo>(),
              ),
              child: FreightInvoicesScreens(),
            );
          },
        ),

        /* --------------- SONAM Routers ----------------- */
        GoRoute(
          path: '/gate-in',
          name: 'gateIn',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  GateInBloc(repository: context.read<GateInRepo>()),
              child: const GateInScreens(),
            );
          },
        ),
        GoRoute(
          path: '/gate-out',
          name: 'gateOut',
          builder: (context, state) {
            final initialState = state.extra == GateOutPage.readiness
                ? const GateOutState(
                    page: GateOutPage.readiness,
                    validationStatus: GateOutValidationStatus.match,
                  )
                : const GateOutState();
            return BlocProvider(
              create: (context) => GateOutBloc(
                repository: context.read<GateOutRepo>(),
                initialState: initialState,
              ),
              child: const GateOutScreens(),
            );
          },
        ),
        GoRoute(
          path: '/gate-report',
          name: 'gateReport',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  GateReportBloc(repository: context.read<GateReportRepo>()),
              child: const GateReportScreens(),
            );
          },
        ),
        GoRoute(
          path: '/docker-assignment',
          name: 'dockerAssignment',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => DockerAssignmentBloc(
                repository: context.read<DockerAssignmentRepo>(),
              ),
              child: const DockerAssignmentScreens(),
            );
          },
        ),
        GoRoute(
          path: '/unloading',
          name: 'unloading',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  UnloadingBloc(repository: context.read<UnloadingRepo>()),
              child: const UnloadingScreens(),
            );
          },
        ),
        GoRoute(
          path: '/loading-work',
          name: 'loadingWork',
          builder: (context, state) {
            return BlocProvider(
              create: (context) =>
                  LoadingWorkBloc(repository: context.read<LoadingWorkRepo>()),
              child: const LoadingWorkScreens(),
            );
          },
        ),
        GoRoute(
          path: '/quality-mismatch',
          name: 'qualityMismatch',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => QualityMismatchBloc(
                repository: context.read<QualityMismatchRepo>(),
              ),
              child: const QualityMismatchScreens(),
            );
          },
        ),
        GoRoute(
          path: '/ShippingStore',
          name: 'ShippingStore',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => ShippingStoreBloc(
                repository: context.read<ShippingStoreRepo>(),
              ),
              child: const ShippingStoreScreens(),
            );
          },
        ),
        GoRoute(
          path: '/AssignedApproval',
          name: 'AssignedApproval',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => AssignedApprovalBloc(
                repository: context.read<AssignedApprovalRepo>(),
              ),
              child: const AssignedApprovalScreens(),
            );
          },
        ),

        /* --------------------------- till here ------------------------*/
        GoRoute(
          path: '/home',
          name: 'roleHome',
          builder: (context, state) => const RoleHomeResolver(),
        ),
        GoRoute(
          path: '/home/:roleId',
          name: 'roleHomeForAssignedRole',
          builder: (context, state) =>
              RoleHomeResolver(roleId: state.pathParameters['roleId']),
        ),
      ],
    );
  }

  void dispose() {
    router.dispose();
  }
}
