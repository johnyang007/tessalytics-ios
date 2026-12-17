# App Review notes

The text actually pasted into App Store Connect lives in
`release/tessalytics-1.2.1/metadata/review_notes.txt` and is pushed by
`scripts/asc.py push-review-notes`. It opens with demo mode, because a reviewer
has no TeslaMate server and cannot get past onboarding without one.

## Preferred path: demo mode, no server needed

1. On the first onboarding screen, tap **Explore Demo**. That is the only step.
2. Tessalytics generates about two months of sample drives, charging sessions,
   routes, and battery trends on the device.
3. It needs no TeslaMate server, no Tesla account, no credentials, and no
   network connection, and is labeled as demo data throughout.
4. Vehicle, Activity, Insights, and Settings are all fully populated.

Leave demo mode with **Settings → Leave demo** or **Settings → Connect a real
server**; saved server profiles are preserved.

## Fallback: a real server connection

Only needed if a reviewer explicitly asks to see a live connection.

## App Review connection

- Base URL: `[ADD DEDICATED REVIEW SERVER URL IN APP STORE CONNECT]`
- Authentication method: Bearer token
- Bearer token: `[ADD EXPIRING REVIEW TOKEN IN APP STORE CONNECT]`

Do not commit these values to the repository. Use a sanitized, read-only review server without personal routes, addresses, VINs, or precise locations whenever possible.

## Review steps

1. Launch the app and tap **Configure server**.
2. Enter `App Review` as the profile name.
3. Enter the review server URL above.
4. Choose **Bearer token** and enter the review token.
5. Tap **Test Connection**, then **Save Securely** after all three checks pass.
6. The Vehicle tab shows current or last-reported vehicle data.
7. Activity contains drive and charging history; Insights contains the footprint map, battery estimates, cost, and efficiency.
8. Settings, opened from the gear, contains servers, notifications, privacy information, and software history.

No purchase, subscription, account registration, advertising, or tracking is present.

The app only reads. It never requests a Tesla account and has no vehicle controls.

Tessalytics communicates only with endpoints entered by the reviewer, plus Apple Maps. Historical data is cached locally for offline use. Credentials are stored in Keychain. Approving a web dashboard session asks for Face ID or the passcode.

## Review contact placeholders

- First name: `[REQUIRED]`
- Last name: `[REQUIRED]`
- Phone: `[REQUIRED]`
- Email: `[REQUIRED]`
