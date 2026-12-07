# VOLT mock demo accounts — S-11 role home testing

These accounts exist only in the mock identity repositories bundled with this Flutter prototype. They are not real employee, Driver, Distributor, Transporter, or OTM credentials and must never be used against production services.

After successful authentication, every account follows the shared onboarding sequence: S-08 Location Consent → native location permissions → S-09 Privacy and Data Consent → Camera, Photos/Files and Notifications permission requests → the account's authorised S-11 home. S-10 is intentionally skipped in this demo.

## Driver OTP

| Role | Mobile number | OTP |
|---|---|---|
| Driver — Rakesh Kumar | `9876541234` | `246810` |

The mock expired-OTP scenario remains `000000`.

## Username and password demo accounts

Select an account using **Demo OTM account (testing only)** on S-04 in debug builds, or enter the username/password manually. The Security Guard fixture represents the shared plant login specified for the guard duty; it is routed through this consolidated mock username/password screen for the present prototype.

| Role | Username | Password |
|---|---|---|
| Transporter / Coordinator | `northline.transport` | `VOLTdemo123` |
| Distributor | `jaipur.distributor` | `VOLTdemo123` |
| Security Guard (shared plant login) | `gno.guard` | `GateDemo123` |
| Checker | `gno.checker` | `VOLTdemo123` |

Existing failure-scenario usernames remain available: `locked.user`, `inactive.user`, and `network.user`. Use any non-empty password to exercise their locked, inactive, and network-failure outcomes respectively; they are not assigned S-11 roles.

## VBL SSO demo identities

VBL SSO does not collect a corporate password. In debug builds, select **Demo VBL identity (testing only)** on S-03. The selected mock identity is applied only after the simulated identity-provider hand-off is successful.

| Role | Demo identity |
|---|---|
| Shipping / Store | `shipping.store@vbl.demo` |
| Transportation Planner | `planner@vbl.demo` |
| VBL Finance | `finance@vbl.demo` |
| VBL / RJ Corp OTM Approver | `otm.approver@vbl.demo` |
| Authorised VBL Business User (read-only) | `business.user@vbl.demo` |
| Multiple authorised roles — Shipping / Store + Transportation Planner | `multi.role@vbl.demo` |

The multi-role identity opens the Figma S-11 authorised-role chooser. It exposes only the two roles assigned to that mock identity.

## Demo-data boundary

Dashboard examples such as shipment `SHP-100245`, vehicle `HR 55 AB 1234`, Rakesh Kumar, shipment counts, invoice counts, and KPI figures are synthetic Figma prototype records. Home-screen cards currently demonstrate presentation and role-scoped navigation only; many downstream business modules still show a prototype message pending their own implementation and OTM integration.
