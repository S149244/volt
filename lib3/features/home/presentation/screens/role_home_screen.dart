import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/constants/app_Icons.dart';

import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

/// Resolves S-11 from the roles returned by the mock identity provider.
/// A user with multiple assigned roles is shown the role workspace chooser.
class RoleHomeResolver extends StatelessWidget {
  const RoleHomeResolver({super.key, this.roleId});

  final String? roleId;

  @override
  Widget build(BuildContext context) {
    final DemoAuthenticatedUser? user = DemoUserSession.instance.user;
    if (user == null) return const _MissingDemoSessionScreen();

    if (roleId == null && user.roles.length > 1) {
      return MultiRoleHomeScreen(user: user);
    }

    final DemoRole? role = roleId == null
        ? user.roles.first
        : _roleFromId(user, roleId!);
    if (role == null) return const _UnauthorisedRoleScreen();

    DemoUserSession.instance.selectRole(role);
    return RoleHomeScreen(user: user, role: role);
  }

  DemoRole? _roleFromId(DemoAuthenticatedUser user, String id) {
    for (final DemoRole role in user.roles) {
      if (role.id == id) return role;
    }
    return null;
  }
}

/// Role chooser for the seeded multi-role demonstration account.
/// Only roles returned for this identity are shown; this is not impersonation.
class MultiRoleHomeScreen extends StatelessWidget {
  const MultiRoleHomeScreen({super.key, required this.user});

  final DemoAuthenticatedUser user;

  @override
  Widget build(BuildContext context) {
    return _HomeShell(
      title: 'Multiple authorised roles',
      scope: 'Greater Noida',
      onSearch: () => _showModuleMessage(context, 'Global search'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Your authorised roles'),
          const SizedBox(height: 16),
          Text(
            'Your account has ${_roleNames(user.roles)} access. Choose the authorised workspace you need.',
            style: AppTypography.body,
          ),
          const SizedBox(height: 16),
          ...user.roles.map(
            (role) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OutlinedActionCard(
                title: role.displayName,
                subtitle: '${role.scopeLabel} • authorised role tile',
                onTap: () => context.go('/home/${role.id}'),
              ),
            ),
          ),
          const _InfoPanel(
            title: 'No role impersonation',
            message:
                'Only these OTM-authorised roles are offered to this account.',
          ),
        ],
      ),
    );
  }

  String _roleNames(List<DemoRole> roles) {
    if (roles.length == 2) {
      return '${roles.first.displayName} and ${roles.last.displayName}';
    }
    return roles.map((role) => role.displayName).join(', ');
  }
}

/// S-11 v1.2 role-specific home dashboard.
/// Layout and workload cards are based on the exact frames in the supplied
/// Figma page "09 — Connected role journeys · v1.2" (node 2102:16936).
class RoleHomeScreen extends StatelessWidget {
  const RoleHomeScreen({super.key, required this.user, required this.role});

  final DemoAuthenticatedUser user;
  final DemoRole role;

  @override
  Widget build(BuildContext context) {
    return _HomeShell(
      title: role.homeTitle,
      scope: role.scopeLabel,
      onSearch: () => {
        context.push('/global-search'),
      }, //_showModuleMessage(context, 'Global search'),
      content: _roleContent(context),
    );
  }

  Widget _roleContent(BuildContext context) {
    return switch (role) {
      DemoRole.driver => _driverHome(context),
      DemoRole.transporter => _transporterHome(context),
      DemoRole.distributor => _distributorHome(context),
      DemoRole.securityGuard => _securityGuardHome(context),
      DemoRole.checker => _checkerHome(context),
      DemoRole.shippingStore => _shippingStoreHome(context),
      DemoRole.transportationPlanner => _plannerHome(context),
      DemoRole.vblFinance => _financeHome(context),
      DemoRole.otmApprover => _approverHome(context),
      DemoRole.vblBusinessUser => _businessUserHome(context),
    };
  }

