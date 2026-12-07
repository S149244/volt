import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/app/router/app_router.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/features/assignedApproval/repository/assigned_approval_repo.dart';
import 'package:volt/features/acceptIndents_assignedWork/repository/indent_assigned_work_repo.dart';
import 'package:volt/features/capture_pod/repository/capture_pod_repo.dart';
import 'package:volt/features/completeShipment/repository/complete_shipment_repo.dart';
import 'package:volt/features/dockerAssignment/repository/docker_assignment_repo.dart';
import 'package:volt/features/driverCurrentTrip/repository/driver_current_trip_repo.dart';
import 'package:volt/features/driverActiveTrip/repository/driver_active_trip_repo.dart';
import 'package:volt/features/driverDestinationGateIn/repository/destination_gate_in_repo.dart';
import 'package:volt/features/driverDestinationGateOut/repository/destination_gate_out_repo.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_start_trip_repo.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_stop_trip_repo.dart';
import 'package:volt/features/driverTripSummary/repository/driver_trip_summary_repo.dart';
import 'package:volt/features/dristributorIncomingShipments/repository/incoming_shipments_repo.dart';
import 'package:volt/features/dristributorDestinationGateIn/repository/distributor_gate_in_repo.dart';
import 'package:volt/features/financeInvoiceReviews/repository/finance_invoice_review_repo.dart';
import 'package:volt/features/financialStatus/repository/financial_status_repo.dart';
import 'package:volt/features/freightInvoices/repository/freight_invoices_repo.dart';
import 'package:volt/features/gateIn/repository/gate_in_repo.dart';
import 'package:volt/features/gateOut/repository/gate_out_repo.dart';
import 'package:volt/features/gateReport/repository/gate_report_repo.dart';
import 'package:volt/features/globalSearch/repository/global_search_repo.dart';
import 'package:volt/features/loadingWork/repository/loading_work_repo.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';
import 'package:volt/features/podSO/repository/so_pod_repo.dart';
import 'package:volt/features/profileAndAbout/repository/profile_and_search_repo.dart';
import 'package:volt/features/reportAnIssue/repository/report_an_issue_repo.dart';
import 'package:volt/features/notification/repository/notification_repo.dart';
import 'package:volt/features/liveShipmentTracking/repository/live_tracking_repo.dart';
import 'package:volt/features/qualityMismatch/repository/quality_mismatch_repo.dart';
import 'package:volt/features/shipmentComplete/repository/shipment_complete_repo.dart';
import 'package:volt/features/shipmentTracking/repository/shipment_tracking_repo.dart';
import 'package:volt/features/shippingStore/repository/shippping_store_repo.dart';
import 'package:volt/features/tenderIntentTransporter/repository/tender_intent_repo.dart';
import 'package:volt/features/transitAlertTransporter/repository/transit_alert_repo.dart';
import 'package:volt/features/tenderDetailTransporter/repository/transporter_tender_repo.dart';
import 'package:volt/features/unloading/repository/unloading_repo.dart';
import 'package:volt/features/vehiclePlacement/repository/vehicle_placement_repo.dart';

class VoltApp extends StatefulWidget {
  const VoltApp({super.key});

  @override
  State<VoltApp> createState() => _VoltAppState();
}

