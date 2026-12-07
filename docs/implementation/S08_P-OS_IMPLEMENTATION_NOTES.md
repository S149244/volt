# VOLT S-08 / S-09 permission implementation notes

## Design source

Figma reference: [VOLT App — connected role journeys, page 09](https://www.figma.com/design/KrvEcJ9PQzKuW5dSgxCZmu/Volt-App--Copy-?node-id=2102-16936)

The Figma file remains the visual/source reference. The interaction sequence below incorporates the user's subsequent direction to remove the standalone location-rationale and other-permissions pages.

## Authentication hand-off

1. Driver OTP, OTM credentials and VBL SSO all use the same post-authentication action: **Continue to location consent**.
2. The button navigates to S-08. Authentication behaviour and credential validation are otherwise unchanged.

## S-08 — Location consent

1. S-08 records the in-app location-data consent separately from native OS permissions.
2. After the user accepts the in-app consent and taps **Continue to OS permission**, VOLT invokes the native OS permission gateway directly. There is no intermediate Flutter location-rationale page.
3. The native gateway requests foreground location first and Always/background location as part of the same one-time S-08 sequence.
4. Android 11+ may require an app-Location-Settings hand-off for **Allow all the time**. iOS may stage the Always upgrade after When In Use. The OS owns the native permission UI.
5. The request-started marker is persisted before the native request. Subsequent app entry/resume/re-check actions inspect permission status only and do not launch another location prompt.
6. S-09 remains gated on saved S-08 consent and current foreground + Always/background access.

## S-09 — Privacy and data consent and other permissions

1. The user selects the S-09 acknowledgement checkbox and taps **I agree**. VOLT records the privacy acknowledgement as before.
2. After acknowledgement is recorded, the primary action changes to **Next**.
3. Tapping **Next** requests permissions sequentially, in this order: Camera, Photos/Files, Notifications.
4. The app remains on S-09 while each native OS request is active. It starts the next request only after the previous request has returned.
5. Granted, limited, denied, permanently denied, restricted and request-error results are recorded independently. A denial or request error does not stop the remaining requests and does not block navigation.
6. Only after all three categories have been handled does VOLT navigate directly to the role resolver for S-11. S-10 is intentionally skipped in the current demo.
7. The standalone **Other Required Permissions** summary page and its prototype-only dialogs are no longer part of the live journey. Microphone/Audio is not requested.
8. Phone calling uses the reusable `PhoneDialer` service and `PhoneDialerButton` widget to hand a supplied number to the native dialler using a `tel:` URI. VOLT does not request phone-state or direct-call permissions; the user starts the call in the dialler. This source snapshot has no operational contact-details screen or contact-number data, so the reusable call action is ready to place on contact rows when those screens are integrated.

## S-11 role resolution

After S-09, the role resolver uses the mock identity selected during authentication. Driver OTP resolves to Driver; OTM credentials resolve to Transporter / Coordinator, Distributor, Security Guard or Checker; VBL SSO resolves to Shipping / Store, Transportation Planner, VBL Finance, VBL / RJ Corp OTM Approver, Authorised VBL Business User, or the multi-role chooser. The multi-role chooser lists only roles attached to that mock identity. A URL containing a role ID that is not assigned to the active identity is rejected. S-10/device check is not part of this prototype route.

## Platform permission configuration

- Android: foreground/background location, camera, image/photos media access (including legacy storage compatibility through API 32), and notifications.
- iOS: location When In Use + Always, camera, photos and notifications.
- Microphone/audio usage descriptions and Android RECORD_AUDIO permission are removed.
- No READ_PHONE_STATE or CALL_PHONE permission is added.

## Validation

Run `flutter analyze` and `flutter test` on the project after extracting the patch. Verify each mock account against the role in `DEMO_TEST_ACCOUNTS.md` and check the S-11 dashboards against the Figma role frames. Also verify native permission behaviour on physical Android and iOS devices; widget tests cannot prove the actual OS dialog sequence or Settings hand-off.