  Widget _driverHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Your assigned trips and PODs · Tap a count to open',
    metrics: [
      _MetricData(
        '1',
        'Assigned active trips',
        onTap: (value) => context.push('/DriverCurrentTrip'),
      ),
      _MetricData(
        '1',
        'VISI trips awaiting start',
        onTap: (value) => context.push('/DriverVlsiStartTrip'),
      ),
      _MetricData(
        '2',
        'PODs pending submission',
        fullWidth: true,
        onTap: (value) => context.push('/PendingPOD', extra: DemoRole.driver),
      ),
    ],
    tools: [
      _ToolCardData(
        'Trip details',
        'Assigned work only',
        onTap: (value) => context.push('/DriverCurrentTrip'),
      ),
      _ToolCardData(
        'Report an issue',
        'Breakdown or accident',
        onTap: ((value) => {
          context.push(
            '/ReportAnIssue',
            extra: const {
              'shipmentId': 'SHP-100245',
              'tripId': 'TRP-240518-01',
              'route': 'Greater Noida → Jaipur Hub',
              'reporter': 'Rakesh Kumar',
            },
          ),
        }),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
  );

  Widget _transporterHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Your authorised carrier work · Tap a count to open',
    metrics: [
      _MetricData(
        '2',
        'Open indents',
        onTap: (v) => {context.push('/TenderIntent')},
      ),
      _MetricData(
        '3',
        'Active shipments',
        onTap: (v) => context.push('/ShipmentTracking', extra: role),
      ),
      _MetricData(
        '3',
        'Pending PODs',
        onTap: (v) => {context.push('/PendingPOD')},
      ),
      _MetricData(
        '2',
        'POD reviews pending',
        onTap: (v) => {context.push('/ApprovalPod')},
      ),
    ],
    tools: [
      _ToolCardData('Open Spot Bids', 'Carrier-assigned Spot opportunities'),
      _ToolCardData(
        'Accepted Indents',
        'Final assignment status',
        onTap: (v) => {context.push('/IndentAssignedWork')},
      ),
      _ToolCardData(
        'Freight Invoices',
        '7 invoices · 2 need attention',
        onTap: (v) => {context.push('/FreightInvoices')},
      ),
      _ToolCardData(
        'Completed shipments',
        'Latest three data dates',
        onTap: (v) => context.push('/CompleteShipment'),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
  );

  Widget _distributorHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Jaipur Hub · Deliveries and SO POD actions',
    metrics: [
      _MetricData(
        '2',
        'Expected deliveries',
        onTap: (v) => context.push('/IncomingShipments'),
      ),
      _MetricData(
        '2',
        'PODs awaiting approval',
        onTap: (v) => {context.push('/ApprovalPod')},
      ),
      _MetricData(
        '2',
        'PODs pending submission',
        fullWidth: true,
        onTap: (v) => {context.push('/PendingPOD')},
      ),
    ],
    tools: [
      _ToolCardData(
        'Completed Shipments',
        'Delivery and POD history',
        fullWidth: true,
        onTap: (value) =>
            context.push('/CompleteShipment', extra: DemoRole.distributor),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
  );

  Widget _securityGuardHome(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _HeroCard(
        eyebrow: 'Greater Noida • gate operations',
        title: 'Choose your duty',
        details: [
          'Select an activity to view and complete your pending tasks.',
        ],
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Gate Reporting',
        subtitle: 'Documents and pre-entry checks',
        onTap: () => context.push('/gate-report'),
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Gate-In',
        subtitle: 'Tare weight and vehicle entry',
        onTap: () => context.push('/gate-in'),
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Gate-Out',
        subtitle: 'Dispatch checks and vehicle exit',
        onTap: () => context.push('/gate-out'),
      ),
    ],
  );

  Widget _checkerHome(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _HeroCard(
        eyebrow: 'Greater Noida • loading area',
        title: 'Your assigned activities',
        details: [
          'Dock arrival, loading and unloading reviews assigned to you.',
        ],
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Dock Arrival & Inspection',
        subtitle: '6 shipments · Arrival and safety checks',
        onTap: () => context.push('/docker-assignment'),
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Loading Activity',
        subtitle: '4 ready · Inspection accepted',
        onTap: () => context.push('/loading-work'),
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'Unloading Activity',
        subtitle: '2 completed · Review unloading records',
        onTap: () => context.push('/unloading'),
      ),
    ],
  );

  Widget _shippingStoreHome(BuildContext context) => _WorkloadHome(
    // subtitle: 'Greater Noida · Your permitted dispatch actions',
    subtitle: 'Greater Noida · Your dispatch tasks',
    metrics: [
      _MetricData(
        '1',
        'Dispatch actions pending',
        fullWidth: true,
        onTap: (v) => context.push('/ShippingStore'),
      ),
    ],
    tools: [
      _ToolCardData(
        'Shipments',
        'Authorised plant records',
        fullWidth: true,
        onTap: (value) => context.push('/ShipmentTracking', extra: role),
      ),
      // _ToolCardData(
      //   'Tracking',
      //   'Shipment milestones',
      //   onTap: (v) => context.push('/ShipmentTracking', extra: role),
      // ),
      _ToolCardData(
        'POD visibility',
        'Role-masked evidence',
        fullWidth: true,
        onTap: (v) => context.push('/POD'),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
    footer: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OutlinedActionCard(
          title: 'Quantity mismatch status',
          // subtitle: 'Correction/approval remains in OTM',
          subtitle: 'View status here. Correct or approve in OTM.',
          onTap: () => context.push('/quality-mismatch'),
        ),
        // const SizedBox(height: 16),
        // const _InfoPanel(
        //   title: 'Quantity workflow stays in OTM',
        //   message: 'Open the assigned Shipping task to view correction status.',
        // ),
        // const SizedBox(height: 16),
        // _OutlinedActionCard(
        //   title: 'Alerts and history',
        //   subtitle: 'Authorised three-day mobile window',
        //   onTap: () => _showModuleMessage(context, 'Alerts and history'),
        // ),
      ],
    ),
  );

  Widget _plannerHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Assigned alerts · Planning and placement remain in OTM',
    metrics: [
      _MetricData(
        '1',
        'Assigned transit alerts',
        fullWidth: true,
        onTap: (v) => {context.push('/TransitAlert')},
      ),
    ],
    tools: [
      _ToolCardData(
        'Tenders / Indents',
        'Authorised visibility',
        onTap: (value) => context.push('/TransporterTender'),
      ),
      _ToolCardData(
        'Shipment tracking',
        'Route and vehicle location',
        onTap: (value) => context.push('/ShipmentTracking', extra: role),
      ),
      _ToolCardData(
        'Completed shipments',
        'Authorised history window',
        fullWidth: true,
        onTap: (value) => context.push('/ShipmentComplete'),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
    footer: _OutlinedActionCard(
      title: 'OTM web access',
      subtitle: 'Assigned tasks · Today',
      onTap: () => _showModuleMessage(context, 'OTM web access'),
    ),
  );

  Widget _financeHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Assigned Finance reviews · Approval is not payment',
    metrics: [
      _MetricData(
        '7',
        'Invoices awaiting review',
        onTap: (v) => context.push('/financeInvoiceReview'),
      ),
      _MetricData(
        '3',
        'Spot approvals pending',
        onTap: (value) => _showModuleMessage(context, value),
      ),
    ],
    tools: [
      _ToolCardData(
        'POD status',
        'Route-specific review/transfer',
        onTap: (_) => context.push('/POD'),
      ),
      _ToolCardData(
        'Debit / credit notes',
        'Reference and evidence',
        onTap: (value) => _showModuleMessage(context, value),
      ),
      _ToolCardData(
        'Financial status',
        '7 invoices pending · 3 Spot bids awaiting decision',
        onTap: (value) => context.push('/FinancialStatus'),
      ),
      _ToolCardData('Completed shipments', 'Authorised history'),
    ],
    onTap: (label) => _showModuleMessage(context, label),
    footer: const _InfoPanel(
      title: 'Payment status',
      message: 'Invoice approval does not imply posting or settlement.',
    ),
  );

  Widget _approverHome(BuildContext context) => _WorkloadHome(
    subtitle: 'Only decisions assigned to you by the OTM workflow',
    metrics: [
      _MetricData(
        '1',
        'Approval requests pending',
        fullWidth: true,
        onTap: (v) => context.push('/AssignedApproval'),
      ),
    ],
    onTap: (label) => _showModuleMessage(context, label),
    footer: const _InfoPanel(
      title: 'No quantity decisions here',
      message: 'Quantity-mismatch correction and approval remain in OTM.',
    ),
  );

  Widget _businessUserHome(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionTitle('Your workload'),
      const SizedBox(height: 16),
      const _ReadOnlyWorkloadCard(
        title: 'No actions available',
        message: 'You can view shipment, POD, and discrepancy details. Approval and submission actions are not available for your role.',
      ),
      const SizedBox(height: 16),
      _sectionTitle('Your read-only workspace'),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'View shipment',
        subtitle: 'View the latest shipment status and details',
        onTap: () => context.push('/ShipmentTracking', extra: role),
        minHeight: 110,
      ),
      const SizedBox(height: 16),
      _OutlinedActionCard(
        title: 'POD visibility',
        subtitle: 'View POD receipt and transfer status',
        onTap: () => context.push('/POD'),
      ),
      // const SizedBox(height: 16),
      // _OutlinedActionCard(
      //   title: 'Discrepancy summary',
      //   subtitle: 'View shipment and delivery differences',
      //   onTap: () => _showModuleMessage(context, 'Discrepancy summary'),
      //   minHeight: 110,
      // ),
    ],
  );
}

