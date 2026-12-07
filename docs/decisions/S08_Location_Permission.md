# S-08 location permission requirement — clarification for the next SDD revision

**Decision owner:** VOLT business/product owner (explicit clarification in the implementation discussion)  
**Applies to:** S-08, S-09 and subsequent authenticated VOLT usage  
**Design source:** Figma page 9, `09 — Connected role journeys · v1.2`

## Decision

VOLT must obtain both:

1. Foreground location access (`While using the app` / `When In Use`); and
2. Always/background location access (`Allow all the time` / `Always`).

Both permission levels are mandatory and must be completed during the same one-time S-08 onboarding journey. **S-09 must not be displayed or entered unless the user has accepted the in-app Location Data Consent and the OS confirms both foreground and Always/background location access.**

Granting Always/background permission establishes the OS capability only. It does not authorise continuous collection at all times. VOLT must collect location only for the authorised business purpose and when the user role/activity requires it, in accordance with the exact page-9 consent text and the approved privacy policy.

## Platform-native sequence

The app must invoke real native permission APIs; it must not simulate the system permission UI.

- **Android 10 and earlier:** the OS may offer an `Allow all the time` choice in its native location permission UI.
- **Android 11 and later:** the first runtime permission dialog does not offer `Allow all the time`. The user must open VOLT's app Location Settings and enable `Allow all the time`. This Settings hand-off remains part of S-08; after returning, VOLT re-checks the OS status. The user remains on S-08 until the Always permission is granted.
- **iOS:** VOLT requests `When In Use` and then `Always` authorization within S-08. Core Location may present its own staged native prompts. The app must verify `authorizedAlways` before continuing.

The initial native permission sequence is initiated once from S-08. If the user declines either OS stage, VOLT remains in S-08 and does not allow entry to S-09. After that first request sequence, S-08 may open device Settings and re-check permission status, but it must not launch the native permission request a second time. There is no automatic permission prompt when entering S-09 or when using a later operational screen.

## Subsequent use

- On app start/resume/login, VOLT checks the saved in-app consent and the current OS permission status.
- These checks must not automatically trigger another OS permission dialog.
- If Always/background access has been revoked, VOLT returns the user to S-08 and blocks S-09/operational access until access is restored through device Settings. A retry action in S-08 re-checks status only; it does not launch another native permission request.
- Once Always/background access is granted, subsequent screens do not request location permission again.
- OS permission state is not sent to OTM as an operational transaction.
- Permission approval does not prove that Device Location Services are enabled or that a usable GPS fix exists. GPS/service availability remains a separate check.

## Suggested SDD v3.16 wording for S-08

> Obtain the user's in-app location-data consent and mandatory OS foreground plus Always/background location permission during the one-time S-08 onboarding flow. Invoke the native foreground permission request first, then complete the platform-required Always/background step before allowing progression. On Android 11 and later, guide the user to VOLT's app Location Settings to select `Allow all the time`; on iOS, complete the Core Location Always authorization sequence. If either in-app consent or either OS permission level is declined, denied, restricted or unavailable, remain in S-08 and block S-09. Persist that the initial S-08 native permission request sequence has started. Re-check the saved consent and current OS permission state on app resume/login without automatically re-prompting. After the first S-08 request sequence, recovery is through device Settings and status re-check only. Do not request location permission again from S-09 or later operational screens.

## Source reconciliation

SDD v3.15 describes a mandatory OS location permission and states that S-09 cannot be shown until access is granted; it does **not** explicitly limit S-08 to foreground-only access. The foreground-only approach was an implementation interpretation of the page-9 P-OS sequence, not a quoted v3.15 requirement. This clarification supersedes that interpretation. The relevant Figma P-OS native rationale/Settings frames are now incorporated into S-08's permission completion and recovery flow.

This note is an implementation decision/addendum for inclusion in the next controlled SDD revision. It does not claim that VBL Legal/Privacy has approved the separate S-09 policy wording or the production middleware consent contract.


## Distribution and privacy review checkpoint

Before production distribution, VBL Security/Privacy and the release owner must confirm the legal/business justification for mandatory Always/background access and the intended deployment channel. Google Play requires background location to be necessary for the app's core functionality, prominently disclosed, and submitted through its background-location declaration/review process. Google Play's 2026 Minimum Scope policy also introduces a declaration for apps requesting precise location (`ACCESS_FINE_LOCATION`): the declaration is available from November 2026, with compliance mandatory from 27 January 2027. Review the current Play Console requirements against VOLT's exact tracking use case before release. This product requirement is recorded here as an explicit VOLT decision, but the implementation note is not a claim of Google Play approval or VBL Legal/Privacy approval.

Official references:
- [Android background location and permission requests](https://developer.android.com/about/versions/11/privacy/location)
- [Google Play background location declaration and review](https://support.google.com/googleplay/android-developer/answer/9799150)
- [Google Play Minimum Scope: Foreground Location Access and the Location Button](https://support.google.com/googleplay/android-developer/answer/17033915)
- [Apple Core Location authorization](https://developer.apple.com/documentation/CoreLocation/requesting-authorization-to-use-location-services)