class _VoltAppState extends State<VoltApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter();
  }

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /*    return MaterialApp.router(
      title: 'VOLT',
      debugShowCheckedModeBanner: false,
      routerConfig: _appRouter.router,
      theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Arial',
          scaffoldBackgroundColor: AppColors.white,
          colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,*/
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<GlobalSearchRepository>(
          create: (_) => GlobalSearchRepository(),
        ),

        RepositoryProvider<ProfileAndSearchRepo>(
          create: (_) => ProfileAndSearchRepo(),
        ),

        RepositoryProvider<FinanceInvoiceReviewRepo>(
          create: (_) => FinanceInvoiceReviewRepo(),
        ),

        RepositoryProvider<PODRepo>(create: (_) => PODRepo()),

        RepositoryProvider<FinancialStatusRepo>(
          create: (_) => FinancialStatusRepo(),
        ),

        RepositoryProvider<TransitAlertRepo>(create: (_) => TransitAlertRepo()),

        RepositoryProvider<TransporterTenderRepo>(
          create: (_) => TransporterTenderRepo(),
        ),

        RepositoryProvider<ShipmentTrackingRepo>(
          create: (_) => ShipmentTrackingRepo(),
        ),

        RepositoryProvider<ShipmentCompleteRepo>(
          create: (_) => ShipmentCompleteRepo(),
        ),

        RepositoryProvider<TenderIntentRepo>(create: (_) => TenderIntentRepo()),

        RepositoryProvider<CapturePodRepo>(create: (_) => CapturePodRepo()),

        RepositoryProvider<SoPodRepo>(create: (_) => SoPodRepo()),

        RepositoryProvider<IndentAssignedWorkRepo>(
          create: (_) => IndentAssignedWorkRepo(),
        ),

        RepositoryProvider<VehiclePlacementRepo>(
          create: (_) => VehiclePlacementRepo(),
        ),
        RepositoryProvider<FreightInvoicesRepo>(
          create: (_) => FreightInvoicesRepo(),
        ),
        RepositoryProvider<CompleteShipmentRepo>(
          create: (_) => CompleteShipmentRepo(),
        ),
        RepositoryProvider<DriverCurrentTripRepo>(
          create: (_) => DriverCurrentTripRepo(),
        ),
        RepositoryProvider<DriverActiveTripRepo>(
          create: (_) => DriverActiveTripRepo(),
        ),
        RepositoryProvider<DestinationGateInRepo>(
          create: (_) => DestinationGateInRepo(),
        ),
        RepositoryProvider<DestinationGateOutRepo>(
          create: (_) => DestinationGateOutRepo(),
        ),
        RepositoryProvider<DriverVlsiStartTripRepo>(
          create: (_) => DriverVlsiStartTripRepo(),
        ),
        RepositoryProvider<DriverVlsiStopTripRepo>(
          create: (_) => DriverVlsiStopTripRepo(),
        ),
        RepositoryProvider<DriverTripSummaryRepo>(
          create: (_) => DriverTripSummaryRepo(),
        ),
        RepositoryProvider<IncomingShipmentsRepo>(
          create: (_) => IncomingShipmentsRepo(),
        ),
        RepositoryProvider<DistributorGateInRepo>(
          create: (_) => DistributorGateInRepo(),
        ),
        RepositoryProvider<ReportAnIssueRepo>(
          create: (_) => ReportAnIssueRepo(),
        ),
        RepositoryProvider<NotificationRepo>(create: (_) => NotificationRepo()),
        RepositoryProvider<LiveTrackingRepo>(create: (_) => LiveTrackingRepo()),

        /* --------------------- Sonam Repos --------------------- */
        RepositoryProvider<QualityMismatchRepo>(
          create: (_) => QualityMismatchRepo(),
        ),
        RepositoryProvider<GateInRepo>(create: (_) => GateInRepo()),

        RepositoryProvider<GateOutRepo>(create: (_) => GateOutRepo()),

        RepositoryProvider<GateReportRepo>(create: (_) => GateReportRepo()),

        RepositoryProvider<DockerAssignmentRepo>(
          create: (_) => DockerAssignmentRepo(),
        ),

        RepositoryProvider<LoadingWorkRepo>(create: (_) => LoadingWorkRepo()),

        RepositoryProvider<UnloadingRepo>(create: (_) => UnloadingRepo()),

        RepositoryProvider<ShippingStoreRepo>(
          create: (_) => ShippingStoreRepo(),
        ),

        RepositoryProvider<AssignedApprovalRepo>(
          create: (_) => AssignedApprovalRepo(),
        ),
      ],
      child: MaterialApp.router(
        title: 'VOLT',
        debugShowCheckedModeBanner: false,
        routerConfig: _appRouter.router,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Arial',
          scaffoldBackgroundColor: AppColors.white,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
        ),
      ),
    );
  }
}
