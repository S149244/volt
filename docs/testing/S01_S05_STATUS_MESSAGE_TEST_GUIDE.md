# VOLT S-01 to S-05: status-message test guide

This guide is for the mock functional-demo build. These states do not call the
production middleware or identity providers.

## What changed

S-01, S-03, S-04 and S-05 now use the shared
`AppStatusMessage` component at `lib/core/widgets/app_status_message.dart`.
It retains each Figma card's minimum height but has no fixed height and no
`maxLines`/ellipsis on its title or body text. Long text and larger system font
sizes grow the card naturally. These screens place the message inside a
scrollable content region; the primary action area remains outside that region.

S-02 has no message/banner state in its approved screen design. Use it to
confirm the three method-selection routes and that Continue is disabled until
one method is selected.

## Before starting

1. Run the app on the Android device or emulator used for the demo.
2. Use one command at a time. Stop the previous run with `Ctrl+C` before
   changing a `--dart-define` value.
3. After launching with a preview flag, navigate through S-01 / S-02 to the
   requested screen if the preview flag is not applied globally by the router.
4. On each message state, confirm the full title and every line of its body
   are visible, the border encloses all the text, and no text is cut off at the
   bottom. Scroll the page if the content is taller than the visible area.

## S-01 — Startup configuration messages

Run:

```bash
flutter run --dart-define=VOLT_SPLASH_PREVIEW=failed
```

Check the **Configuration failed** card and its full description, then tap
**Retry**. The retry preview should be shown while the mock retries.

Run:

```bash
flutter run --dart-define=VOLT_SPLASH_PREVIEW=mandatory-update
```

Check the **Update required** message. The action remains **Update application**.

Also verify the normal layout with:

```bash
flutter run --dart-define=VOLT_SPLASH_PREVIEW=startup
```

## S-02 — Sign-in method selection

Run the app normally and open S-02. Check that:

1. Continue is disabled before a selection.
2. Select VBL SSO; Continue enables and opens S-03.
3. Return, select Username and Password; Continue opens S-04.
4. Return, select Mobile number and OTP; Continue opens S-05.

There is no status-message card on this screen in the approved Figma states.

## S-03 — VBL corporate sign-in messages

Run each preview separately:

```bash
flutter run --dart-define=VOLT_S03_PREVIEW=connecting
flutter run --dart-define=VOLT_S03_PREVIEW=authenticated
flutter run --dart-define=VOLT_S03_PREVIEW=failed
```

Check the messages **Connecting to VBL**, **Identity verified**, and
**Corporate sign-in failed** respectively. In the normal ready state, tap
**Sign in with VBL** to observe the connecting and identity-verification
transitions. In the failed state, tap **Retry sign-in**.

## S-04 — OTM credentials messages

Run the following previews one at a time:

```bash
flutter run --dart-define=VOLT_S04_PREVIEW=required
flutter run --dart-define=VOLT_S04_PREVIEW=invalid
flutter run --dart-define=VOLT_S04_PREVIEW=locked
flutter run --dart-define=VOLT_S04_PREVIEW=inactive
flutter run --dart-define=VOLT_S04_PREVIEW=network-failed
flutter run --dart-define=VOLT_S04_PREVIEW=authenticated
```

Check the helper text for missing fields and the complete cards for:

- Credentials not accepted
- Account locked
- Account inactive
- Unable to connect
- Identity verified

For interaction testing, use the seeded username/password listed in
`lib/core/mock_data/mock_authentication_data.dart`. The special mock usernames
`locked.user`, `inactive.user` and `network.user` produce their corresponding
account/network outcomes. These are demo fixtures only.

## S-05 — Driver OTP messages

Run the following previews one at a time:

```bash
flutter run --dart-define=VOLT_S05_PREVIEW=invalid-mobile
flutter run --dart-define=VOLT_S05_PREVIEW=send-failed
flutter run --dart-define=VOLT_S05_PREVIEW=sending
flutter run --dart-define=VOLT_S05_PREVIEW=invalid-otp
flutter run --dart-define=VOLT_S05_PREVIEW=expired-otp
flutter run --dart-define=VOLT_S05_PREVIEW=verify-failed
flutter run --dart-define=VOLT_S05_PREVIEW=verified
```

Check the **Unable to send OTP** card in `send-failed`; this is the same card
shown in the supplied screenshot. Its full body should now wrap onto additional
lines and the card should grow to contain them. Check the verified message as
well. Invalid/expired OTP feedback is rendered beneath the OTP boxes as field
helper text rather than as a separate card.

For the full interaction path in the normal app:

1. Open Driver sign-in from S-02.
2. Enter the seeded Driver mobile number and tap **Send OTP**.
3. Enter the successful demo OTP and tap **Verify OTP**.
4. Repeat with the expired demo OTP, then an arbitrary six-digit code, to see
   the expired and invalid-code helper messages.
5. Use **Resend OTP** and confirm the resend guidance appears.

The demo mobile number and OTPs are constants in
`lib/core/mock_data/mock_authentication_data.dart`.

## Accessibility and narrow-screen pass

Repeat at least one multi-line message on a narrow device/emulator and with a
larger Android system font setting:

1. Set Android **Settings → Display → Font size** one or two steps larger.
2. Reopen the message state.
3. Confirm the title/body wrap naturally and remain readable.
4. Scroll the page to the message if necessary; do not expect the message card
   to shrink or truncate to preserve the original 90/110 px design height.
5. Confirm the bottom primary actions remain reachable and do not overlap the
   message.

## Automated checks

From the project root:

```bash
flutter analyze
flutter test
```

The patch adds a widget test that verifies a long error message on a 320 px
viewport at 1.6 text scale expands beyond the Figma minimum height without a
layout exception, plus a compact-message layout test. Existing S-01 to S-05
screen tests remain in place in the project.
