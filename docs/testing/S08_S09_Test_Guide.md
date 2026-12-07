# VOLT S-08 / S-09 test guide

## Authentication entry

1. Test Driver OTP, OTM credentials and VBL SSO independently.
2. After each successful mock authentication, verify the same action: **Continue to location consent**.
3. Verify each route enters the shared S-08 screen.

## S-08 location consent

1. Verify the native location request cannot start before in-app location consent is accepted.
2. Accept location-data consent and tap **Continue to OS permission**.
3. Verify the native permission gateway is invoked directly; no intermediate “Location for this journey” page is displayed.
4. Verify foreground and Always/background access are requested during the one-time S-08 sequence.
5. Verify denial/restriction states remain on S-08 and expose Settings/status re-check recovery as applicable.
6. Verify rapid repeated taps start only one native request sequence.
7. Verify returning to S-08 after a request has started re-checks permission status without launching another OS prompt.
8. Verify S-08 and its consent panel remain scrollable at compact sizes and large text scales.

## S-09 privacy and other permissions

1. Verify S-09 is unavailable until S-08 in-app consent and foreground + Always/background access are both satisfied.
2. Verify the Privacy and Data Consent text, policy link and acknowledgement wording.
3. Verify **I agree** remains disabled until the acknowledgement checkbox is selected.
4. Tap **I agree** and verify the privacy acknowledgement is recorded. The primary action then changes to **Next**.
5. Tap **Next**. Verify Camera is requested first, Photos/Files second, and Notifications third.
6. While each native request is pending, verify VOLT remains on S-09 and the next category is not requested early.
7. Verify granted, limited, denied, permanently denied, restricted and error results are captured independently.
8. Verify a denied or errored result does not prevent later categories from being requested or prevent navigation after the complete sequence.
9. Verify navigation goes directly to the S-11 home resolver only after all three permission request calls have returned; there must be no S-10/device-check route in the active journey.
10. Verify no Microphone/Audio or phone-state/direct-call permission is requested.
11. When a contact-details UI is added, place `PhoneDialerButton` on its contact phone row and verify the native dialler opens with the selected number populated; verify VOLT does not initiate the call itself.

## S-11 role-specific Home destinations

1. Verify Driver OTP opens the Driver dashboard after S-09.
2. Verify each OTM demo identity opens only its assigned role dashboard: Transporter / Coordinator, Distributor, Security Guard or Checker.
3. Verify each VBL SSO demo identity opens only its assigned dashboard: Shipping / Store, Transportation Planner, VBL Finance, VBL / RJ Corp OTM Approver or Authorised VBL Business User.
4. Verify `multi.role@vbl.demo` opens the Multiple authorised roles chooser with Shipping / Store and Transportation Planner only.
5. Verify direct navigation to a role not assigned to the active mock identity is blocked.
6. Treat card destinations as prototype placeholders unless the corresponding workflow screen is implemented.

## Device-level validation

Widget tests do not prove operating-system dialogs. Also validate on physical Android 11+ and supported iOS devices, including Android's **Allow all the time** Settings hand-off and iOS's staged Always permission flow.

See [DEMO_TEST_ACCOUNTS.md](../DEMO_TEST_ACCOUNTS.md) for the mock credentials and identity choices.
