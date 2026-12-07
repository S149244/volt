# VOLT — Figma page 9 source map for S-08 / S-09

**Source file:** `KrvEcJ9PQzKuW5dSgxCZmu`  
**Source page:** `09 — Connected role journeys · v1.2`  
**Page node:** `2102:16936`

Figma remains the visual/source reference for the screens. The runtime interaction sequence below follows the user's later decisions where they intentionally differ from the original page-9 mockups.

## S-08 — Location consent and OS permissions

- `2102:18909` — Consent required
- `2102:18961` — Consent accepted
- `2102:19013` — Native OS request pending
- `2102:19065` — Consent declined
- `2102:19117` — OS permission denied
- `2102:19170` — Location access granted

The in-app location-data consent and checkbox remain separate from native OS permission state. The user has directed that tapping **Continue to OS permission** should launch the native location permission flow directly, without the separate rationale screen at `2156:15774` / `2156:15836`.

## S-09 — Privacy and data-processing notice

- `2102:19222` — Notice required
- `2102:19272` — Acknowledgement pending
- `2102:19323` — Acknowledgement received
- `2102:19374` — Acknowledgement failed
- `2111:13225` — Consent selected

The notice, privacy policy link and acknowledgement remain on S-09. Following successful acknowledgement, the action is **Next**. It starts sequential native permission requests for Camera, Photos/Files and Notifications. The screen remains visible until all three requests return; the result of each is captured even when denied.

## Removed standalone P-OS pages

- `2156:15774` — Android 14 location rationale (not shown in the revised flow)
- `2156:15836` — iOS 17 location rationale (not shown in the revised flow)
- `2310:19708` — Other Required Permissions summary (not shown in the revised flow)

The native operating system still owns all actual permission dialogs and Settings screens. The former Other Required Permissions page's prototype-only dialogs have been replaced by runtime `permission_handler` calls from S-09.

## Permission categories and call hand-off

- Requested in sequence: Camera, Photos/Files, Notifications.
- Not requested: Microphone/Audio.
- Phone: a reusable `PhoneDialerButton` opens the native dialler with a `tel:` URI when supplied a number; no direct-call or phone-state permission is requested. The current source snapshot has no contact-details UI to wire it to yet.

## Explicit location permission decision

The user requires both foreground and Always/background location access during the one-time S-08 onboarding journey. This overrides the earlier assumption that Always access should be deferred to an active-trip stage. Android's Settings hand-off and iOS's staged Always upgrade remain part of S-08 where the platform requires them.
