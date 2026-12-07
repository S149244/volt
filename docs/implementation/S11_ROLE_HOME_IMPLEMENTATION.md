# VOLT S-11 role-specific home dashboards

## Design source

The role dashboards in this patch are implemented from the exact Figma page supplied for VOLT:

[Volt App — Copy · 09 — Connected role journeys · v1.2](https://www.figma.com/design/KrvEcJ9PQzKuW5dSgxCZmu/Volt-App--Copy-?node-id=2102-16936)

The S-11 frames used are:

| S-11 dashboard | Figma node |
|---|---:|
| Driver | `2102:19753` |
| Transporter / Coordinator | `2102:19777` |
| Distributor | `2102:19826` |
| Security Guard | `2102:19857` |
| Checker | `2102:19876` |
| Shipping / Store | `2102:19894` |
| Transportation Planner | `2102:19922` |
| VBL Finance | `2102:19953` |
| VBL / RJ Corp OTM Approver | `2102:19988` |
| Authorised VBL Business User | `2102:20006` |

Earlier S-11 frame IDs from the separate "02 — Application entry, authentication and shared navigation" page are not the reference for this implementation.

## S-11 content implemented

- **Driver:** Your workload, assigned active trips, VISI trips awaiting start, PODs pending submission, Trip details and Report an issue.
- **Transporter / Coordinator:** Your workload, Open indents, Active shipments, Pending PODs, POD reviews pending, Open Spot Bids, Accepted Indents, Freight Invoices and Completed shipments.
- **Distributor:** Your workload, Expected deliveries, PODs awaiting approval, PODs pending submission and Completed Shipments.
- **Security Guard:** Gate operations hero panel and Gate Reporting, Gate-In and Gate-Out.
- **Checker:** Assigned activities hero panel and Dock Arrival & Inspection, Loading Activity and Unloading Activity.
- **Shipping / Store:** Dispatch actions pending, Shipments, Tracking, POD visibility, Quantity mismatch status, the OTM quantity-workflow banner and Alerts and history.
- **Transportation Planner:** Assigned transit alerts, Tenders / Indents, Shipment tracking, Completed shipments and OTM web access.
- **VBL Finance:** Invoices awaiting review, Spot approvals pending, POD status, Debit / credit notes, Financial status, Completed shipments and the Payment status notice.
- **VBL / RJ Corp OTM Approver:** Approval requests pending and the No quantity decisions here notice.
- **Authorised VBL Business User:** No assigned actions read-only state and View shipment, POD visibility and Discrepancy summary.

Counts and example values are synthetic demonstration values from the design. They are not live OTM data.

## Routing after onboarding

The active demo journey is:

`Authentication → S-08 Location Consent and OS permissions → S-09 Privacy and Data Consent and sequential Camera / Photos-Files / Notifications requests → S-11 role resolver`

S-10 / Device Check is intentionally skipped. Permission results are retained in the in-memory `DemoUserSession` for the current app session.

## Role mapping

- Driver OTP maps to Driver.
- OTM username/password mock accounts map to Transporter / Coordinator, Distributor, Security Guard or Checker.
- Simulated VBL SSO identities map to Shipping / Store, Transportation Planner, VBL Finance, VBL / RJ Corp OTM Approver or Authorised VBL Business User.
- The multi-role demo identity retains the role chooser so both assigned workspaces can be exercised. It lists only the roles attached to that mock identity; the role resolver rejects a role ID not assigned to the identity.

Mock account IDs and credentials are documented in [DEMO_TEST_ACCOUNTS.md](../DEMO_TEST_ACCOUNTS.md).

## UI and interaction scope

The dashboards use a shared responsive shell for the Figma app bar/search affordance, scrollable content area, and Home / Notifications / Profile navigation. Each S-11 role retains its own Figma-specific workload and action-card arrangement. Workload count cards and module/action cards currently open prototype feedback where the downstream workflow screen is not implemented; they do not represent completed OTM transactions.

The app uses the project's Arial typography configuration in place of Figma's Arimo font, preserving the existing project-wide font requirement. The Figma reference canvas is 390 × 844; the Flutter content remains scrollable and uses responsive two-column/full-width cards at other widths.

## Source files

- `lib/core/session/demo_user_session.dart` — in-memory authenticated identity, assigned roles, selected role and S-09 permission-result storage.
- `lib/core/mock_data/mock_demo_accounts.dart` — seeded OTM and VBL mock identities.
- `lib/features/home/presentation/screens/role_home_screen.dart` — S-11 resolver, shared shell and role-specific dashboard layouts.
- `lib/app/router/app_router.dart` — `/home` and `/home/:roleId` routes; no active S-10 route.

## Figma assets reused

The search, Home, Notifications and Profile icons are exported SVG vectors from the VOLT reusable navigation components in the same Figma file (component nodes `4:2228`, `4:2234`, `4:2239` and `4:2243`). They are stored locally under `assets/icons/svg/navigation/`; no temporary Figma asset URL is used at runtime. The project already includes `flutter_svg` and declares this asset directory in `pubspec.yaml`.