class _WorkloadHome extends StatelessWidget {
  const _WorkloadHome({
    required this.subtitle,
    this.metrics = const <_MetricData>[],
    this.tools = const <_ToolCardData>[],
    required this.onTap,
    this.footer,
  });

  final String subtitle;
  final List<_MetricData> metrics;
  final List<_ToolCardData> tools;
  final ValueChanged<String> onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Your workload'),
        const SizedBox(height: 16),
        Text(subtitle, style: AppTypography.caption),
        if (metrics.isNotEmpty) ...[
          const SizedBox(height: 16),
          _MetricGrid(metrics: metrics, onTap: onTap),
        ],
        if (tools.isNotEmpty) ...[
          const SizedBox(height: 16),
          _sectionTitle('More tools'),
          const SizedBox(height: 16),
          _ToolGrid(tools: tools, onTap: onTap),
        ],
        if (footer != null) ...[const SizedBox(height: 16), footer!],
      ],
    );
  }
}

class _MetricData {
  const _MetricData(
    this.value,
    this.label, {
    this.fullWidth = false,
    required this.onTap,
  });

  final String value;
  final String label;
  final bool fullWidth;
  final ValueChanged<String> onTap;
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics, required this.onTap});

  final List<_MetricData> metrics;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 16;
        final double halfWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: metrics.asMap().entries.map((entry) {
            final int index = entry.key;
            final _MetricData metric = entry.value;
            final bool spansRow =
                metric.fullWidth ||
                (metrics.length.isOdd && index == metrics.length - 1);
            return SizedBox(
              width: spansRow ? constraints.maxWidth : halfWidth,
              height: 140,
              child: _MetricCard(
                value: metric.value,
                label: metric.label,
                onTap: () => metric.onTap(metric.label),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 36,
                  height: 40 / 36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: AppTypography.label.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCardData {
  const _ToolCardData(
    this.title,
    this.subtitle, {
    this.fullWidth = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool fullWidth;
  final ValueChanged<String>? onTap;
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid({required this.tools, required this.onTap});

  final List<_ToolCardData> tools;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 12;
        final double halfWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: 16,
          children: tools.map((tool) {
            return SizedBox(
              width: tool.fullWidth ? constraints.maxWidth : halfWidth,
              child: _ToolCard(
                title: tool.title,
                subtitle: tool.subtitle,
                onTap: () => (tool.onTap ?? onTap)(tool.title),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: AppTypography.label.copyWith(color: AppColors.slate),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({
    required this.title,
    required this.scope,
    required this.content,
    required this.onSearch,
  });

  final String title;
  final String scope;
  final Widget content;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).viewPadding.top;
    final double statusAreaRemainder = topInset < 40 ? 40 - topInset : 0;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: statusAreaRemainder),
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          scope,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Search',
                    onPressed: onSearch,
                    icon: SvgPicture.asset(
                      AppIcons.voltSearch,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: AppColors.mist,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
            const _HomeBottomNavigation(),
          ],
        ),
      ),
    );
  }
}

class _HomeBottomNavigation extends StatelessWidget {
  const _HomeBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      height: 72,
      child: Row(
        children: [
          _BottomItem(
            assetPath: AppIcons.voltHome,
            label: 'Home',
            selected: true,
          ),
          _BottomItem(
            assetPath: AppIcons.voltNotifications,
            label: 'Notifications',
            onTap: () => context.push('/Notifications'),
          ),
          _BottomItem(
            assetPath: AppIcons.voltProfile,
            label: 'Profile',
            onTap: () => {
              context.push('/profile'),
            }, //_showModuleMessage(context, 'Profile'),
          ),
        ],
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.assetPath,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String assetPath;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.slate;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(assetPath, width: 24, height: 24),
              const SizedBox(height: 4),
              Text(label, style: AppTypography.label.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.eyebrow,
    required this.title,
    required this.details,
  });

  final String eyebrow;
  final String title;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: AppTypography.label.copyWith(color: AppColors.aqua),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTypography.section.copyWith(color: AppColors.white),
          ),
          const SizedBox(height: 16),
          ...details.map(
            (detail) => Padding(
              padding: const EdgeInsets.only(bottom: 0),
              child: Text(
                detail,
                style: AppTypography.body.copyWith(color: AppColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlinedActionCard extends StatelessWidget {
  const _OutlinedActionCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.minHeight = 90,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey, width: 1),
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.slate,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 28,
                  color: AppColors.navy,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.grey),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.navy, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: AppTypography.label.copyWith(color: AppColors.slate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyWorkloadCard extends StatelessWidget {
  const _ReadOnlyWorkloadCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.section.copyWith(
              color: AppColors.white,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              message,
              style: AppTypography.label.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _sectionTitle(String value) => Text(
  value,
  style: AppTypography.section.copyWith(color: AppColors.charcoal),
);

void _showModuleMessage(BuildContext context, String module) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$module is available in the functional demo workflow.'),
    ),
  );
}

class _MissingDemoSessionScreen extends StatelessWidget {
  const _MissingDemoSessionScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 40, color: AppColors.navy),
              const SizedBox(height: 16),
              Text('Sign-in session unavailable', style: AppTypography.section),
              const SizedBox(height: 8),
              Text(
                'Return to sign-in and authenticate again.',
                style: AppTypography.body,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/sign-in'),
                child: const Text('Back to sign-in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnauthorisedRoleScreen extends StatelessWidget {
  const _UnauthorisedRoleScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 40,
                color: AppColors.navy,
              ),
              const SizedBox(height: 16),
              Text('Access unavailable', style: AppTypography.section),
              const SizedBox(height: 8),
              Text(
                'This role is not assigned to your account.',
                style: AppTypography.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
