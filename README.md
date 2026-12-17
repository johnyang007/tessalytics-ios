<p align="center">
  <img src="Tessalytics/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="168" alt="Tessalytics app icon">
</p>

<h1 align="center">Tessalytics</h1>

<p align="center"><strong>An open-source TeslaMate client for iPhone and iPad</strong></p>

<p align="center">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white">
  <img alt="iOS 18+" src="https://img.shields.io/badge/iOS-18%2B-000000?logo=apple">
  <img alt="License: AGPL v3" src="https://img.shields.io/badge/License-AGPL%20v3-blue.svg">
  <img alt="No tracking" src="https://img.shields.io/badge/tracking-none-1f9d55">
</p>

Tessalytics is a private, read-only companion for a self-hosted [TeslaMate](https://github.com/teslamate-org/teslamate) installation. It shows what the car is doing now, every drive and charge it has recorded, and what that history says about the battery, the places you go and what it costs.

Your device connects straight to infrastructure you control. There is no developer-operated cloud, advertising, analytics SDK or tracking, and no way for the app to send a command to the car.

> [!IMPORTANT]
> **Unofficial community software.** Not affiliated with, endorsed by, or supported by
> the [TeslaMate](https://github.com/teslamate-org/teslamate) project or Tesla, Inc.
> "TeslaMate" and "Tesla" are the trademarks of their respective owners and are used
> here only to say what this app connects to, in keeping with the
> [TeslaMate trademark policy](https://github.com/teslamate-org/teslamate/blob/main/TRADEMARK.md).

> [!IMPORTANT]
> **A standalone TeslaMate installation will not work with this app.** Tessalytics talks to [Tessalytics Backend](https://github.com/echo-cool/tessalytics-backend), a read-only API service you deploy beside TeslaMate; the same Docker Compose file is fine. The server address you enter in the app is the backend's, not TeslaMate's or Grafana's.

> [!NOTE]
> This repository is an independently maintained fork of [echo-cool/tessalytics-ios](https://github.com/echo-cool/tessalytics-ios). Version 2.0 replaces every page of 1.x. The original project's TestFlight beta is 1.x, not this version.

## The three tabs

### Vehicle

<p align="center">
  <img src="docs/images/parked.png" width="200" alt="Parked: battery, range, locks, climate, location and tyre pressures">
  <img src="docs/images/charging.png" width="200" alt="Charging: the time it reaches the limit, and the measured and forecast curve">
  <img src="docs/images/driving.png" width="200" alt="Driving: speed, power and the route so far">
  <img src="docs/images/live-map.png" width="200" alt="Full-screen live map">
</p>

One card that changes with the car.

- **Parked**: charge, range and limit, whether it is locked, sentry, cabin and outside temperature, and where it is. A sleeping car shows its last reading and when that was.
- **Charging**: when it reaches your limit, the level an hour from now, and one chart of the measured and forecast curve. Open the times to see each ten percent on the way.
- **Driving**: speed, power and regeneration, the route so far, and a full-screen map with live instruments. The backend forwards TeslaMate's MQTT push over server-sent events, so it moves with the car rather than with a timer.

Below it are the four tyre pressures, with the car's own warnings, and the latest drive or charge. With more than one vehicle on the server, the bar at the top switches between them.

### Activity

<p align="center">
  <img src="docs/images/drives.png" width="200" alt="Drives grouped by day, with route thumbnails">
  <img src="docs/images/drive-detail.png" width="200" alt="One drive: route, figures and charts">
  <img src="docs/images/charges.png" width="200" alt="Charges grouped by day">
  <img src="docs/images/charge-detail.png" width="200" alt="One charge: power and level over time">
</p>

Drives and charges by day, with totals, search and filters that cover the whole synchronized history and work offline. Open one for its route or curve and every figure behind it. The share button makes a single summary picture of that drive or charge.

### Insights

<p align="center">
  <img src="docs/images/insights.png" width="200" alt="Insights: footprint, battery health, charging and driving">
  <img src="docs/images/footprint.png" width="200" alt="Full-screen footprint map">
  <img src="docs/images/battery.png" width="200" alt="Battery health">
  <img src="docs/images/ledger.png" width="200" alt="Charging ledger">
</p>

Pick 30 days, this year or everything.

- **Footprint**: every road driven, on a full-screen map. Places can be ordered by how often, how recently or how near, and searched.
- **Battery health**: estimated capacity and range against when the car was new, and what it loses while parked.
- **Charging ledger** and **driving efficiency**: cost, energy, distance and consumption, by day or month.

## Send a place to the car

Pick a place on the footprint map and choose **Send to car**. It opens the share sheet; pick **Tesla** and the destination lands on the car's navigation. That uses the Tesla app's own share extension: no Tesla account, no token, nothing to connect. The button is hidden while the car is driving.

## How the charging forecast works

**No charging curve is baked in.** A wall box holds its rate and a Supercharger does not, and a table of curves per model would be wrong for some pack, temperature or cabinet.

- **Below 10 kW** nothing tapers, so the forecast is a straight line. If the car's own estimate is more than a quarter of an hour later, the card says so.
- **Above 10 kW** the app uses the taper it has seen from this car in earlier fast charges, scaled to the present reading.
- **Before it has seen one**, it fits a single decay to the present rate and the car's own time-to-limit.

Solid lines are measured and dashed lines are forecast. The stretch before the app was opened is worked back from the energy the car reports taking, and drawn dotted. The learned curve never leaves the device. More in [Estimates and checks](docs/intelligence.md).

## Languages and units

English, Deutsch, Français, 日本語, 简体中文 and 繁體中文. Choose one under **Settings → Look & units**, or leave it on **System**. The change is immediate. Your region and 12/24-hour clock stay the phone's own.

Units are a separate choice: **From the car** (whatever TeslaMate reports, the default), **Metric** or **Imperial**. Values are converted, not relabelled.

Corrections to the translations are welcome as pull requests against `Tessalytics/Resources/<code>.lproj/Localizable.strings`. The English text is the key. Adding a language means adding one such file and a case to `AppLanguage`.

## Explore without a Tesla

On first launch, tap **Explore Demo** to open the complete app with no Tesla, server or network connection. Tessalytics generates about two months of sample drives and charges on the device.

Demo data is labelled throughout. Use **Settings → Connect a real server** or **Leave demo** when ready. Saved server profiles are kept if you enter the demo later.

## Requirements

The generated demo requires only iOS 18 or later. To use Tessalytics with your own vehicle data you need:

1. A working [TeslaMate](https://github.com/teslamate-org/teslamate) installation
2. [Tessalytics Backend](https://github.com/echo-cool/tessalytics-backend) deployed beside TeslaMate
3. Secure network access from the iPhone to the backend
4. iOS 18 or later

To build from source you also need Xcode 16 or later. The app has no third-party runtime dependencies.

> [!WARNING]
> Public deployments should use a domain and HTTPS reverse proxy (Caddy, nginx, Traefik, or a cloud load balancer). A strong bearer token over authenticated HTTPS is the supported security boundary. Direct public HTTP by IP and port is available only as an explicit compatibility mode; it is not confidential and can expose both the token and location history to a network observer.

Never expose PostgreSQL, Mosquitto/MQTT, Tesla account tokens, or an unprotected API service.

## Deploy the backend

Tessalytics reads from Tessalytics Backend, a read-only HTTP service over the TeslaMate database. TeslaMate continues to collect vehicle data; Tessalytics never asks the backend to wake the vehicle.

```text
Tesla vehicle
    ↓
TeslaMate ── PostgreSQL history
    │
    └────── MQTT live snapshot
                 ↓
      Tessalytics Backend
                 ↓
          authenticated HTTPS
                 ↓
             Tessalytics
```

### 1. Add Tessalytics Backend

TeslaMate alone does not serve this API, so the backend is not optional. It runs as one more service in the TeslaMate Compose project — see the [Tessalytics Backend](https://github.com/echo-cool/tessalytics-backend) repository for the full guide, including a complete Compose file for a fresh TeslaMate install. Added to an existing stack, the service looks like this; replace every placeholder and adapt the database/MQTT service names to your TeslaMate stack.

```yaml
services:
  tessalytics-backend:
    image: echocool/tessalytics-backend:latest   # published; nothing to build
    restart: unless-stopped
    ports:
      - 3022:8080
    depends_on:
      - database
      - mosquitto
    environment:
      DATABASE_USER: "${DATABASE_USER}"
      DATABASE_PASS: "${DATABASE_PASSWORD}"
      DATABASE_NAME: "${DATABASE_NAME}"
      DATABASE_HOST: database
      MQTT_HOST: mosquitto
      API_TOKEN: "${TESSALYTICS_API_TOKEN}"
      TIMEZONE: "${TIME_ZONE}"
```

`ports: 3022:8080` publishes the service on port 3022 of **every** host interface. For a normal public deployment, bind it to `127.0.0.1`, put a maintained HTTPS reverse proxy in front, and enable the backend's `PUBLIC_DEPLOYMENT` mode. The backend repository includes a Caddy Compose stack for AWS, OCI, and ordinary VPS hosts that publishes only ports 80/443.

A direct address such as `http://203.0.113.10:1234` is also supported for compatibility. The server must set `PUBLIC_DEPLOYMENT=true`, `PUBLIC_BASE_URL` to that exact origin, and `ALLOW_INSECURE_PUBLIC_HTTP=true`; in the app, enable **Allow insecure HTTP** for the profile. This keeps bearer authentication and request limits, but it cannot prevent interception of the token or vehicle data. A domain and HTTPS is the recommended fix.

### 2. Protect every route

Choose one of these patterns:

- **Private network:** Tailscale, WireGuard, or another authenticated VPN with no public API listener
- **HTTPS reverse proxy:** Caddy, nginx, Traefik, or a cloud load balancer; the backend's bearer authentication protects every data route
- **HTTP Basic authentication:** supported directly by Tessalytics
- **Bearer authentication:** enforce `Authorization: Bearer <TOKEN>` at the reverse proxy

Use a publicly trusted certificate for public hostnames. Tessalytics never disables TLS verification and never accepts an “allow any certificate” mode.

### 3. Verify the deployment

Before adding the server in Tessalytics, verify:

1. `/api/ping` is reachable as intended.
2. `/v1/vehicles` rejects missing or incorrect proxy credentials.
3. `/v1/vehicles` succeeds with the intended credentials.
4. PostgreSQL and MQTT are not reachable from the public network.

See [Backend setup](docs/backend-setup.md) for more security and reverse-proxy guidance.

## Build and install

The generated Xcode project is checked in. [XcodeGen](https://github.com/yonaskolb/XcodeGen) is only required after changing `project.yml`.

```sh
git clone https://github.com/johnyang007/tessalytics-ios.git
cd tessalytics-ios
open Tessalytics.xcodeproj
```

In Xcode:

1. Select the `Tessalytics` scheme.
2. Choose an iPhone simulator or a signed physical iPhone.
3. Select your development team if Xcode asks for signing, and change the bundle identifier if it is taken.
4. Run the app.

> [!WARNING]
> **Upgrading from 1.x with Owner API connected?** Disconnect it in the old version first. 2.0 deletes the stored Tesla token, but a build signed with a different team or bundle identifier cannot see the old one, and it would stay in your iCloud Keychain.

Command-line build:

```sh
xcodebuild -project Tessalytics.xcodeproj \
  -scheme Tessalytics \
  -destination 'generic/platform=iOS Simulator' \
  build
```

After editing `project.yml`, regenerate the project with:

```sh
xcodegen generate
```

## Connect the app

1. Open Tessalytics and tap **Configure server**, or tap **Explore Demo** to try the app first.
2. Enter a profile name and the protected Tessalytics Backend base URL. This is the backend's address, not TeslaMate's port 4000 or Grafana's port 3000.
3. Select Bearer token for Tessalytics Backend (or the method enforced by your own authenticating proxy).
4. Use no authentication only for a deliberately private VPN/local deployment.
5. Tap **Test Connection**. Tessalytics checks reachability, credentials, API compatibility, and vehicle discovery.
6. Save the verified profile. Credentials are stored in Keychain, not SwiftData or `UserDefaults`.

HTTPS is strongly recommended for every remote endpoint. HTTP—including a public IP and port—is available only when **Allow insecure HTTP** is explicitly enabled. It never disables TLS validation; it chooses not to use TLS, so the app warns that credentials and vehicle data can be intercepted.

## Settings

- **Servers**: add, edit, switch or remove servers, and re-sync history.
- **Paired browsers**: sign a browser in to the [web dashboard](https://github.com/echo-cool/tessalytics-web) by scanning the QR code it shows, or typing the code beside it. Approving asks for Face ID or the passcode. The browser gets read-only access that expires and can be revoked, and never sees this app's token.
- **Vehicle file**: the model and pack named by the VIN, corrections to the capacity and range when new, and how long the car ran each software version.
- **Look & units**: appearance, language and units.
- **Live charts**: which charts the full-screen driving page shows, and over how long.
- **Notifications**: low battery, a finished charge, software updates and unusual consumption. All are created on the device.
- **Diagnostics**: tap the version number five times. It shows the state the app holds, can record server events, and exports them with tokens, VINs and coordinates removed.

Where the car is comes from its reported coordinate, looked up with Apple's geocoder. TeslaMate's geofence is not used for a parked car, because it keeps naming the last place a drive ended. If your server reports what is steering, a badge says so; TeslaMate itself does not publish this.

## Privacy and security

- No Tessalytics cloud, account, ads, telemetry, or analytics SDK
- Read-only: no vehicle commands and no wake-ups
- Backend credentials are kept in iCloud Keychain, end-to-end encrypted
- Historical records are cached locally with SwiftData for offline access
- Secrets, VINs, coordinates, addresses, and private deployment URLs are excluded from fixtures and logs
- TLS certificate validation is never bypassed
- The camera is used only to read a pairing QR code: no image is stored, and nothing is sent anywhere
- A browser paired from this app gets read-only access, and it never sees this app's server token

Read the full [Privacy Policy](PRIVACY.md) and [Security Policy](SECURITY.md). Report vulnerabilities privately according to `SECURITY.md`, not in a public issue.

## Development

The app is built with Swift 6, SwiftUI, Observation, structured concurrency, URLSession, Codable, SwiftData, MapKit, Swift Charts, UserNotifications, Security, XCTest, and XCUITest.

```text
SwiftUI features
    ↓
Repositories and analysis ─── SwiftData offline cache
    ↓
Backend client ─────────────── Keychain credentials
    ↓
URLSession
```

More detail:

- [Architecture](docs/architecture.md)
- [API compatibility](docs/api-compatibility.md)
- [Estimates and checks](docs/intelligence.md)
- [Design system](docs/design-system.md)
- [Testing](docs/testing.md)

Run the deterministic test suite:

```sh
xcodebuild -project Tessalytics.xcodeproj \
  -scheme Tessalytics \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  test
```

Live-server tests are opt-in and prompt for credentials so secrets are never committed. See [Testing](docs/testing.md).

Live screens can be exercised without a moving car through launch arguments; [Testing](docs/testing.md) lists them.

## Contributing

Contributions are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md) and follow the [Code of Conduct](CODE_OF_CONDUCT.md). Please include unit tests and UI tests for user-visible features.

TeslaMate is a separate project. Review the [TeslaMate trademark policy](https://github.com/teslamate-org/teslamate/blob/main/TRADEMARK.md) before proposing branding changes.

## Known limitations

- Current status freshness depends on TeslaMate and can represent the last available poll.
- Historical pagination has no total count, so end-of-list detection is heuristic.
- Available fields vary between TeslaMate versions and installations.
- Battery health and charging forecasts are estimates affected by data quality, weather, calibration, and driving history.
- Custom certificate authorities are not currently supported.

## Related projects

| | |
| --- | --- |
| [echo-cool/tessalytics-ios](https://github.com/echo-cool/tessalytics-ios) | The original app, 1.x |
| [tessalytics-backend](https://github.com/echo-cool/tessalytics-backend) | The read-only API it reads from. Published as `echocool/tessalytics-backend` |
| [tessalytics-web](https://github.com/echo-cool/tessalytics-web) | The same data on the car's own browser |

## License

Tessalytics is open source under the **GNU Affero General Public License, version 3 or later** — see
[LICENSE](LICENSE). The same licence [TeslaMate uses](https://github.com/teslamate-org/teslamate/blob/main/LICENSE):
use it, self-host it, modify it, share it, and if you run a modified version as a service other people can reach,
those people are entitled to your modified source.

The **name and the app icon** are covered separately by [TRADEMARK.md](TRADEMARK.md), modelled on TeslaMate's own
policy: free for self-hosting, community writing and open-source interoperability; not for commercial products, paid
hosting or merchandise trading on the name.

> Earlier commits were published under the MIT licence. Anyone who obtained a copy under those terms keeps them for
> that copy; everything from this change onward is AGPL-3.0-or-later.
